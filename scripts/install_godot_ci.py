"""Install the pinned official Godot 4.8 editor + Windows release template.

Downloads only the relevant template member via a HTTP byte range rather than
the full 1.35GB pack. Both extracted binaries are verified against pinned hashes.
"""
import hashlib
import io
import os
import pathlib
import struct
import urllib.request
import zipfile
import zlib

BASE = "https://github.com/godotengine/godot-builds/releases/download/4.8-stable/"
LINUX_BINARY = "Godot_v4.8-stable_linux.x86_64"
LINUX_SHA = "282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a"
WINDOWS_SHA = "582330ed96d4981bc408e6db5cf2c46033c5e46c43254f229a6ab1ee1711f9eb"
WINDOWS_OFFSET = 1313683665
WINDOWS_END = 1351034594
WINDOWS_COMPRESSED = 37350836
WINDOWS_SIZE = 104544768


def fetch(url, start=None, end=None):
    headers = {"User-Agent": "TLD-Godot-CI/1.0"}
    if start is not None:
        headers["Range"] = f"bytes={start}-{end}"
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=120) as response:
        if start is not None:
            expected = f"bytes {start}-{end}/"
            if response.status != 206 or not response.headers.get("Content-Range", "").startswith(expected):
                raise RuntimeError("Official template server did not return the expected byte range")
            blob = response.read(end-start+2)
            if len(blob) != end-start+1:
                raise RuntimeError("Incomplete template member")
            return blob
        return response.read(200_000_000)


def verify(blob, expected):
    if hashlib.sha256(blob).hexdigest() != expected:
        raise RuntimeError("Godot binary checksum mismatch")


if __name__ == "__main__":
    linux = pathlib.Path("ci-tools")
    linux.mkdir(exist_ok=True)
    editor = linux / "godot"
    template = pathlib.Path.home() / ".local/share/godot/export_templates/4.8.stable/windows_release_x86_64.exe"
    template.parent.mkdir(parents=True, exist_ok=True)

    if not editor.exists():
        with zipfile.ZipFile(io.BytesIO(fetch(BASE + LINUX_BINARY + ".zip"))) as package:
            executable = package.read(LINUX_BINARY)
        verify(executable, LINUX_SHA)
        editor.write_bytes(executable)
        editor.chmod(0o755)
    else:
        verify(editor.read_bytes(), LINUX_SHA)

    if not template.exists():
        archive_member = fetch(BASE + "Godot_v4.8-stable_export_templates.tpz", WINDOWS_OFFSET, WINDOWS_END)
        h = struct.unpack_from("<4s5H3L2H", archive_member)
        if h[0] != b"PK\x03\x04":
            raise RuntimeError("Unexpected template ZIP header")
        offset = 30 + h[-2] + h[-1]
        executable = zlib.decompress(archive_member[offset : offset + WINDOWS_COMPRESSED], -15)
        if len(executable) != WINDOWS_SIZE:
            raise RuntimeError("Unexpected template member size")
        verify(executable, WINDOWS_SHA)
        template.write_bytes(executable)
    else:
        verify(template.read_bytes(), WINDOWS_SHA)
    print("Verified Godot 4.8 editor and Windows release template")
