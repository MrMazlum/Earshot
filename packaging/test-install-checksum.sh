#!/bin/sh
# Regression test for install.sh's SHA-256 check. Three cases:
#   1. a sums file that records the wrong digest: install.sh must refuse;
#   2. a sums file written the way the release job writes it (sha256sum run
#      inside the download folder, bare filename): install.sh must install;
#   3. no sums file on the release: install.sh must warn and install.
# No network: curl and uname are shadowed by stubs that serve fixtures from a
# temp dir.
#
#   sh packaging/test-install-checksum.sh

set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
INSTALLER="$SCRIPT_DIR/../install.sh"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT INT TERM

TARBALL="earshot-receiver-linux-x86_64.tar.gz"
mkdir -p "$T/src" "$T/fixture" "$T/bin"
printf 'not a real binary\n' > "$T/src/earshot-receiver"
printf 'not a real binary\n' > "$T/src/earshot-tray"
tar -czf "$T/fixture/$TARBALL" -C "$T/src" earshot-receiver earshot-tray

cat > "$T/bin/curl" <<EOF
#!/bin/sh
# Called as: curl -fsSL -o DEST URL
dest=\$3
url=\$4
case "\$url" in
  */SHA256SUMS.txt) [ -f "$T/fixture/SHA256SUMS.txt" ] || exit 22; cp "$T/fixture/SHA256SUMS.txt" "\$dest" ;;
  */$TARBALL) cp "$T/fixture/$TARBALL" "\$dest" ;;
  *) exit 22 ;;
esac
EOF
cat > "$T/bin/uname" <<'EOF'
#!/bin/sh
echo x86_64
EOF
chmod +x "$T/bin/curl" "$T/bin/uname"

# Case 1: the sums file records the wrong digest, as a tampered or corrupted
# download would be checked against.
BAD_HASH="$(printf '%064d' 0)"
printf '%s  %s\n' "$BAD_HASH" "$TARBALL" > "$T/fixture/SHA256SUMS.txt"

rc=0
PATH="$T/bin:$PATH" sh "$INSTALLER" --prefix "$T/prefix-bad" > "$T/out-bad" 2>&1 || rc=$?

if [ "$rc" -eq 0 ] || [ -e "$T/prefix-bad/bin/earshot-receiver" ]; then
  echo "FAIL: install.sh installed a tarball whose SHA-256 does not match SHA256SUMS.txt (exit $rc)"
  cat "$T/out-bad"
  exit 1
fi

echo "ok: tarball with a mismatched SHA-256 was refused (exit $rc)"

# Case 2: the sums file exactly as the release job generates it.
(cd "$T/fixture" && sha256sum "$TARBALL" > SHA256SUMS.txt)

rc=0
PATH="$T/bin:$PATH" sh "$INSTALLER" --prefix "$T/prefix-good" > "$T/out-good" 2>&1 || rc=$?

if [ "$rc" -ne 0 ] || [ ! -f "$T/prefix-good/bin/earshot-receiver" ] || [ ! -f "$T/prefix-good/bin/earshot-tray" ]; then
  echo "FAIL: install.sh refused or failed to install a tarball whose SHA-256 matches SHA256SUMS.txt (exit $rc)"
  cat "$T/out-good"
  exit 1
fi

if ! cmp -s "$T/src/earshot-receiver" "$T/prefix-good/bin/earshot-receiver"; then
  echo "FAIL: installed earshot-receiver does not match the one in the tarball"
  exit 1
fi

echo "ok: tarball with a matching SHA-256 was installed"

# Case 3: the release has no SHA256SUMS.txt (the download fails). The installer
# must warn that the tarball is unverified and still install it.
rm -f "$T/fixture/SHA256SUMS.txt"

rc=0
PATH="$T/bin:$PATH" sh "$INSTALLER" --prefix "$T/prefix-nosums" > "$T/out-nosums" 2>&1 || rc=$?

if [ "$rc" -ne 0 ] || [ ! -f "$T/prefix-nosums/bin/earshot-receiver" ] || [ ! -f "$T/prefix-nosums/bin/earshot-tray" ]; then
  echo "FAIL: install.sh refused to install a release with no SHA256SUMS.txt (exit $rc)"
  cat "$T/out-nosums"
  exit 1
fi

if ! grep -q "^warning: could not download SHA256SUMS.txt" "$T/out-nosums"; then
  echo "FAIL: install.sh installed without SHA256SUMS.txt but printed no warning"
  cat "$T/out-nosums"
  exit 1
fi

echo "ok: release without SHA256SUMS.txt installed with a warning"
