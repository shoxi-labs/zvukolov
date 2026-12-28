#!/bin/bash
# Slaže instalaciju i ZIP u mapu izlaz. FFmpeg uzima iz izdanja v0.6 i provjerava da je nepromijenjen.
set -euo pipefail
cd "$(dirname "$0")"
V=$(tr -d '[:space:]' < verzija.txt)
[[ $V =~ ^[0-9]+\.[0-9]+$ ]] || { echo "verzija.txt nije u obliku 0.7"; exit 1; }
strings -el program/Zvukolov.exe | grep -q "^$V\.0" || { echo "Zvukolov.exe nije verzija $V"; exit 1; }
grep -q "ZVUKOLOV $V" program/README.txt || { echo "README.txt nije za verziju $V"; exit 1; }

OLD=https://github.com/shoxi-labs/zvukolov/releases/download/v0.6
rm -rf rad izlaz; mkdir rad izlaz
curl -fsSL --retry 3 -o rad/stari.zip $OLD/Zvukolov.zip
curl -fsSL --retry 3 -o izlaz/FFmpeg-izvorni-kod.tar.gz $OLD/FFmpeg-izvorni-kod.tar.gz
sha256sum -c <<EOF
7cd9c8163e79ce92aa185a417e84a6c0e8154c6daae5da14ad5efd86cf7080cc  rad/stari.zip
1831e39a6f712e68435ac389a4c178ace83df9416144ee532e30b71160aaff4d  izlaz/FFmpeg-izvorni-kod.tar.gz
EOF

unzip -q rad/stari.zip 'Zvukolov/ffmpeg/*' -d rad
cp program/* rad/Zvukolov/
(cd rad && zip -qr9 ../izlaz/Zvukolov.zip Zvukolov)
makensis -V2 -INPUTCHARSET UTF8 -DVERSION="$V" -DSRC="$PWD/rad/Zvukolov" instalacija/setup.nsi
mv instalacija/Zvukolov-Setup.exe izlaz/

# U instalaciji moraju biti isti fajlovi kao u ZIP-u.
7z x -y -orad/provjera izlaz/Zvukolov-Setup.exe >/dev/null
(cd rad/Zvukolov && find . -type f -print0 | while IFS= read -r -d '' f; do cmp "$f" "../provjera/$f"; done)
unzip -tq izlaz/Zvukolov.zip
ls -l izlaz
