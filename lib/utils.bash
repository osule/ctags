#!/usr/bin/env bash

# Shared helpers for the asdf-ctags plugin.

set -euo pipefail

GH_REPO="https://github.com/universal-ctags/ctags"
TOOL_NAME="ctags"
TOOL_TEST="ctags --version"

fail() {
	echo -e "asdf-$TOOL_NAME: $*"
	exit 1
}

# curl with optional GitHub token to avoid rate limiting.
curl_opts=(-fsSL)
if [ -n "${GITHUB_API_TOKEN:-}" ]; then
	curl_opts=("${curl_opts[@]}" -H "Authorization: token $GITHUB_API_TOKEN")
fi

sort_versions() {
	sed 'h; s/[+-]/./g; s/.p\([[:digit:]]\)/.z\1/; s/$/.z/; G; s/\n/ /' |
		LC_ALL=C sort -t. -k 1,1 -k 2,2n -k 3,3n -k 4,4n -k 5,5n | awk '{print $2}'
}

# Map an asdf version string back to the upstream git tag.
#   6.2.1            -> v6.2.1   (stable release)
#   p6.2.20260531.0  -> p6.2...  (weekly snapshot, kept verbatim)
version_to_tag() {
	local version="$1"
	case "$version" in
	p*) echo "$version" ;;
	*) echo "v$version" ;;
	esac
}

list_github_tags() {
	git ls-remote --tags --refs "$GH_REPO" |
		grep -o 'refs/tags/.*' | cut -d/ -f3-
}

list_all_versions() {
	# Stable releases are exposed without the leading "v"; weekly "p" snapshots
	# are kept verbatim so they remain distinguishable from releases.
	list_github_tags |
		grep -E '^[vp][0-9]' |
		sed 's/^v//' |
		grep -E '^(p?[0-9]+\.)' |
		sort_versions
}

download_release() {
	local version="$1"
	local filename="$2"
	local tag
	tag="$(version_to_tag "$version")"
	local url="$GH_REPO/archive/refs/tags/${tag}.tar.gz"

	echo "* Downloading $TOOL_NAME release $version from $url ..."
	curl "${curl_opts[@]}" -o "$filename" -C - "$url" || fail "Could not download $url"
}
