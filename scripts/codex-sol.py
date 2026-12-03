#!/usr/bin/env python3
"""
Cross-platform (macOS / Linux / Windows) launcher for OpenAI Codex CLI workers.
Implements:
- Default --ephemeral (opt-in --persist; --worktree auto-persists)
- Triple anti-nesting lock (agents.max_depth=0, agents.max_threads=1, --disable multi_agent/v2, developer_instructions override)
- Concurrent byte-stream UTF-8 stdout/stderr/stdin pumps + monotonic dual-timer (--timeout-sec wall + --idle-timeout-sec hang guard)
- Safe atomic temp handoff publishing (never pre-deletes existing files; rejects same-file & symlink targets)
- Serialized file-locked registration of ONLY newly created CLI-emitted session UUIDs for Desktop-safe codex-gc
"""

from __future__ import annotations

import argparse
import os
import platform
import re
import shutil
import signal
import subprocess
import sys
import threading
import time
import uuid
from pathlib import Path

try:
    import fcntl  # type: ignore[attr-defined]
except ImportError:
    fcntl = None

MODEL_ALIASES = {
    "sol": "gpt-6.2-sol",
    "terra": "gpt-6.1-terra",
    "luna": "gpt-6-luna",
}

SESSION_ID_RE = re.compile(
    r"^\s*session id:\s*([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\s*$"
)


def fail_fast(msg: str, code: int = 1) -> None:
    sys.stderr.write(f"[codex-sol] ERROR: {msg}\n")
    sys.stderr.flush()
    sys.exit(code)


def resolve_model_name(raw: str) -> str:
    cleaned = raw.strip()
    if not cleaned:
        fail_fast("Model name must not be empty.")
    return MODEL_ALIASES.get(cleaned.lower(), cleaned)


def expand_paths(items: list[str] | None) -> list[str]:
    out: list[str] = []
    if not items:
        return out
    for raw in items:
        if not raw:
            continue
        for part in raw.split(";"):
            p = part.strip()
            if p:
                out.append(str(Path(p).expanduser().resolve()))
    return out


def resolve_codex_binary() -> str:
    # 1. Explicit env override
    env_bin = os.environ.get("CODEX_CLI_BIN")
    if env_bin and Path(env_bin).is_file():
        return env_bin

    # 2. PATH lookup
    found = shutil.which("codex")
    if found:
        return found

    system = platform.system()
    candidates: list[Path] = []
    if system == "Darwin":
        candidates = [
            Path("/Applications/Codex.app/Contents/Resources/codex"),
            Path.home() / "Applications/Codex.app/Contents/Resources/codex",
            Path("/opt/homebrew/bin/codex"),
            Path("/usr/local/bin/codex"),
            Path.home() / ".local/bin/codex",
        ]
    elif system == "Linux":
        candidates = [
            Path.home() / ".local/bin/codex",
            Path("/usr/local/bin/codex"),
            Path("/usr/bin/codex"),
        ]
    elif system == "Windows":
        candidates = [
            Path.home() / ".local/bin/codex.cmd",
        ]

    for c in candidates:
        if c.is_file():
            return str(c)

    fail_fast(
        "Could not locate `codex` CLI binary. Install Codex CLI (`npm i -g @openai/codex` or Codex Desktop app) "
        "or set CODEX_CLI_BIN."
    )
    return ""


def is_same_file_target(output_raw: Path, input_path: Path) -> bool:
    try:
        if output_raw.exists() and input_path.exists() and os.path.samefile(output_raw, input_path):
            return True
    except OSError:
        pass
    try:
        return output_raw.resolve() == input_path.resolve()
    except OSError:
        return os.path.normcase(os.path.abspath(str(output_raw))) == os.path.normcase(os.path.abspath(str(input_path)))


def has_symlink_ancestor(target: Path) -> bool:
    cur = target.absolute()
    while True:
        if cur.is_symlink():
            return True
        parent = cur.parent
        if parent == cur:
            break
        cur = parent
    return False


def append_owned_session(reg_path: Path, session_uuid: str) -> bool:
    try:
        if has_symlink_ancestor(reg_path):
            return False
        reg_path.parent.mkdir(parents=True, exist_ok=True)
        if reg_path.exists() and reg_path.is_symlink():
            return False
        with open(reg_path, "a", encoding="utf-8", newline="\n") as fh:
            if fcntl is not None:
                fcntl.flock(fh.fileno(), fcntl.LOCK_EX)
            try:
                fh.write(f"{session_uuid}\n")
                fh.flush()
            finally:
                if fcntl is not None:
                    fcntl.flock(fh.fileno(), fcntl.LOCK_UN)
        return True
    except OSError:
        return False


def kill_process_tree(proc: subprocess.Popen[bytes]) -> bool:
    try:
        if os.name == "posix":
            os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
        else:
            subprocess.run(
                ["taskkill", "/F", "/T", "/PID", str(proc.pid)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                check=False,
            )
        return True
    except Exception:
        try:
            proc.kill()
            return True
        except Exception:
            return False


def main() -> int:
    parser = argparse.ArgumentParser(
        prog="codex-sol",
        description="Cross-platform Codex CLI worker launcher with anti-nesting, dual-timer, and atomic handoff.",
    )
    parser.add_argument("--prompt-file", "-PromptFile", required=True, help="Path to UTF-8 task brief file")
    parser.add_argument("--work-dir", "-WorkDir", required=True, help="Working directory for the worker")
    parser.add_argument("--output-file", "-OutputFile", required=True, help="Target file for final handoff message")
    parser.add_argument(
        "--effort",
        "-Effort",
        default="medium",
        choices=["low", "medium", "high", "xhigh", "max"],
        help="Reasoning effort (default: medium)",
    )
    parser.add_argument(
        "--sandbox",
        "-Sandbox",
        default=None,
        choices=["workspace-write", "read-only", "danger-full-access"],
        help="Sandbox policy (default: workspace-write; forbidden on --session-id resume)",
    )
    parser.add_argument("--model", "-Model", default="gpt-6.2-sol", help="Codex model slug or alias sol|terra|luna (default: gpt-6.2-sol)")
    parser.add_argument("--session-id", "-SessionId", default="", help="Existing persisted session UUID to resume")
    parser.add_argument("--add-dir", "-AddDir", action="append", default=[], help="Extra writable dir (repeatable or ';'-joined)")
    parser.add_argument("--image", "-Image", action="append", default=[], help="Reference image path (repeatable or ';'-joined)")
    parser.add_argument("--timeout-sec", "-TimeoutSec", type=int, default=1800, help="Wall-clock timeout in seconds (0=unlimited, default: 1800)")
    parser.add_argument("--idle-timeout-sec", "-IdleTimeoutSec", type=int, default=600, help="No-output hang timeout in seconds (0=disable, default: 600)")
    parser.add_argument("--worktree", "-Worktree", action="store_true", help="Run in a managed Git worktree (auto-persists)")
    parser.add_argument("--persist", "-Persist", action="store_true", help="Persist session history for multi-turn resume")
    parser.add_argument("--ephemeral", "-Ephemeral", action="store_true", help="Explicit ephemeral flag (default unless --persist/--worktree)")
    parser.add_argument("--skip-git-check", "-SkipGitCheck", action="store_true", help="Allow running outside a Git repository")
    parser.add_argument("--allow-subagents", "-AllowSubagents", action="store_true", help="Disable anti-nesting lock (only when explicitly authorized)")

    args = parser.parse_args()

    # Validate flag combinations upfront
    if args.persist and args.ephemeral:
        fail_fast("Cannot specify both --persist and --ephemeral.")
    if args.worktree and args.ephemeral:
        fail_fast("--worktree cannot be combined with --ephemeral (Codex CLI requires persisted sessions for worktrees).")
    if args.session_id:
        if args.worktree:
            fail_fast("--worktree cannot be combined with --session-id (start a fresh session instead).")
        if args.sandbox is not None:
            fail_fast("--sandbox cannot be overridden on --session-id resume (start a fresh session when sandbox must change).")
        if args.add_dir:
            fail_fast("--add-dir cannot be passed on --session-id resume (start a fresh session instead).")

    args.model = resolve_model_name(args.model)
    sandbox = args.sandbox or "workspace-write"
    prompt_path = Path(args.prompt_file).expanduser().resolve()
    work_dir = Path(args.work_dir).expanduser().resolve()
    # Keep output_path lexical (do NOT follow a target symlink before checking is_symlink())
    output_path = Path(os.path.abspath(os.path.expanduser(args.output_file)))
    add_dirs = expand_paths(args.add_dir)
    images = expand_paths(args.image)

    if not prompt_path.is_file():
        fail_fast(f"PromptFile not found: {prompt_path}")
    if not work_dir.is_dir():
        fail_fast(f"WorkDir not found: {work_dir}")
    for d in add_dirs:
        if not Path(d).is_dir():
            fail_fast(f"AddDir not found: {d}")
    for img in images:
        if not Path(img).is_file():
            fail_fast(f"Reference image not found: {img}")
    if output_path.is_symlink():
        fail_fast(f"OutputFile must not be a symlink: {output_path}")
    if output_path.is_dir():
        fail_fast(f"OutputFile points to an existing directory, not a file: {output_path}")
    if is_same_file_target(output_path, prompt_path):
        fail_fast(f"OutputFile must not point to the same file as PromptFile: {output_path}")
    for img in images:
        if is_same_file_target(output_path, Path(img)):
            fail_fast(f"OutputFile must not point to the same file as a reference image: {output_path}")

    codex_bin = resolve_codex_binary()
    prompt_bytes = prompt_path.read_bytes()
    output_path.parent.mkdir(parents=True, exist_ok=True)

    if args.allow_subagents:
        dev_instructions = (
            "You are an execution worker reporting to an external commander. Follow the task brief strictly, "
            "stay within assigned file ownership, do not guess architectural changes outside scope, "
            "use non-interactive flags for all commands, and stop once DONE CRITERIA are satisfied."
        )
    else:
        dev_instructions = (
            "You are a direct execution worker reporting to an external commander. Do not spawn subagents. "
            "Follow the task brief strictly, stay within assigned file ownership, use non-interactive flags "
            "for all commands, avoid infinite retry loops (max 2 attempts per failing approach, then stop "
            "and report BLOCKER), and stop once DONE CRITERIA are satisfied."
        )

    use_ephemeral = (not args.session_id) and (not args.persist) and (not args.worktree)
    temp_output = Path(f"{output_path}.{os.getpid()}.{uuid.uuid4().hex[:8]}.tmp")

    cmd: list[str] = [codex_bin, "exec"]
    if args.session_id:
        cmd.append("resume")
    cmd.extend([
        "-m", args.model,
        "-c", f"model_reasoning_effort={args.effort}",
        "-c", "approval_policy=never",
        "-c", f"developer_instructions={dev_instructions}",
    ])
    if not args.allow_subagents:
        cmd.extend([
            "--disable", "multi_agent",
            "--disable", "multi_agent_v2",
            "-c", "agents.max_threads=1",
            "-c", "agents.max_depth=0",
        ])

    if not args.session_id:
        cmd.extend(["-s", sandbox, "-C", str(work_dir)])
        for d in add_dirs:
            cmd.extend(["--add-dir", d])
        for img in images:
            cmd.extend(["-i", img])
        if args.worktree:
            cmd.append("--worktree")
        if use_ephemeral:
            cmd.append("--ephemeral")
    else:
        for img in images:
            cmd.extend(["-i", img])
        if args.ephemeral:
            cmd.append("--ephemeral")

    if args.skip_git_check:
        cmd.append("--skip-git-repo-check")
    cmd.extend(["-o", str(temp_output)])
    if args.session_id:
        cmd.append(args.session_id)
    cmd.append("-")

    popen_kwargs: dict = {
        "cwd": str(work_dir),
        "stdin": subprocess.PIPE,
        "stdout": subprocess.PIPE,
        "stderr": subprocess.PIPE,
    }
    if os.name == "posix":
        popen_kwargs["start_new_session"] = True

    final_rc = 1
    captured_session_id: str | None = None
    timed_out = False
    timeout_reason = ""
    kill_ok = True

    try:
        proc = subprocess.Popen(cmd, **popen_kwargs)
        start_ts = time.monotonic()
        last_activity = [start_ts]
        act_lock = threading.Lock()

        def touch() -> None:
            with act_lock:
                last_activity[0] = time.monotonic()

        def read_chunk(stream) -> bytes:
            reader = getattr(stream, "read1", None)
            if reader is not None:
                return reader(4096)
            return stream.read(4096)

        def pump_stdout() -> None:
            assert proc.stdout is not None
            try:
                while True:
                    chunk = read_chunk(proc.stdout)
                    if not chunk:
                        break
                    touch()
                    sys.stdout.buffer.write(chunk)
                    sys.stdout.buffer.flush()
            except Exception:
                pass

        def pump_stderr() -> None:
            nonlocal captured_session_id
            assert proc.stderr is not None
            line_no = 0
            pending = bytearray()
            line_too_long = False

            def inspect_banner_line(raw_line: bytes) -> None:
                nonlocal captured_session_id, line_no
                line_no += 1
                if captured_session_id is None and line_no <= 25 and not line_too_long:
                    text = raw_line.decode("utf-8", errors="replace").rstrip("\r")
                    m = SESSION_ID_RE.match(text)
                    if m:
                        captured_session_id = m.group(1).lower()

            try:
                while True:
                    chunk = read_chunk(proc.stderr)
                    if not chunk:
                        break
                    touch()
                    if captured_session_id is None and line_no < 25:
                        start = 0
                        while start < len(chunk) and captured_session_id is None and line_no < 25:
                            nl = chunk.find(b"\n", start)
                            if nl == -1:
                                if not line_too_long:
                                    rem = chunk[start:]
                                    if len(pending) + len(rem) <= 4096:
                                        pending.extend(rem)
                                    else:
                                        line_too_long = True
                                        pending.clear()
                                break
                            if not line_too_long:
                                part = chunk[start:nl]
                                if len(pending) + len(part) <= 4096:
                                    pending.extend(part)
                                    inspect_banner_line(bytes(pending))
                                else:
                                    line_too_long = True
                                    inspect_banner_line(b"")
                            else:
                                inspect_banner_line(b"")
                            pending.clear()
                            line_too_long = False
                            start = nl + 1
                    sys.stderr.buffer.write(chunk)
                    sys.stderr.buffer.flush()
                if captured_session_id is None and line_no < 25 and pending and not line_too_long:
                    inspect_banner_line(bytes(pending))
            except Exception:
                pass

        def pump_stdin() -> None:
            assert proc.stdin is not None
            try:
                proc.stdin.write(prompt_bytes)
                proc.stdin.flush()
            except Exception:
                pass
            finally:
                try:
                    proc.stdin.close()
                except Exception:
                    pass

        t_out = threading.Thread(target=pump_stdout, daemon=True)
        t_err = threading.Thread(target=pump_stderr, daemon=True)
        t_in = threading.Thread(target=pump_stdin, daemon=True)
        t_out.start()
        t_err.start()
        t_in.start()

        while proc.poll() is None:
            time.sleep(0.5)
            now = time.monotonic()
            with act_lock:
                idle_sec = now - last_activity[0]
            if args.timeout_sec > 0 and (now - start_ts) >= args.timeout_sec:
                if proc.poll() is not None:
                    break
                timed_out = True
                timeout_reason = f"wall-clock limit ({args.timeout_sec}s)"
                break
            if args.idle_timeout_sec > 0 and idle_sec >= args.idle_timeout_sec:
                if proc.poll() is not None:
                    break
                timed_out = True
                timeout_reason = f"idle/no-output hang limit ({args.idle_timeout_sec}s)"
                break

        if timed_out:
            kill_ok = kill_process_tree(proc)
            try:
                proc.wait(timeout=3)
            except Exception:
                pass
            final_rc = 124
        else:
            t_in.join(timeout=5)
            t_out.join(timeout=5)
            t_err.join(timeout=5)
            final_rc = int(proc.returncode or 0)

        # Register ONLY newly created codex-sol sessions whose UUID came from CLI banner
        if (not args.session_id) and captured_session_id:
            codex_home_env = os.environ.get("CODEX_HOME", "")
            codex_home = Path(codex_home_env).expanduser().absolute() if codex_home_env.strip() else Path.home() / ".codex"
            reg_path = codex_home / ".codex-sol-owned-sessions.txt"
            if not append_owned_session(reg_path, captured_session_id):
                sys.stderr.write(
                    f"[codex-sol] WARNING: Failed to record owned session UUID {captured_session_id} to registry.\n"
                )

        if final_rc == 0 and temp_output.is_file():
            os.replace(temp_output, output_path)
        else:
            if timed_out:
                note = "worker process tree terminated" if kill_ok else "termination attempt reported error"
                sys.stderr.write(f"[codex-sol] Timeout reached: {timeout_reason}; {note} (exit 124).\n")
                final_rc = 124
            elif final_rc == 0:
                sys.stderr.write("[codex-sol] ERROR: Worker exited 0 but did not write expected handoff file.\n")
                final_rc = 2
    finally:
        if temp_output.is_file():
            try:
                temp_output.unlink()
            except OSError:
                pass

    return final_rc


if __name__ == "__main__":
    sys.exit(main())
