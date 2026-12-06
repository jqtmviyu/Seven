#!/bin/zsh
set -euo pipefail

project_dir="${0:A:h:h}"
source "$project_dir/Tools/signing.sh"

fail() {
  print -u2 -- "$1"
  exit 1
}

make_dmg=false
case "${1:-}" in
  '')
    (( $# == 0 )) || fail "用法：./Tools/release.sh [--dmg]"
    ;;
  --dmg)
    (( $# == 1 )) || fail "用法：./Tools/release.sh [--dmg]"
    make_dmg=true
    ;;
  -h|--help)
    print "用法：./Tools/release.sh [--dmg]"
    print "需要可用的 Developer ID Application 证书和 SEVEN_NOTARY_PROFILE。"
    exit 0
    ;;
  *) fail "用法：./Tools/release.sh [--dmg]" ;;
esac

cd "$project_dir"
mkdir -p "$project_dir/.build"
zmodload zsh/system
release_lock="$project_dir/.build/seven-release.lock"
: >> "$release_lock"
zsystem flock -t 0 "$release_lock" || fail "已有发布任务在此 worktree 运行。"

identity_record="$(find_signing_identity "${SEVEN_SIGN_IDENTITY:-}" true)"
[[ -n "$identity_record" ]] || fail "缺少可用的 Developer ID Application 签名身份。请安装证书与私钥，或检查 SEVEN_SIGN_IDENTITY。"
IFS=$'\t' read -r signing_identity _ <<< "$identity_record"
[[ -n "${SEVEN_NOTARY_PROFILE:-}" ]] || fail "缺少 SEVEN_NOTARY_PROFILE。请先运行 xcrun notarytool store-credentials 并设置钥匙串配置名。"

version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Info.plist)"
build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' Info.plist)"
[[ "$version" =~ '^[0-9]+(\.[0-9]+){1,2}$' && "$build" =~ '^[0-9]+$' ]] ||
  fail "请在 Info.plist 中设置数字版本号及递增的整数构建号。"
destination="$project_dir/dist/v$version"
[[ ! -e "$destination" ]] || fail "dist/v$version 已存在。请先移出已有产物，再重试发布。"

swift package resolve

stage_dir="$(mktemp -d "$project_dir/.build/seven-release.XXXXXX")"
trap 'rm -rf "$stage_dir"' EXIT
mkdir -p "$stage_dir/output"
app="$stage_dir/Seven.app"
zip="$stage_dir/output/Seven-$version.zip"

notarize() {
  local archive="$1"
  local result="$stage_dir/notary.plist"
  local submission_status submission_id
  if ! xcrun notarytool submit "$archive" --wait --keychain-profile "$SEVEN_NOTARY_PROFILE" \
       --output-format plist > "$result"; then
    fail "公证提交失败。请检查 SEVEN_NOTARY_PROFILE、Apple 返回的错误及网络连接。"
  fi
  submission_status="$(plutil -extract status raw -o - "$result")"
  submission_id="$(plutil -extract id raw -o - "$result")"
  [[ "$submission_status" == Accepted ]] ||
    fail "Apple 公证状态为 $submission_status。请使用 xcrun notarytool log $submission_id 查看详情。"
}

SEVEN_BUILD_OUTPUT_DIR="$stage_dir" SEVEN_SIGN_IDENTITY="$signing_identity" ./build-app.sh release --universal
# Apple accepts ZIPs for notarization, but the ticket is stapled to the app bundle; repackage the final ZIP from the stapled app.
ditto -c -k --keepParent "$app" "$stage_dir/notarization.zip"
notarize "$stage_dir/notarization.zip"
xcrun stapler staple "$app"
xcrun stapler validate "$app"
ditto -c -k --keepParent "$app" "$zip"

if [[ "$make_dmg" == true ]]; then
  dmg="$stage_dir/output/Seven-$version.dmg"
  ./Tools/build-dmg.sh "$app" "$dmg"
  codesign --sign "$signing_identity" --timestamp "$dmg"
  notarize "$dmg"
  xcrun stapler staple "$dmg"
  xcrun stapler validate "$dmg"
fi

mkdir -p "$project_dir/dist"
mv "$stage_dir/output" "$destination"
print "发布产物位于 dist/v$version。请将产物上传到 GitHub Release v$version。"
