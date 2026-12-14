#!/bin/bash
# Run locally once on a Mac, after authenticating gh. Never paste a private key in chat or commit it.
set +x
set -euo pipefail
cd "$(dirname "$0")/.."
repo="Gabriel2069/Orbit-Sleek"
gh auth status
# Fail closed if a key already exists; never rotate silently.
if gh variable list --repo "$repo" | grep -q '^SPARKLE_PUBLIC_ED_KEY[[:space:]]'; then
    echo "Public key already configured. Do not rotate it automatically." >&2
    exit 1
fi
if gh secret list --repo "$repo" | grep -q '^SPARKLE_PRIVATE_KEY[[:space:]]'; then
    echo "Private key already configured. Recover its matching public key instead." >&2
    exit 1
fi
swift package resolve
tool=".build/artifacts/sparkle/Sparkle/bin/generate_keys"
test -x "$tool"
# Sparkle keeps this account in the local login Keychain. Retain it for recovery.
"$tool" --account orbit-sleek
public=$("$tool" --account orbit-sleek -p)
[[ "$public" =~ ^[A-Za-z0-9+/]{43}=$ ]]
umask 077
tmp=$(mktemp -d)
trap 'rm -f "$tmp/key"; rmdir "$tmp"' EXIT
"$tool" --account orbit-sleek -x "$tmp/key"
test -s "$tmp/key"
gh secret set SPARKLE_PRIVATE_KEY --repo "$repo" < "$tmp/key"
gh variable set SPARKLE_PUBLIC_ED_KEY --repo "$repo" --body "$public"
echo "Sleek key configured. Keep the Keychain entry backed up. No private key was printed."
