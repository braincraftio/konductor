"""Start the Konductor Helix launcher in a pty and flood it with wheel events.

A Steel selection-did-change hook queues one job callback per selection
change, and a mouse-wheel scroll changes the selection on every step. The
main thread both fires the hook and drains the bounded job channel, so a
burst that fills the channel leaves it spinning in send_blocking: the editor
pegs a core and stops reading input. steel-selection-coalesce.patch keeps one
queued callback per view.

Usage: helix-wheel-check <hx> [events]
Opens a 5000-line file, waits for Steel init (scopeline registers the hook),
writes <events> (default 2000) SGR wheel-down events while draining the
editor's output, waits until its output is quiet (it applied the queued
scroll steps), then sends :q!. Exit 0 when the editor accepts every event,
settles and quits; exit 1 otherwise.
"""

import faulthandler
import os
import pty
import select
import signal
import sys
import tempfile
import time

INIT_TIMEOUT = 60.0
STALL_TIMEOUT = 20.0
# With Steel loaded the editor spends a few ms per queued scroll step after
# the flood, so settling takes seconds; the bound only catches an editor that
# never settles.
SETTLE_TIMEOUT = 120.0
QUIET = 1.0
QUIT_TIMEOUT = 20.0

# The driver itself never blocks past its own deadlines. If it does, dump
# every thread's stack and exit, so the build log names the blocking call.
faulthandler.dump_traceback_later(
    INIT_TIMEOUT + STALL_TIMEOUT + SETTLE_TIMEOUT + QUIT_TIMEOUT + 20, exit=True
)


def progress(message: str) -> None:
    print(f"wheel-check: {message}", file=sys.stderr, flush=True)


hx = sys.argv[1]
events = int(sys.argv[2]) if len(sys.argv) > 2 else 2000
work = tempfile.mkdtemp()
with open(os.path.join(work, "file.txt"), "w") as handle:
    for n in range(5000):
        handle.write(f"line {n} konductor wheel check\n")
env = dict(
    os.environ,
    HOME=work,
    XDG_CONFIG_HOME=os.path.join(work, "config"),
    XDG_DATA_HOME=os.path.join(work, "data"),
    XDG_CACHE_HOME=os.path.join(work, "cache"),
    TERM="xterm-256color",
    COLUMNS="160",
    LINES="48",
)
log_path = os.path.join(work, "cache", "helix", "helix.log")

pid, fd = pty.fork()
if pid == 0:
    os.chdir(work)
    os.execve(hx, [hx, "-v", "file.txt"], env)
progress(f"editor pid {pid}")


def read_log() -> str:
    try:
        with open(log_path) as handle:
            return handle.read()
    except OSError:
        return ""


def answer(chunk: bytes) -> None:
    # Helix queries primary device attributes and the background colour at
    # startup; a terminal answers both, so the driver does too.
    if b"\x1b[c" in chunk:
        os.write(fd, b"\x1b[?62;22c")
    if b"\x1b]11;?" in chunk:
        os.write(fd, b"\x1b]11;rgb:3030/3434/4646\x1b\\")


def pump(seconds: float) -> bool:
    """Read and answer the editor for `seconds`; False once it closes the pty."""
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        ready, _, _ = select.select([fd], [], [], 0.05)
        if ready:
            try:
                chunk = os.read(fd, 65536)
            except OSError:
                return False
            if not chunk:
                return False
            answer(chunk)
    return True


def stop(code: int, message: str) -> None:
    os.kill(pid, signal.SIGKILL)
    # Close the pty master before reaping (see plugin-check.py: on macOS a
    # killed process otherwise stays in exit closing its terminal).
    os.close(fd)
    os.waitpid(pid, 0)
    if code:
        print(read_log(), file=sys.stderr)
        print(f"FAIL: {message}", file=sys.stderr)
    else:
        print(f"ok: {message}")
    sys.exit(code)


deadline = time.monotonic() + INIT_TIMEOUT
while "Finished loading init.scm!" not in read_log():
    if time.monotonic() > deadline:
        stop(1, f"Steel init did not finish within {INIT_TIMEOUT:.0f} s")
    if not pump(0.2):
        stop(1, "editor exited before Steel init finished")
# Plugins enable themselves from callbacks queued during init.
pump(2)

sequence = b"\x1b[<65;40;20M"
pending = sequence * events
os.set_blocking(fd, False)
started = time.monotonic()
last_progress = started
# Write and drain in one loop: the editor blocks on its own output when the
# pty output buffer is full, and then stops reading input.
while pending and time.monotonic() - last_progress < STALL_TIMEOUT:
    readable, writable, _ = select.select([fd], [fd], [], 0.05)
    if readable:
        try:
            chunk = os.read(fd, 65536)
        except BlockingIOError:
            chunk = b"\0"
        except OSError:
            chunk = b""
        if not chunk:
            os.set_blocking(fd, True)
            stop(1, "editor exited during the wheel flood")
        answer(chunk)
    if writable:
        try:
            written = os.write(fd, pending[:4096])
        except BlockingIOError:
            written = 0
        if written:
            pending = pending[written:]
            last_progress = time.monotonic()
os.set_blocking(fd, True)
accepted = events - len(pending) // len(sequence)
progress(f"editor accepted {accepted}/{events} wheel events in {time.monotonic() - started:.1f} s")
if pending:
    stop(1, f"editor stopped reading input after {accepted}/{events} wheel events")

settle_started = time.monotonic()
last_output = settle_started
while time.monotonic() - last_output < QUIET:
    if time.monotonic() - settle_started > SETTLE_TIMEOUT:
        stop(1, f"editor output did not settle within {SETTLE_TIMEOUT:.0f} s of the wheel flood")
    ready, _, _ = select.select([fd], [], [], 0.05)
    if ready:
        try:
            chunk = os.read(fd, 65536)
        except OSError:
            chunk = b""
        if not chunk:
            stop(1, "editor exited while applying the wheel flood")
        answer(chunk)
        last_output = time.monotonic()
progress(f"editor settled {last_output - settle_started:.1f} s after the flood")

# ESC alone first: ESC followed by ':' in one read parses as Alt-:.
os.write(fd, b"\x1b")
pump(0.5)
os.write(fd, b":q!\r")
deadline = time.monotonic() + QUIT_TIMEOUT
while time.monotonic() < deadline:
    if not pump(0.2):
        os.close(fd)
        os.waitpid(pid, 0)
        print(f"ok: editor accepted {events} wheel events and quit")
        sys.exit(0)
stop(1, f"editor did not quit within {QUIT_TIMEOUT:.0f} s of :q! after the wheel flood")
