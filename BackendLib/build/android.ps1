# Путь к вашему Android NDK
$NDK_PATH = "$env:ANDROID_NDK_HOME/toolchains/llvm/prebuilt/windows-x86_64/bin"

# Архитектуры: arm64 (современные), arm (старые), x86_64 (эмуляторы)
$targets = @(
    "android-arm64:aarch64-linux-android24:arm64-v8a",
    "android-arm:armv7a-linux-androideabi24:armeabi-v7a",
    "android-amd64:x86_64-linux-android24:x86_64"
)

foreach ($target in $targets) {
    $parts = $target -split ":"
    $go_arch = $parts[0]
    $ndk_cc = $parts[1]
    $android_arch = $parts[2]
    
    $env:GOOS = "android"
    $env:GOARCH = $go_arch -replace "android-", ""
    $env:CGO_ENABLED = "1"
    $env:CC = "$NDK_PATH/$ndk_cc-clang"
    
    go build -trimpath -buildvcs=false -buildmode=c-shared -ldflags="-s -w -buildid= -checklinkname=0" -o "../Frontend/bee/android/app/src/main/jniLibs/$android_arch/bithive.so" cmd/nativelib/main.go
}
