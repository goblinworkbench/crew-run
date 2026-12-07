#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export PATH="$tmp:$PATH"
export RECEIPT="$tmp/args"
cat > "$tmp/systemd-run" <<'MOCK'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$RECEIPT"
exit 37
MOCK
chmod +x "$tmp/systemd-run"

expect_status() {
    local expected=$1 actual=0
    shift
    "$@" || actual=$?
    [[ $actual == "$expected" ]] || {
        printf 'Expected status %s, got %s\n' "$expected" "$actual" >&2
        exit 1
    }
}

expect_status 2 ./crew-run --mem
expect_status 2 ./crew-run --mem infinity -- true
expect_status 2 ./crew-run --mem 128M --name 'bad name' -- true
expect_status 2 ./crew-run --mem 128M --
test ! -e "$RECEIPT"
expect_status 37 ./crew-run --mem 128M --name build -- printf '%s' 'two words'
sed -E '/^--unit=crew-run-build-[0-9]+-[0-9]+$/s/=.*/=generated/; /^--setenv=PATH=/s/=.*/=inherited/' "$RECEIPT" > "$tmp/normalized"
diff -u - "$tmp/normalized" <<'EXPECTED'
--user
--quiet
--collect
--pipe
--wait
--same-dir
--unit=generated
--property=MemoryAccounting=yes
--property=MemoryMax=128M
--property=MemorySwapMax=0
--property=CPUWeight=20
--property=IOWeight=20
--setenv=inherited
--
printf
%s
two words
EXPECTED
expect_status 37 ./crew-run --mem 128M --swap 32M -- true
grep -Fxq -- '--property=MemorySwapMax=32M' "$RECEIPT"
echo 'crew-run CLI tests passed'
