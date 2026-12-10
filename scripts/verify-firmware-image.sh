#!/usr/bin/env bash
# Validate a locally supplied BC-250 firmware image before it is analyzed or patched.
# This script never flashes anything.

set -u

usage() {
    cat <<'EOF'
Usage: verify-firmware-image.sh IMAGE

Checks:
  - file exists and is a regular file
  - exact BC-250 firmware size (16,777,216 bytes)
  - rejects saved HTML pages masquerading as .ROM files
  - calculates SHA-256 and MD5
  - recognizes several publicly documented community image hashes

No firmware is written or modified.
EOF
}

if [ "$#" -ne 1 ] || [ "${1:-}" = -h ] || [ "${1:-}" = --help ]; then
    usage
    exit 2
fi

image=$1
if [ ! -f "$image" ]; then
    echo "ERROR: not a regular file: $image" >&2
    exit 2
fi

size=$(stat -c '%s' "$image")
sha256=$(sha256sum "$image" | awk '{print $1}')
md5=$(md5sum "$image" | awk '{print $1}')
first16=$(head -c 16 "$image" | od -An -tx1 | tr -d ' \n')

printf 'file:    %s\n' "$image"
printf 'size:    %s bytes\n' "$size"
printf 'sha256:  %s\n' "$sha256"
printf 'md5:     %s\n' "$md5"
printf 'first16: %s\n' "$first16"

status=0

if [ "$size" -ne 16777216 ]; then
    echo 'ERROR: a BC-250 firmware image must be exactly 16,777,216 bytes.' >&2
    status=1
fi

case "$first16" in
    0a0a0a0a0a3c21444f43545950452068*|3c21444f43545950452068746d6c3e*)
        echo 'ERROR: this file starts as HTML, not firmware. Do not flash it.' >&2
        status=1
        ;;
esac

if [ "$size" -eq 16777216 ]; then
    nonzero_hex=$(od -An -v -tx1 "$image" 2>/dev/null | tr -d '0 \n')
    if [ -z "$nonzero_hex" ]; then
        echo 'ERROR: image appears to be all zero bytes.' >&2
        status=1
    fi
fi

recognized=0
case "$sha256" in
    48fbe5d366e6a56e2fdffdca848426216ba1f083610dab63db89d2f4e6c940b5)
        echo 'match:   BC250_3.00_CHIPSETMENU.ROM — community P3.00 Chipset Menu image'
        echo 'note:    MD5 should be d298267029fbbe9d29b0bfa0db5fbf9e for RescueMei DXEv3 delta input'
        recognized=1
        ;;
    0d6f136cb120cf3b2de26d5c4d7f255604fdbf4b9442af5ba55419b95b89aa82)
        echo 'match:   Robin5.00 — stock P5.00 image'
        recognized=1
        ;;
    07595ca3aecf8a4caa28a397b5298f3946a1b769f87b16f67adc369c3f69045c)
        echo 'match:   BC250_3.00.ROM — stock P3.00 image (community-published hash)'
        recognized=1
        ;;
    ee6150dfed33bd05ea46063a352549416fdf3f45fa0e5edac2a68ef78d71083c)
        echo 'match:   BC250_2.00.bin — stock P2.00 image (community-published hash)'
        recognized=1
        ;;
esac

if [ "$recognized" -eq 0 ]; then
    echo 'note:    hash is not one of the known public BC-250 images tracked by this script'
    echo '         this can still be a valid personal backup or a new mod; identify it before use'
fi

if [ "$md5" = d298267029fbbe9d29b0bfa0db5fbf9e ]; then
    echo 'md5:     matches the input expected by RescueMei BC250-DXEv3 xdelta patching'
fi

if [ "$status" -eq 0 ]; then
    echo 'result:  structural checks passed'
else
    echo 'result:  failed; do not use this file as firmware' >&2
fi

exit "$status"
