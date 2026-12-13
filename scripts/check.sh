#!/bin/sh

set -u

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT_DIR" || exit 1

PASSED=0
FAILED=0

pass() {
    echo "[PASS] $1"
    PASSED=$((PASSED + 1))
}

fail() {
    echo "[FAIL] $1"
    FAILED=$((FAILED + 1))
}

check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        pass "Dependency: $1"
    else
        fail "Dependency ontbreekt: $1"
    fi
}

echo "======================================"
echo " GuppyScreen K1C-2025 local checks"
echo "======================================"
echo

echo "[1/6] Dependencies"

for cmd in shellcheck yamllint check-jsonschema python3 sh bash find; do
    check_command "$cmd"
done

echo
echo "[2/6] Shell syntax"

for file in \
    install.sh \
    uninstall.sh \
    installer/install.sh \
    show_guppyscreen_update_status.sh \
    request_guppyscreen_update.sh
do
    if sh -n "$file"; then
        pass "POSIX syntax: $file"
    else
        fail "POSIX syntax: $file"
    fi
done

if bash -n assets/svg-convert.sh; then
    pass "Bash syntax: assets/svg-convert.sh"
else
    fail "Bash syntax: assets/svg-convert.sh"
fi

echo
echo "[3/6] ShellCheck"

if shellcheck \
    -e SC1007,SC2034,SC2181,SC2329 \
    install.sh \
    uninstall.sh \
    installer/install.sh \
    assets/svg-convert.sh \
    show_guppyscreen_update_status.sh \
    request_guppyscreen_update.sh
then
    pass "ShellCheck"
else
    fail "ShellCheck"
fi

echo
echo "[4/6] YAML lint"

if yamllint .github/dependabot.yml .github/workflows/shellcheck.yml; then
    pass "YAML lint"
else
    fail "YAML lint"
fi

echo
echo "[5/6] Dependabot schema"

if check-jsonschema \
    --schemafile https://json.schemastore.org/dependabot-2.0.json \
    .github/dependabot.yml
then
    pass "Dependabot schema"
else
    fail "Dependabot schema"
fi

echo
echo "[6/6] Theme JSON"

for file in themes/*.json; do
    if [ ! -f "$file" ]; then
        fail "Geen thema-JSON gevonden"
        break
    fi

    if python3 -m json.tool "$file" >/dev/null; then
        pass "JSON: $file"
    else
        fail "JSON: $file"
    fi
done

echo
echo "======================================"
echo " Resultaat: $PASSED passed, $FAILED failed"
echo "======================================"

if [ "$FAILED" -gt 0 ]; then
    exit 1
fi

echo "All local checks passed."
exit 0
