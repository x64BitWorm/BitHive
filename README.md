# BitHive
Local auto-backups via WiFi for your devices

![Preview](./Docs/preview.png)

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
