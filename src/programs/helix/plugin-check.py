"""Start the Konductor Helix launcher in a pty and assert on helix.log.

Every native Steel plugin must register and the Steel init must finish
without errors. steel-core dylib.rs compares the plugin's abi_stable layout
with the editor's: a version-only difference loads with a warning, and an
incompatible layout or a missing header panics during init, so init never
finishes. Neither shows in a build; only a started editor reveals it.

Usage: helix-plugin-check <hx> <native dir> [<shadow library>]
<native dir> holds the native libraries the launcher links into
$STEEL_HOME/native. Exit 0 when init finishes, each library registers and
no ERROR line is logged; exit 1 otherwise, after printing the log.

<shadow library> is copied over the first native library's name in
$STEEL_HOME/native before start. The launcher keeps a regular file there,
so Steel loads the shadow instead; the self-test passes a library without
an abi_stable header to prove the check fails on a load failure.
"""

import faulthandler
import os
import pty
import select
import shutil
import signal
import sys
import tempfile
import time

TIMEOUT = 60.0

# The driver itself never blocks past its own deadline. If it does, dump
# every thread's stack and exit, so the build log names the blocking call.
faulthandler.dump_traceback_later(TIMEOUT + 20, exit=True)


def progress(message: str) -> None:
    print(f"plugin-check: {message}", file=sys.stderr, flush=True)


# steel-core steel_vm/dylib.rs loads files whose extension is Rust's
# std::env::consts::DLL_EXTENSION: dylib on macOS, so on Linux.
SUFFIX = ".dylib" if sys.platform == "darwin" else ".so"

hx, native = sys.argv[1], sys.argv[2]
libraries = sorted(
    name.removesuffix(SUFFIX) for name in os.listdir(native) if name.endswith(SUFFIX)
)
if not libraries:
    sys.exit(f"FAIL: no native libraries in {native}")
work = tempfile.mkdtemp()
with open(os.path.join(work, "file.txt"), "w") as handle:
    handle.write("konductor\n")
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
if len(sys.argv) > 3:
    native_home = os.path.join(work, "data", "steel", "native")
    os.makedirs(native_home)
    shutil.copyfile(sys.argv[3], os.path.join(native_home, libraries[0] + SUFFIX))

progress(f"starting {hx} with {', '.join(libraries)} in {work}")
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


# Helix queries primary device attributes and the background colour at
# startup; a terminal answers both, so the driver does too.
started = time.monotonic()
deadline = started + TIMEOUT
log = ""
# Seconds after start at which the editor closed its terminal (it exited or
# crashed); None while it is still running.
exited_after = None
while time.monotonic() < deadline:
    ready, _, _ = select.select([fd], [], [], 0.1)
    if ready:
        try:
            chunk = os.read(fd, 65536)
        except OSError:
            chunk = b""
        if not chunk:
            exited_after = time.monotonic() - started
            break
        if b"\x1b[c" in chunk:
            os.write(fd, b"\x1b[?62;22c")
        if b"\x1b]11;?" in chunk:
            os.write(fd, b"\x1b]11;rgb:3030/3434/4646\x1b\\")
    log = read_log()
    if "Finished loading init.scm!" in log:
        break

progress(f"stopping editor after {time.monotonic() - started:.1f} s")
os.kill(pid, signal.SIGKILL)
# Close the pty master before reaping: once the driver stops reading, the
# editor's terminal holds unread output, and on macOS a killed process stays
# in exit closing that terminal, so waitpid never returns (observed on
# aarch64-darwin). Hanging up the terminal lets the exit complete.
os.close(fd)
os.waitpid(pid, 0)
progress("editor stopped")
log = read_log()

failures = []
if "Finished loading init.scm!" not in log:
    if exited_after is not None:
        failures.append(f"editor exited after {exited_after:.1f} s before Steel init finished")
    else:
        failures.append(f"Steel init did not finish within {TIMEOUT:.0f} s")
failures.extend(
    f"native library {stem} did not register"
    for stem in libraries
    if f"Registering dylib: {stem} " not in log
)
errors = [line for line in log.splitlines() if " [ERROR] " in line]
failures.extend(f"logged: {line}" for line in errors)

if failures:
    print(log, file=sys.stderr)
    for failure in failures:
        print(f"FAIL: {failure}", file=sys.stderr)
    sys.exit(1)
print(f"ok: init finished; registered {', '.join(libraries)}")
