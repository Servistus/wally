#!/bin/bash
# Has Apple check build/Wally.dmg and attaches the approval. Needs a build signed with a Developer ID, and once beforehand:
#   xcrun notarytool store-credentials wally --apple-id YOUR_APPLE_ID --team-id YOUR_TEAM_ID
set -euo pipefail
cd "$(dirname "$0")/.."
xcrun notarytool submit build/Wally.dmg --keychain-profile wally --wait
xcrun stapler staple build/Wally.dmg
spctl --assess --type open --context context:primary-signature --verbose build/Wally.dmg
