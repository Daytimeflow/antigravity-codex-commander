#!/usr/bin/env python3
"""
Cross-platform (macOS / Linux / Windows) Desktop-protected garbage collector for `codex-sol` caches.
Guarantees:
- Default is DRY_RUN (requires --apply to actually delete)
- Retention floor >= 1 day (24h)
- Checks every ancestor segment for symlinks / reparse points before scanning or deleting
- ONLY reclaims sessions proven to be `originator == "codex_exec"` AND `source == "exec"`
- ONLY reclaims `generated_images/<uuid>` proven to belong to `codex_exec` / `codex-sol`
- 100% protects Codex Desktop sessions, archived_sessions, Desktop/unproven images, workspaces, auth, config, skills, sqlite DBs
"""

from __future__ import annotations

import argparse
import ctypes
import datetime
import json
import os
import re
import shutil
import stat
import sys
from pathlib import Path

try:
    import fcntl  # type: ignore[attr-defined]
except ImportError:
    fcntl = None

if os.name == "nt":
    get_file_attributes = ctypes.WinDLL("kernel32", use_last_error=True).GetFileAttributesW
    get_file_attributes.argtypes = (ctypes.c_wchar_p,)
    get_file_attributes.restype = ctypes.c_uint32

UUID_RE = re.compile(r"([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\.jsonl$")
PURE_UUID_RE = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$")
ALLOWED_SCRATCH_EXTS = {".md", ".txt", ".json", ".log", ".tmp"}


def positive_days(val: str) -> int:
    n = int(val)
    if n < 1 or n > 365:
        raise argparse.ArgumentTypeError("Retention days must be between 1 and 365 (minimum 24h safety floor).")
    return n


def is_reparse_or_symlink(path: Path) -> bool:
    try:
        if path.is_symlink():
            return True
        if os.name == "nt":
            reparse_point = getattr(stat, "FILE_ATTRIBUTE_REPARSE_POINT", 0x0400)
            # Inspect the entry itself: lstat can follow some Windows reparse points.
            attributes = get_file_attributes(str(path))
            if attributes == 0xFFFFFFFF:
                return ctypes.get_last_error() not in (2, 3)  # File or path not found
            if attributes & reparse_point:
                return True
            attributes = getattr(os.lstat(path), "st_file_attributes", 0)
            if attributes & reparse_point:
                return True
            isjunction = getattr(os.path, "isjunction", None)
            if isjunction is not None and isjunction(path):
                return True
    except FileNotFoundError:
        return False
    except OSError:
        return True
    return False


def has_symlink_ancestor(target: Path) -> bool:
    cur = target.absolute()
    while True:
        if is_reparse_or_symlink(cur):
            return True
        parent = cur.parent
        if parent == cur:
            break
        cur = parent
    return False


def is_under_root(target: Path, canonical_root: str) -> bool:
    full = os.path.abspath(str(target))
    if os.name == "nt":
        return full.lower().startswith(canonical_root.lower())
    return full.startswith(canonical_root)


def safe_walk_files(root: Path, suffix: str | None = None) -> list[Path]:
    out: list[Path] = []
    if not root.is_dir():
        return out
    if has_symlink_ancestor(root):
        sys.stderr.write(f"[codex-gc] WARNING: Skipping unsafe root (symlink, reparse point, or inaccessible path): {root}\n")
        return out
    canon_root = os.path.abspath(str(root)).rstrip(os.sep) + os.sep
    for dirpath, dirnames, filenames in os.walk(str(root), followlinks=False):
        dirnames[:] = [d for d in dirnames if not is_reparse_or_symlink(Path(dirpath, d))]
        for fn in filenames:
            p = Path(dirpath, fn)
            if is_reparse_or_symlink(p):
                continue
            if not is_under_root(p, canon_root):
                continue
            if suffix is None or p.name.lower().endswith(suffix.lower()):
                out.append(p)
    return out


def safe_delete_file(file_path: Path, canon_root: str) -> bool:
    if not is_under_root(file_path, canon_root):
        return False
    if has_symlink_ancestor(file_path):
        return False
    file_path.unlink()
    return True


def prune_empty_dirs_under(target_dir: Path, canon_boundary: str) -> int:
    removed = 0
    if not target_dir.is_dir() or has_symlink_ancestor(target_dir):
        return 0
    dirs = []
    for dirpath, dirnames, _ in os.walk(str(target_dir), followlinks=False):
        dirnames[:] = [d for d in dirnames if not is_reparse_or_symlink(Path(dirpath, d))]
        dirs.append(Path(dirpath))
    for p in reversed(dirs):
        if not is_under_root(p, canon_boundary) or has_symlink_ancestor(p):
            continue
        try:
            p.rmdir()
            removed += 1
        except OSError:
            pass
    return removed


def extract_uuid_from_filename(name: str) -> str:
    m = UUID_RE.search(name)
    return m.group(1).lower() if m else ""


def read_session_meta(jsonl_path: Path) -> tuple[str, str, str] | None:
    try:
        with open(jsonl_path, "r", encoding="utf-8", errors="strict") as fh:
            line1 = fh.readline()
        if not line1:
            return None
        obj = json.loads(line1)
        payload = obj.get("payload")
        if not isinstance(payload, dict):
            return None
        sid = str(payload.get("id") or "").lower()
        orig = str(payload.get("originator") or "")
        src = payload.get("source") if isinstance(payload.get("source"), str) else ""
        return (sid, orig, src)
    except Exception:
        return None


def persist_owned_uuid(reg_path: Path, session_uuid: str) -> bool:
    if not session_uuid or has_symlink_ancestor(reg_path):
        return False
    try:
        reg_path.parent.mkdir(parents=True, exist_ok=True)
        if has_symlink_ancestor(reg_path):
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


def main() -> int:
    parser = argparse.ArgumentParser(
        prog="codex-gc",
        description="Desktop-protected garbage collector for codex-sol / codex_exec caches.",
    )
    parser.add_argument("--image-days", "-ImageDays", type=positive_days, default=7)
    parser.add_argument("--session-days", "-SessionDays", type=positive_days, default=7)
    parser.add_argument("--scratch-days", "-ScratchDays", type=positive_days, default=14)
    parser.add_argument("--include-scratch", "-IncludeScratch", action="store_true")
    parser.add_argument("--apply", "-Apply", action="store_true", help="Actually delete eligible files (default is DRY_RUN)")
    args = parser.parse_args()

    now_ts = datetime.datetime.now().timestamp()
    codex_home_env = os.environ.get("CODEX_HOME", "")
    codex_home = Path(codex_home_env).expanduser().absolute() if codex_home_env.strip() else Path.home() / ".codex"
    ag_brain = Path.home() / ".gemini" / "antigravity" / "brain"
    reg_path = codex_home / ".codex-sol-owned-sessions.txt"

    exec_owned_ids: set[str] = set()
    registered_ids: set[str] = set()
    desktop_protected_ids: set[str] = set()

    if reg_path.is_file() and not has_symlink_ancestor(reg_path):
        try:
            for line in reg_path.read_text(encoding="utf-8", errors="ignore").splitlines():
                t = line.strip().lower()
                if PURE_UUID_RE.match(t):
                    exec_owned_ids.add(t)
                    registered_ids.add(t)
        except OSError:
            pass

    # Protect archived_sessions first
    archived_root = codex_home / "archived_sessions"
    for af in safe_walk_files(archived_root, suffix=".jsonl"):
        meta = read_session_meta(af)
        fid = (meta[0] if meta and meta[0] else extract_uuid_from_filename(af.name))
        if fid and (meta is None or meta[1] != "codex_exec" or meta[2] != "exec"):
            desktop_protected_ids.add(fid)

    # Pass 1: Classify ALL session files
    sessions_root = codex_home / "sessions"
    session_cutoff = now_ts - args.session_days * 86400
    all_sessions = safe_walk_files(sessions_root, suffix=".jsonl")
    classified: list[tuple[Path, str, bool, int, float]] = []

    for sf in all_sessions:
        try:
            st = sf.stat()
        except OSError:
            continue
        meta = read_session_meta(sf)
        fid = (meta[0] if meta and meta[0] else extract_uuid_from_filename(sf.name))
        is_exec = (meta is not None) and (meta[1] == "codex_exec") and (meta[2] == "exec")
        if is_exec:
            if fid:
                exec_owned_ids.add(fid)
        else:
            if fid:
                desktop_protected_ids.add(fid)
        classified.append((sf, fid, is_exec, st.st_size, st.st_mtime))

    # Apply Desktop/unknown veto to both sessions and images
    exec_owned_ids.difference_update(desktop_protected_ids)

    exec_sess_n = exec_sess_b = prot_sess_n = prot_sess_b = 0
    elig_sessions: list[tuple[Path, str, int]] = []
    for sf, fid, is_exec, size, mtime in classified:
        vetoed = bool(fid and fid in desktop_protected_ids)
        if is_exec and not vetoed:
            exec_sess_n += 1
            exec_sess_b += size
            if mtime < session_cutoff:
                elig_sessions.append((sf, fid, size))
        else:
            prot_sess_n += 1
            prot_sess_b += size

    images_root = codex_home / "generated_images"
    sess_del_n = sess_del_b = sess_locked = 0
    if args.apply and elig_sessions and not has_symlink_ancestor(sessions_root):
        canon_sess = os.path.abspath(str(sessions_root)).rstrip(os.sep) + os.sep
        for sf, fid, size in elig_sessions:
            image_dir = images_root / fid
            if fid and fid not in registered_ids and not has_symlink_ancestor(image_dir) and image_dir.is_dir():
                if not persist_owned_uuid(reg_path, fid):
                    sess_locked += 1
                    continue
                registered_ids.add(fid)
            try:
                if safe_delete_file(sf, canon_sess):
                    sess_del_n += 1
                    sess_del_b += size
            except OSError:
                sess_locked += 1
        prune_empty_dirs_under(sessions_root, canon_sess)

    # Target 2: generated_images (strictly proven exec-owned UUID dirs)
    img_cutoff = now_ts - args.image_days * 86400
    exec_img_n = exec_img_b = prot_img_n = prot_img_b = 0
    elig_imgs: list[tuple[Path, int]] = []

    if images_root.is_dir() and not has_symlink_ancestor(images_root):
        for entry in images_root.iterdir():
            if is_reparse_or_symlink(entry) or not entry.is_dir():
                continue
            u = entry.name.lower()
            is_proven = (u in exec_owned_ids) and (u not in desktop_protected_ids)
            for f in safe_walk_files(entry):
                try:
                    st = f.stat()
                except OSError:
                    continue
                if is_proven:
                    exec_img_n += 1
                    exec_img_b += st.st_size
                    if st.st_mtime < img_cutoff:
                        elig_imgs.append((f, st.st_size))
                else:
                    prot_img_n += 1
                    prot_img_b += st.st_size

    img_del_n = img_del_b = img_locked = 0
    if args.apply and elig_imgs and not has_symlink_ancestor(images_root):
        canon_img = os.path.abspath(str(images_root)).rstrip(os.sep) + os.sep
        touched_dirs: set[Path] = set()
        for f, size in elig_imgs:
            try:
                if safe_delete_file(f, canon_img):
                    img_del_n += 1
                    img_del_b += size
                    touched_dirs.add(f.parent)
            except OSError:
                img_locked += 1
        for td in touched_dirs:
            prune_empty_dirs_under(td, canon_img)

    rows = [
        ("codex_exec_sessions", args.session_days, exec_sess_n, exec_sess_b, prot_sess_n, prot_sess_b, len(elig_sessions), sum(x[2] for x in elig_sessions), sess_del_n, sess_del_b, sess_locked),
        ("codex_exec_images", args.image_days, exec_img_n, exec_img_b, prot_img_n, prot_img_b, len(elig_imgs), sum(x[1] for x in elig_imgs), img_del_n, img_del_b, img_locked),
    ]

    if args.include_scratch and ag_brain.is_dir() and not has_symlink_ancestor(ag_brain):
        sc_cutoff = now_ts - args.scratch_days * 86400
        sc_n = sc_b = sc_elig_n = sc_elig_b = sc_del_n = sc_del_b = sc_locked = 0
        for conv_dir in ag_brain.iterdir():
            if is_reparse_or_symlink(conv_dir) or not conv_dir.is_dir():
                continue
            st_dir = conv_dir / "scratch" / "sol-tasks"
            if not st_dir.is_dir() or has_symlink_ancestor(st_dir):
                continue
            canon_st = os.path.abspath(str(st_dir)).rstrip(os.sep) + os.sep
            for f in safe_walk_files(st_dir):
                if f.suffix.lower() not in ALLOWED_SCRATCH_EXTS:
                    continue
                try:
                    st = f.stat()
                except OSError:
                    continue
                sc_n += 1
                sc_b += st.st_size
                if st.st_mtime < sc_cutoff:
                    sc_elig_n += 1
                    sc_elig_b += st.st_size
                    if args.apply:
                        try:
                            if safe_delete_file(f, canon_st):
                                sc_del_n += 1
                                sc_del_b += st.st_size
                        except OSError:
                            sc_locked += 1
            if args.apply:
                prune_empty_dirs_under(st_dir, canon_st)
        rows.append(("agy_scratch_sol_tasks", args.scratch_days, sc_n, sc_b, 0, 0, sc_elig_n, sc_elig_b, sc_del_n, sc_del_b, sc_locked))

    mode = "APPLIED" if args.apply else "DRY_RUN (no files deleted; pass --apply to reclaim)"
    now_str = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    print(f"=== CODEX-GC REPORT (DESKTOP-PROTECTED) | MODE: {mode} | {now_str} ===")
    print(f"Codex Home: {codex_home}")
    print(f"{'Target':<23} {'Days':>4} {'ExecFiles':>9} {'ExecMB':>9} {'ProtFiles':>9} {'ProtMB':>9} {'EligFiles':>9} {'EligMB':>9} {'DelFiles':>8} {'FreeMB':>8} {'Lock':>4}")
    print("-" * 112)
    for r in rows:
        print(
            f"{r[0]:<23} {r[1]:>4} {r[2]:>9} {r[3]/1048576:>9.2f} {r[4]:>9} {r[5]/1048576:>9.2f} "
            f"{r[6]:>9} {r[7]/1048576:>9.2f} {r[8]:>8} {r[9]/1048576:>8.2f} {r[10]:>4}"
        )

    free_gb = shutil.disk_usage(str(Path.home())).free / (1024 ** 3)
    print(f"\nHome volume free space: {free_gb:.2f} GB")
    print("PROTECTION SCOPE: Codex Desktop sessions, archived_sessions, Desktop/unproven generated_images, workspaces, auth.json, config.toml, skills, sqlite DBs, symlinks/reparse points, and files newer than retention window are excluded.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
