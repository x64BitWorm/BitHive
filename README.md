# BitHive
Русская версия: [README_RU.md](Docs/README_RU.md)

Local automatic backups for your devices over Wi-Fi. **Bee** (Android) backs up your files to **Hive**, an app running on your own PC or Linux server. No cloud and no accounts: the data goes directly from the phone to your machine.

Privacy policy: [PRIVACY.md](PRIVACY.md)

[4PDA Topic](https://4pda.to/forum/index.php?showtopic=1131437)

![Preview](./Docs/preview.png)

### Features
- **Scheduled and background sync** - backups run on their own; the phone only needs to reach the Hive.
- **Pairing with verification** - Hive is found in the local network or connected to by address (a VPS works too). Devices are verified with emojis on both screens; traffic is protected with TLS and every device has its own token.
- **Optional end-to-end encryption** - AES-256-GCM, the keys are stored only on the phone and never leave it. Hive only sees ciphertext.
- **Instant share** - share files and photos from any app straight to Hive.
- **Explore files on Hive** - browse folders, see thumbnails, download and open files.
- **Sync Back** - restore the files uploaded after a chosen date to a new phone.
- **Content mirror** - an extra copy of the Hive's content in a backup folder.
- **Device management** - rename devices, grant full access to all content, choose which devices go into the content mirror.
- **Sync reminders** - get notified if a device hasn't been backed up for a while

### How to use
Installation and setup guide [here](./USAGE.md)

### Technical details
In general, the project consists of a Go library and a UI wrapper around it written in Flutter

#### BackendLib
The main library of the service. I used VS Code for development

For debugging - `go run cmd/nativelib/main.go --mode server|client`

To build the Go libraries alone:
* Android `.\BackendLib\build\android.ps1`
* Windows `.\BackendLib\build\windows.ps1`
* Linux `BackendLib/build/linux.sh`

#### Building the release
The scripts in the `Build` folder build everything that is published. Go, Flutter, the Android NDK (`ANDROID_NDK_HOME`), gcc and Visual Studio with the C++ workload are needed, plus `Frontend\bee\android\key.properties` with the signing keys.
* `.\Build\buildAll.ps1` - everything: the Go libraries, hivetool for Linux (through WSL), two Android APKs and the Windows app
* `.\Build\buildUniversalApk.ps1` or `.\Build\buildArm64Apk.ps1` - only the Android APK, for all ABIs or for arm64 only
* `.\Build\buildWin.ps1` - only the Windows app
* `.\Build\buildLinux.ps1` - only hivetool for Linux
* `Build/buildArm64Apk.sh` - the same arm64 APK on Linux (without key.properties it is not signed)

The tool versions for `buildArm64Apk.sh` are in `Build/requirements.toml`: the build is reproducible only with the same ones.

The files go to `BackendLib\build\out`:
* `bithive-android-<version>.apk` - Bee for all ABIs (arm64-v8a, armeabi-v7a, x86_64)
* `bithive-android-<version>-arm64.apk` - Bee for arm64 only: three times smaller, fits most phones
* `bithive-windows-<version>.zip` - Hive for Windows
* `bithive-linux-<version>.zip` - hivetool for Linux, the server without a UI

#### Frontend
The UI part for Windows (hive) and Android (bee). I used Android Studio 2026 for development
