#!/usr/bin/env bash
# Exercise Git and the shipped launchers offline. Compose has its own live CI job.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
bundle=${1:-build/release}
commit=$(cat "$bundle/SOURCE_COMMIT.txt")
[[ "$commit" == "$(git rev-parse HEAD)" ]]
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

# Make main advance after packaging. A launcher that follows main will fail.
git clone --bare --quiet --no-tags . "$work/mirror"
next=$(git -C "$work/mirror" -c user.name=Test -c user.email=test@example.org \
  commit-tree "$commit^{tree}" -p "$commit" -m 'Newer development revision')
git -C "$work/mirror" update-ref refs/heads/main "$next"
export GIT_ALLOW_PROTOCOL=file GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0="url.file://$work/mirror.insteadOf"
export GIT_CONFIG_VALUE_0=https://github.com/Aventador-LP700/ThreatHuntX.git

# Stub only Docker, including a running web service to avoid probing a host port.
docker() {
  case "$*" in
    'compose version'|'info'|'compose config --quiet') ;;
    'compose config') echo 'published: "8080"' ;;
    'compose ps --status running -q web') echo web ;;
    'info --format '*) echo 1073741824 ;;
    'compose up '*) touch .compose-requested ;;
    *) return 1 ;;
  esac
}
export -f docker
for mode in release development; do
  script="$bundle/setup.sh"
  expected=$commit
  if [[ $mode == development ]]; then
    script=scripts/setup.sh
    expected=$next
  fi
  checkout="$work/$mode lab"
  bash "$script" install "$checkout"
  [[ "$(git -C "$checkout" rev-parse HEAD)" == "$expected" ]]
  [[ -f "$checkout/.compose-requested" ]]
  if bash "$script" install "$checkout" 2>"$work/error"; then
    echo "Refusing to overwrite existing directories is required." >&2
    exit 1
  fi
  grep -q 'absent install directory' "$work/error"
done
echo "Verified release and development installers against a local Git mirror."
