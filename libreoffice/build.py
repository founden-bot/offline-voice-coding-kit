"""Builds libreoffice/dist/yap-libreoffice-1.0.1.oxt cleanly."""

import shutil
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DIST = ROOT / "dist"
OUT = DIST / "yap-libreoffice-1.0.1.oxt"

FILES = [
    "META-INF/manifest.xml",
    "description.xml",
    "Addons.xcu",
    "yap_uno.py",
    "pythonpath/yap_core.py",
    "description-en.txt",
    "description-de.txt",
    "LICENSE",
    "icon.png",
]


def main() -> None:
    icon = ROOT / "icon.png"
    src_icon = ROOT.parent / ".attachments" / "yap-icon-256.png"
    if not icon.exists() and src_icon.exists():
        shutil.copy2(src_icon, icon)
    DIST.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(OUT, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for rel in FILES:
            path = ROOT / rel
            if not path.is_file():
                raise FileNotFoundError(f"Missing required extension file: {rel}")
            zf.write(path, arcname=rel)
    print(f"Built {OUT} ({OUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
