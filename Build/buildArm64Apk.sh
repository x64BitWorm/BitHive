#!/usr/bin/env bash
# Bee release APK for arm64 only
# 1. Go library for Android -> Frontend/bee/android/app/src/main/jniLibs/arm64-v8a/bithive.so
# 2. flutter build apk --release --target-platform android-arm64 --android-project-arg=target-abis=arm64-v8a
# 3. Copy to the output folder as bithive-android-<version>-arm64.apk
#
# Needs yq (Debian/Ubuntu: apt-get install yq; or pipx install yq), Go, Flutter,
# JDK 17 and the Android SDK with an NDK (ANDROID_NDK_HOME)
# (JDK 17 must be installed even with Android Studio)
# The exact tool versions are in requirements.toml
#
# Usage: buildArm64Apk.sh
# --out-dir - Where the APK is written. Default: BackendLib/build/out.
# --flutter - The "flutter" command, or the full path to it when it is not in PATH.
#
# Example: Build/buildArm64Apk.sh --flutter ~/fvm/versions/3.41.5/bin/flutter

set -euo pipefail

out_dir=''
flutter='flutter'

while [ $# -gt 0 ]; do
    case $1 in
        --out-dir | --flutter)
            [ $# -ge 2 ] || { echo "$1 needs a value" >&2; exit 1; }
            case $1 in
                --out-dir) out_dir=$2 ;;
                --flutter) flutter=$2 ;;
            esac
            shift
            ;;
        -h | --help)
            sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
    shift
done

repo_root=$(cd "$(dirname "$0")/.." && pwd)
backend="$repo_root/BackendLib"
bee="$repo_root/Frontend/bee"
so="$bee/android/app/src/main/jniLibs/arm64-v8a/bithive.so"
apk="$bee/build/app/outputs/flutter-apk/app-release.apk"

green='' cyan='' red=''
if [ -t 1 ]; then
    green=$'\033[32m'
    cyan=$'\033[36m'
    red=$'\033[31m'
fi

color() {
    if [ -n "$1" ]; then
        printf '%s%s\033[0m\n' "$1" "$2"
    else
        echo "$2"
    fi
}

step() {
    echo
    color "$cyan" "==> $1"
}

fail() {
    echo
    color "$red" "BUILD FAILED: $1"
    exit 1
}

requirements="$repo_root/Build/requirements.toml"
command -v yq tomlq > /dev/null || fail 'yq is not found in PATH. Install it (apt-get install yq or https://github.com/kislyuk/yq).'
go_ver=$(tomlq -r '.versions.GOVERSION' "$requirements")
ndk_ver=$(tomlq -r '.versions.NDKVER' "$requirements")
flutter_ver=$(tomlq -r '.versions.FLUTTER' "$requirements")
version=$(yq -r '.version // ""' "$bee/pubspec.yaml")
version=${version%%+*}
[ -n "$version" ] || fail 'Cannot read the version from Frontend/bee/pubspec.yaml.'
[ -n "$out_dir" ] || out_dir="$backend/build/out"
out_dir=$(realpath -m "$out_dir")

color "$green" "BitHive $version (arm64 APK)"
echo "Output folder: $out_dir"

step 'Go library: Android (arm64-v8a)'
command -v go > /dev/null || fail "Go $go_ver is not found in PATH. Install it from https://go.dev/dl/"

export GOTOOLCHAIN="go$go_ver"

sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}
ndk=${ANDROID_NDK_HOME:-$sdk/ndk/$ndk_ver}
ndk_found=$(sed -nE 's/^Pkg\.Revision[[:space:]]*=[[:space:]]*([0-9.]+).*/\1/p' "$ndk/source.properties" 2> /dev/null || true)
cc="$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang"
[ "$ndk_found" = "$ndk_ver" ] && [ -x "$cc" ] ||
    fail "Android NDK $ndk_ver is not found. Install it in Android Studio (or run sdkmanager \"ndk;$ndk_ver\")"

# The Go module is in BackendLib.
(
    cd "$backend"
    GOOS=android GOARCH=arm64 CGO_ENABLED=1 CC="$cc" \
        go build -trimpath -buildvcs=false -buildmode=c-shared -ldflags='-s -w -buildid= -checklinkname=0' -o "$so" cmd/nativelib/main.go
) || fail "go build failed with exit code $?"

step 'Bee: release APK (arm64-v8a only)'
if ! command -v "$flutter" > /dev/null && [ ! -x "$flutter" ]; then
    fail "Flutter is not found ('$flutter'). Add it to PATH (or pass --flutter <path to flutter>)"
fi
# On the first run a fresh Flutter clone downloads its SDK and prints a progress bar before
# version. That output cannot be parsed, so the first run is only a warm-up.
"$flutter" --version --machine > /dev/null 2>&1 || true
# Only the JSON object is parsed, in case something else gets into output.
flutter_found=$("$flutter" --version --machine 2> /dev/null | sed -n '/^{/,/^}/p' | yq -r '.frameworkVersion // ""') || flutter_found=''
[ "$flutter_found" = "$flutter_ver" ] || fail "Flutter $flutter_ver is needed, found ${flutter_found:-nothing}"
suffix='-arm64'
if [ ! -f "$bee/android/key.properties" ]; then
    echo 'Frontend/bee/android/key.properties is missing: the APK will not be signed'
    suffix='-arm64-unsigned'
fi

# removing stale output
rm -f "$apk"

args=(build apk --release --target-platform android-arm64 --android-project-arg=target-abis=arm64-v8a)
echo "flutter ${args[*]}"
(
    cd "$bee"
    "$flutter" "${args[@]}"
) || fail "flutter failed with exit code $?"
[ -f "$apk" ] || fail "The APK was not created: $apk"

step 'Copy'
mkdir -p "$out_dir"
file="$out_dir/bithive-android-$version$suffix.apk"
cp "$apk" "$file"

echo
color "$green" 'Done. Release files:'
size=$(stat -c %s "$file")
printf '  %-40s %8.1f MB  sha256 %s\n' "$(basename "$file")" "$(awk -v b="$size" 'BEGIN { printf "%.1f", b / 1048576 }')" "$(sha256sum "$file" | cut -d ' ' -f 1)"
