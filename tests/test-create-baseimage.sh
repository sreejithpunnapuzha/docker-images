#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -f "$tmp/sudo" "$tmp/mmdebstrap" "$tmp/podman" "$tmp/log"; rmdir "$tmp"' EXIT

cat > "$tmp/sudo" <<'EOF'
#!/usr/bin/env bash
printf 'sudo %s\n' "$*" >> "$TEST_LOG"
EOF
cat > "$tmp/mmdebstrap" <<'EOF'
#!/usr/bin/env bash
printf 'mmdebstrap %s\n' "$*" >> "$TEST_LOG"
printf 'rootfs'
EOF
cat > "$tmp/podman" <<'EOF'
#!/usr/bin/env bash
printf 'podman %s\n' "$*" >> "$TEST_LOG"
if [[ "$1" == import || "$1" == login ]]; then
	cat > /dev/null
fi
EOF
chmod +x "$tmp/sudo" "$tmp/mmdebstrap" "$tmp/podman"
export PATH="$tmp:$PATH" TEST_LOG="$tmp/log"

for arch in amd64 arm64; do
	: > "$TEST_LOG"
	bash "$root/baseimage/create-baseimage" resolute example.test user "" false "$arch" "test-$arch"
	grep -F -- "--architectures=$arch" "$TEST_LOG" > /dev/null
	grep -F -- "podman import --arch $arch - example.test/user/ubuntu:test-$arch" "$TEST_LOG" > /dev/null
	if [[ "$arch" == arm64 ]]; then
		grep -F 'https://ports.ubuntu.com/ubuntu-ports resolute-security' "$TEST_LOG" > /dev/null
	else
		grep -F 'https://security.ubuntu.com/ubuntu resolute-security' "$TEST_LOG" > /dev/null
	fi
done

: > "$TEST_LOG"
bash "$root/baseimage/create-baseimage" noble example.test user test-password true arm64 test-published
grep -F 'podman login example.test -u user --password-stdin' "$TEST_LOG" > /dev/null
grep -F 'podman push example.test/user/ubuntu:test-published' "$TEST_LOG" > /dev/null

: > "$TEST_LOG"
bash "$root/baseimage/create-baseimage" jammy example.test user "" false
grep -F -- '--architectures=amd64' "$TEST_LOG" > /dev/null
grep -F 'podman import --arch amd64 - example.test/user/ubuntu:jammy' "$TEST_LOG" > /dev/null

: > "$TEST_LOG"
if bash "$root/baseimage/create-baseimage" resolute example.test user "" false riscv64; then
	echo "Unsupported architecture was accepted" >&2
	exit 1
fi
if [[ -s "$TEST_LOG" ]]; then
	echo "Unsupported architecture invoked build commands" >&2
	exit 1
fi

: > "$TEST_LOG"
if bash "$root/baseimage/create-baseimage" resolute example.test user "" true arm64; then
	echo "Missing registry password was accepted" >&2
	exit 1
fi
if [[ -s "$TEST_LOG" ]]; then
	echo "Missing password invoked build commands" >&2
	exit 1
fi

echo "Ubuntu base architecture tests passed"
