#!/usr/bin/env sh
# Installer for the newest mobilerun-ios prerelease (rc builds).
#
# One-liner:
#   curl -fsSL https://raw.githubusercontent.com/droidrun/mobilerun-ios-releases/main/install-preview.sh | sh
#
# Overrides (set before `sh`):
#   BINDIR=$HOME/.local/bin   install to a user-writable dir (no sudo)
#
# Resolves the newest prerelease (semver tags with a prerelease part, e.g.
# v0.3.1-rc.0) from the GitHub API — falling back to the ungh.cc mirror when
# the anonymous rate limit bites — then delegates to the regular install.sh
# with VERSION pinned to that tag. For a specific version use install.sh
# directly:
#   curl -fsSL https://github.com/droidrun/mobilerun-ios-releases/releases/latest/download/install.sh \
#     | VERSION=v0.3.1-rc.0 sh

set -eu

REPO="droidrun/mobilerun-ios-releases"
API_URL="https://api.github.com/repos/${REPO}/releases?per_page=30"
# Public GitHub API cache (ungh.cc, unjs) — not rate-limited per client IP.
FALLBACK_API_URL="https://ungh.cc/repos/${REPO}/releases"
INSTALL_SH_URL="https://github.com/${REPO}/releases/latest/download/install.sh"

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    echo "error: need curl or wget" >&2
    exit 1
fi

fetch() {
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$1"
    else
        wget -qO- "$1"
    fi
}

# Releases come back newest-first from both sources. Prerelease tags are the
# ones with a `-` after the version core (v0.3.1-rc.0); stable tags (v0.3.1)
# have none. GitHub names the field `tag_name`, ungh names it `tag`; parsed
# with grep/sed to avoid a jq dependency.
extract_newest_prerelease_tag() {
    grep -Eo '"tag(_name)?": *"v[0-9][^"]*-[^"]*"' \
        | head -n 1 \
        | sed 's/.*"\(v[^"]*\)".*/\1/'
}

if json="$(fetch "$API_URL")"; then
    :
elif json="$(fetch "$FALLBACK_API_URL")"; then
    echo "note: api.github.com unreachable (rate limit?); using ungh.cc mirror" >&2
else
    echo "error: could not query the GitHub API for ${REPO} (rate-limited or offline?)" >&2
    echo "hint: retry later, or install a specific version directly:" >&2
    echo "  curl -fsSL ${INSTALL_SH_URL} | VERSION=<tag> sh" >&2
    exit 1
fi

tag="$(printf '%s' "$json" | extract_newest_prerelease_tag)"

if [ -z "$tag" ]; then
    echo "error: no prerelease found in ${REPO}" >&2
    exit 1
fi
echo "resolved newest prerelease: ${tag}"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
fetch "$INSTALL_SH_URL" > "$tmp"

VERSION="$tag" BINDIR="${BINDIR:-/usr/local/bin}" sh "$tmp"
