# BitHive
Русская версия: [README_RU.md](Docs/README_RU.md)

Local automatic backups for your devices over Wi-Fi. **Bee** (Android) backs up your files to **Hive**, an app running on your own PC or Linux server. No cloud and no accounts: the data goes directly from the phone to your machine.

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

To build -
* Android `.\build\android.ps1`
* Windows `.\build\windows.ps1`
* Linux `.\build\linux.sh`

#### Frontend
The UI part for Windows (hive) and Android (bee). I used Android Studio 2026 for development
