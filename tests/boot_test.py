#!/usr/bin/env python3
"""Boot a WriteOS ISO in QEMU and check that the desktop appears.

Usage: boot_test.py ISO [--timeout 600] [--mem 1024] [--out DIR]

Every 15 s it takes a screenshot through the QEMU monitor. It passes
when the top of the screen shows the WriteOS menu bar: a band of pure
white rows with a black line under it. A text console (black, grey
text) or the boot menu never looks like that.

Writes DIR/screenshot.png (the last screen) and DIR/serial.log.
Standard library only, so it runs on a bare CI machine.
"""
import argparse
import os
import shutil
import socket
import struct
import subprocess
import sys
import time
import zlib


def read_ppm(path):
    """Return (width, height, rgb_bytes) from a binary P6 PPM."""
    with open(path, "rb") as f:
        data = f.read()
    fields, pos = [], 0
    while len(fields) < 4:  # magic, width, height, maxval
        while data[pos:pos + 1].isspace():
            pos += 1
        if data[pos:pos + 1] == b"#":
            pos = data.index(b"\n", pos) + 1
            continue
        end = pos
        while not data[end:end + 1].isspace():
            end += 1
        fields.append(data[pos:end])
        pos = end
    pos += 1  # single whitespace before pixel data
    if fields[0] != b"P6":
        raise ValueError("not a P6 PPM")
    w, h = int(fields[1]), int(fields[2])
    return w, h, data[pos:pos + w * h * 3]


def write_png(path, w, h, rgb):
    """Minimal RGB PNG writer (no Pillow on the runner)."""
    raw = b"".join(b"\x00" + rgb[y * w * 3:(y + 1) * w * 3] for y in range(h))

    def chunk(kind, body):
        return (struct.pack(">I", len(body)) + kind + body
                + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF))

    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)))
        f.write(chunk(b"IDAT", zlib.compress(raw, 9)))
        f.write(chunk(b"IEND", b""))


def row_fraction(w, rgb, y, colour):
    """Fraction of pixels in row y that are exactly `colour` (r, g, b)."""
    row = rgb[y * w * 3:(y + 1) * w * 3]
    target = bytes(colour)
    hits = sum(1 for x in range(0, len(row), 3) if row[x:x + 3] == target)
    return hits / w


def looks_like_desktop(w, h, rgb):
    """True if the WriteOS menu bar is at the top of the screen."""
    if h < 100:
        return False, "screen too small"
    # The bar is 22 px: rows near the top should be mostly pure white
    # (text glyphs take a little), then a black border line under it.
    white_rows = sum(
        1 for y in range(2, 18) if row_fraction(w, rgb, y, (255, 255, 255)) > 0.6
    )
    black_line = any(
        row_fraction(w, rgb, y, (0, 0, 0)) > 0.9 for y in range(18, 30)
    )
    ok = white_rows >= 12 and black_line
    return ok, f"white rows {white_rows}/16, black line {black_line}"


def monitor(sock_path, command):
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
        s.settimeout(10)
        s.connect(sock_path)
        s.recv(4096)  # banner
        s.sendall(command.encode() + b"\n")
        time.sleep(1)
        try:
            s.recv(4096)
        except socket.timeout:
            pass


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("iso")
    ap.add_argument("--timeout", type=int, default=600)
    ap.add_argument("--mem", type=int, default=1024)
    ap.add_argument("--out", default="boot-test")
    args = ap.parse_args()

    os.makedirs(args.out, exist_ok=True)
    mon = os.path.abspath(os.path.join(args.out, "qemu-monitor.sock"))
    serial = os.path.abspath(os.path.join(args.out, "serial.log"))
    ppm = os.path.abspath(os.path.join(args.out, "screen.ppm"))
    png = os.path.join(args.out, "screenshot.png")

    accel = "kvm" if os.access("/dev/kvm", os.W_OK) else "tcg"
    print(f"Booting {args.iso} with {args.mem} MB RAM, accel={accel}", flush=True)
    qemu = subprocess.Popen([
        shutil.which("qemu-system-x86_64") or "qemu-system-x86_64",
        "-accel", accel, "-m", str(args.mem), "-smp", "1",
        "-cdrom", args.iso, "-boot", "d",
        "-vga", "std", "-display", "none",
        "-serial", f"file:{serial}",
        "-monitor", f"unix:{mon},server,nowait",
        "-nic", "user,model=e1000",
    ])

    start, passed, reason = time.time(), False, "no screenshot yet"
    try:
        while time.time() - start < args.timeout:
            time.sleep(15)
            if qemu.poll() is not None:
                reason = f"QEMU exited with code {qemu.returncode}"
                break
            try:
                monitor(mon, f"screendump {ppm}")
                w, h, rgb = read_ppm(ppm)
            except (OSError, ValueError) as e:
                reason = f"screenshot failed: {e}"
                continue
            write_png(png, w, h, rgb)
            passed, reason = looks_like_desktop(w, h, rgb)
            elapsed = int(time.time() - start)
            print(f"[{elapsed:4d}s] {w}x{h}: {reason}", flush=True)
            if passed:
                # Give the editor a moment to draw for a nicer screenshot.
                time.sleep(10)
                monitor(mon, f"screendump {ppm}")
                write_png(png, *read_ppm(ppm))
                break
    finally:
        qemu.kill()
        qemu.wait()

    if passed:
        print(f"PASS: desktop is up after {int(time.time() - start)} s")
        return 0
    print(f"FAIL: {reason}")
    print("--- last 40 lines of serial.log ---")
    try:
        with open(serial, errors="replace") as f:
            print("".join(f.readlines()[-40:]))
    except OSError:
        pass
    return 1


if __name__ == "__main__":
    sys.exit(main())
