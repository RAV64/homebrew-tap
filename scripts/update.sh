#!/bin/bash
# Update the Flectar Mail cask to the latest release.
# Stop if a checksum, the Apple notarization or the developer team is wrong.
set -euo pipefail

cd "$(dirname "$0")/.."
cask=Casks/flectar-mail.rb
team=WT9TRY7PP7

current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "${cask}")
latest=$(gh api repos/flectar/mail/releases/latest --jq .tag_name)
latest=${latest#v}

if [[ ! ${latest} =~ ^[0-9]+(\.[0-9]+)+(-(alpha|beta|rc)\.[0-9]+)?$ ]]
then
  echo "Unexpected version: ${latest}" >&2
  exit 1
fi
if [[ ${latest} == "${current}" && ${1:-} != --force ]]
then
  echo "Already at ${current}"
  exit 0
fi

work=$(mktemp -d)
mounted=
cleanup()
{
  [[ -z ${mounted} ]] || hdiutil detach "${work}/mnt" -quiet || true
  rm -rf "${work}"
}
trap cleanup EXIT

base="https://github.com/flectar/mail/releases/download/v${latest}"
curl -fsSL -o "${work}/SHA256SUMS" "${base}/SHA256SUMS"

checksum()
{
  awk -v f="flectar-mail-${latest}-macos-$1.dmg" '$2 == f || $2 == "*" f { print $1 }' "${work}/SHA256SUMS"
}

for arch in arm64 x64
do
  sum=$(checksum "${arch}")
  [[ ${sum} =~ ^[0-9a-f]{64}$ ]] || {
    echo "No checksum for ${arch}" >&2; exit 1
  }
  curl -fsSL -o "${work}/${arch}.dmg" "${base}/flectar-mail-${latest}-macos-${arch}.dmg"
  echo "${sum}  ${work}/${arch}.dmg" | shasum -a 256 -c - >/dev/null

  mkdir -p "${work}/mnt"
  hdiutil attach -nobrowse -readonly -mountpoint "${work}/mnt" "${work}/${arch}.dmg" >/dev/null 2>&1
  mounted=1
  app="${work}/mnt/Flectar Mail.app"
  codesign --verify --deep --strict -R="anchor apple generic and certificate leaf[subject.OU] = \"${team}\"" "${app}"
  spctl -a -t exec "${app}"
  hdiutil detach "${work}/mnt" -quiet
  mounted=
  echo "${arch}: checksum, developer and notarization are correct"
done

arm=$(checksum arm64)
intel=$(checksum x64)
sed -i '' \
  -e "s/^  version \".*\"/  version \"${latest}\"/" \
  -e "s/^  sha256 arm:   \".*\"/  sha256 arm:   \"${arm}\"/" \
  -e "s/^         intel: \".*\"/         intel: \"${intel}\"/" \
  "${cask}"
echo "Cask is at ${latest}"
