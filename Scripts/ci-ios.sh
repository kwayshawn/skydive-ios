#!/usr/bin/env bash
# Run on a fresh macOS CI worker. Signing is deliberately separate.
set -euo pipefail
cd "$(dirname "$0")/.."

version=$(xcodebuild -version)
echo "$version"
if ! grep -E '^Xcode 27(\.|$)' <<<"$version" >/dev/null; then
  echo "This checkout requires Xcode 27. Select a 27.x image." >&2
  exit 1
fi
xcrun --sdk iphoneos --show-sdk-version
export PATH="$HOME/.cargo/bin:$PATH"
export HOMEBREW_NO_AUTO_UPDATE=1
command -v xcodegen >/dev/null || brew install xcodegen
command -v rg >/dev/null || brew install ripgrep
if ! command -v rustup >/dev/null || ! command -v cargo >/dev/null; then
  # Homebrew rustup is keg-only. The project installs its pinned toolchain.
  brew install rustup
  export PATH="$(brew --prefix rustup)/bin:$PATH"
fi

ipa=.build/cell-use-demo-unsigned.ipa
rm -f "$ipa"
bash Scripts/build-macos.sh
python3 - "$ipa" <<'PY'
import sys
from zipfile import ZipFile

with ZipFile(sys.argv[1]) as archive:
    corrupt = archive.testzip()
    if corrupt is not None:
        raise SystemExit(f"Corrupt IPA member: {corrupt}")
    root = "Payload/CellUseDemo.app/"
    if any("GlideTunnel.appex" in name for name in archive.namelist()):
        raise SystemExit("Unexpected embedded tunnel in the external WireGuard build")
    for entry in (
        "Info.plist", "CellUseDemo",
        "PlugIns/SkydiveActivity.appex/SkydiveActivity",
    ):
        if archive.getinfo(root + entry).file_size == 0:
            raise SystemExit(f"Empty IPA member: {entry}")
print("Verified unsigned Skydive WireGuard IPA without the embedded tunnel. Signing is still required.")
PY
mv "$ipa" .build/skydive-wireguard-unsigned.ipa
