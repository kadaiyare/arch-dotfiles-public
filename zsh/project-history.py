"""Store zsh history metadata separately and select a command without running it."""

import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys


STATE = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
DATABASE = STATE / "terminal-workflow" / "history.sqlite3"
CONTROL = re.compile(r"[\x00-\x1f\x7f-\x9f]")


def project(directory):
    path = Path(directory).resolve()
    for parent in (path, *path.parents):
        if (parent / ".git").exists():
            return str(parent)
    return str(path)


def record(directory, status):
    command = sys.stdin.read()
    if not command or command.startswith(" ") or len(command) > 65536:
        return

    os.umask(0o077)
    DATABASE.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with sqlite3.connect(DATABASE, timeout=0.25) as db:
        db.execute(
            "CREATE TABLE IF NOT EXISTS runs ("
            "id INTEGER PRIMARY KEY, project TEXT, directory TEXT, "
            "status INTEGER, command TEXT)"
        )
        db.execute(
            "CREATE UNIQUE INDEX IF NOT EXISTS runs_command "
            "ON runs(project, directory, command)"
        )
        inserted = db.execute(
            "INSERT OR REPLACE INTO runs(project, directory, status, command) "
            "VALUES (?, ?, ?, ?)",
            (project(directory), directory, int(status), command),
        )
        db.execute("DELETE FROM runs WHERE id <= ?", (inserted.lastrowid - 10000,))


def recorded_rows(directory):
    try:
        with sqlite3.connect(DATABASE.as_uri() + "?mode=ro", uri=True, timeout=0.25) as db:
            return db.execute(
                "SELECT project = ?, directory, status, command FROM runs "
                "ORDER BY 1 DESC, id DESC",
                (project(directory),),
            ).fetchall()
    except sqlite3.Error:
        return []


def display(value):
    return CONTROL.sub(" ", value.replace("\n", " ↵ "))


def select(directory, query):
    history = sys.stdin.buffer.read().decode(errors="surrogateescape")
    rows = recorded_rows(directory)
    rows.extend((False, "", None, command) for command in history.split("\0") if command)
    seen, candidates, commands = set(), [], []
    for local, cwd, status, command in rows:
        if command in seen:
            continue
        seen.add(command)
        commands.append(command)
        location = display(cwd.replace(str(Path.home()) + "/", "~/", 1)) if cwd else "unknown"
        result = str(status) if status is not None else "–"
        scope = "project" if local else "other" if cwd else "history"
        candidates.append(f"{len(commands)}\t{scope:<7} {result:>3}  {location}\t{display(command)}")

    if not candidates:
        return 1
    env = os.environ.copy()
    env.pop("FZF_DEFAULT_OPTS", None)
    env.pop("FZF_DEFAULT_OPTS_FILE", None)
    picker = subprocess.run(
        [
            "fzf", "--no-sort", "--no-multi", "--delimiter=\t", "--with-nth=2..",
            "--accept-nth=1", "--height=70%", "--layout=reverse", "--border",
            "--prompt=History › ", "--header=Scope   Exit  Directory | Command",
            "--color=light,fg:#4c4f69,bg:#eff1f5,hl:#8839ef,"
            "fg+:#4c4f69,bg+:#dce0e8,hl+:#8839ef,pointer:#7287fd,prompt:#1e66f5",
            "--query=" + query,
        ],
        input="\n".join(candidates).encode(errors="replace") + b"\n",
        stdout=subprocess.PIPE,
        env=env,
        check=False,
    )
    if picker.returncode or not picker.stdout.strip().isdigit():
        return 1
    index = int(picker.stdout) - 1
    if not 0 <= index < len(commands):
        return 1
    sys.stdout.buffer.write(commands[index].encode(errors="surrogateescape"))
    return 0


if __name__ == "__main__":
    action, directory, argument = sys.argv[1:]
    if action == "record":
        record(directory, argument)
    elif action == "select":
        raise SystemExit(select(directory, argument))
