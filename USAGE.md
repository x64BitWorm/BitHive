# The problem
Local backups from Android devices to a home Windows computer or an Ubuntu Server, with the ability to pull the data back

# Key features
- Support for multiple devices
- Automatic (scheduled) / manual backups (with optional reminders)
- Optional duplication of data onto a second drive
- Browsing uploaded files from Android (when connected to the local server), downloading them back, photo thumbnails (and with the corresponding permission configured, you can also browse the files of other devices added to the Hive)
- Downloading all files newer than a certain date from an old phone to a new one (provided the tool was already used for backups)
- Transport-layer encryption, as well as an optional E2E encryption of your data

# BitHive use cases
Here and below we use the following terms: **Hive** is the server (local or on a VPS) that stores your backups; **Bee** (the client, currently Android only) is the device that the backups are made from. There are a few main practical ways to use this tool:

### Server on a home computer + automatic backup
1) Install Hive on your Windows computer
2) Install Bee on your Android phone
3) Connect Hive and Bee
4) On the Hive, configure the folders to back up and the automatic backup interval (the "Backup period" setting)
5) In the Bee settings, enable "Background sync"

### Server on a home computer + manual backup + reminders
1) Install Hive on your Windows computer
2) Install Bee on your Android phone
3) Connect Hive and Bee
4) On the Hive, configure the folders to back up
5) In the Bee settings, enable "Reminder notifications"

You can start a manual backup from the app's main screen by tapping "Sync now"

### Untrusted VPS with Ubuntu Server + automatic backup + E2E encryption
1) Install Hive on the Ubuntu Server
2) Install Bee on your Android phone
3) Connect Hive and Bee
4) On the Hive, configure the folders to back up and the automatic backup interval (the "BackupPeriod" parameter, specified in nanoseconds)
5) In the Bee settings, enable "Background sync"
6) In the Bee settings, enable E2E encryption: Settings -> Encryption -> Add -> Activate

### What else can you do?
There are a few more features that you may find useful:

#### Transferring data from Hive to Bee
This can come in handy when switching phones (or if you simply want to restore backed-up files after deleting them). In that case, connect the new phone to the Hive, set up the same backup paths for it, as well as the backup root folder (the "Change Backup Folder" button in the device settings on the Hive). Then on the Bee, tap the three dots in the top right corner, "Sync Back", select the date after which all backed-up files should be downloaded, "Run Sync"

#### Browsing backed-up files on Bee
On the Bee's main screen, tap the compass button in the bottom right corner, and you will be able to see (and download) the files that are currently stored on the Hive. If you grant the device full access in its settings (the "Full content access" setting), you will also be able to browse the files of other Bees added to this Hive. Thumbnails are available for images.

#### Quickly sending a file from Bee to Hive
In any file manager (or gallery) on the Bee, you can select the files you need, tap "Share" and choose BitHive. The files will be saved to the Hive's downloads

#### A second copy of the backups
If you want your backups to be automatically copied to an additional drive, set such a backup storage location in the Hive settings (the "Backup content path" setting), and also enable this option in the settings of the specific device (gear icon -> the "Backup content" checkbox)

#### Maximum storage size
You can set it in the Hive settings (the "Max Content Size" setting). Once the limit is reached, no new files will be downloaded

# Installation
Currently Windows/Ubuntu Server is supported as the server, and Android as the client. Below is how to download the service for the first time. To update, it is enough to replace the binary files (on Windows/Ubuntu Server), and on Android install the update on top of the current version

For the system to work:
1) First install Hive
2) Then install Bee
3) Connect Hive and Bee
4) Configure the backup profile

### Installing Hive (Server)

#### Windows
1) Download the latest release from the GitHub main page. Extract the archive to a convenient location (for example, C:\Program Files\BitHive)
2) Run bithive.exe
3) Select the path where the server will store the files from your Android device. Keep in mind that this path must have enough free space for backups
4) If the Windows firewall shows a prompt - allow network access (so that Hive can later be found by Bee)

**Important!** Hive and Bee must be on the same WiFi network

#### Ubuntu Server
1) Download the latest release from the GitHub main page. Place the binary in `/usr/local/bin/hivetool-amd64`
2) Create a separate bithive user `adduser bithive`
3) Place the daemon config `hivetool.service` (file in BackendLib/cmd/daemontool/hivetool.service) in `/etc/systemd/system/hivetool.service`
4) Place the config of the service itself `hivetool.yaml` (sample config in BackendLib/cmd/daemontool/hivetool.yaml) in `/etc/hivetool/config.yaml`. If you want to change the content write path or other parameters - the changes should be made in this file
5) Make sure that the folders specified in the config (the working_path/content_path/instant_path parameters) exist. The service starts on port 13817, make sure it is not blocked by the firewall
6) Start the service `systemctl enable --now hivetool`. The daemon is managed via the CLI (to see the list of commands, after starting the daemon run hivetool-amd64)

### Installing Bee (Client)

#### Android
1) Download the app (variants) -
    - from the GitHub releases page. There are two APKs: `bithive-android-<version>.apk` works on all supported devices, `bithive-android-<version>-arm64.apk` is three times smaller and is enough for any 64-bit ARM phone (practically all phones of recent years)
    - [Obtainium](https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/https://github.com/x64BitWorm/BitHive)
2) Install the app. It is the same app in both APKs: an update installs on top of either one

### Connecting Hive and Bee
1) Prepare Hive for adding a device. **If Hive is on Windows** - run the app and click "Add Device". **If Hive is on Ubuntu Server** - run the command `hivetool-amd64 signup`
2) On the Bee (Android), after launching the app, tap "Connect to Hive" (in the case of Linux, after the first attempt you will need to enter the IP address of the VPS)
3) Make sure that Hive/Bee show the same emojis and press "Connect" (first on Hive, then on Bee) (on Linux these are the commands `hivetool-amd64 signup list` to see the emojis and `hivetool-amd64 signup approve` to approve the device)
4) Within up to 10 seconds the devices will be connected (Bee will appear on Windows in the device list, and on Linux in `hivetool-amd64 devices`)

### Configuring the backup profile
The backup profile (which folders to back up) is configured on the Hive side, and Bee automatically receives this configuration

#### On Windows
1) Click the gear icon next to the desired device
2) In the "Locations" section, check the boxes next to the folders you need - the most common ones are listed there (photos, downloads, etc.). If you need to add a custom path, you can do this by clicking "Add custom path" (in that case, enter the folder name on the Hive at the top, and the path to the desired folder on the Bee at the bottom)
3) Click the check mark to save

#### On Linux
1) Find out the ID of the added device `hivetool-amd64 devices`
2) Check the current configuration of the device `hivetool-amd64 device <DEVICE_ID>`
3) Add the required paths. The configuration is stored in JSON. If you need to add a folder with photos, the command will look like this `hivetool-amd64 update <DEVICE_ID> <DEVICE_NAME> 0 '{"RootFolder":"DeviceName","BackupPeriod":604800000000000,"BackupPaths":[{"Dir":"Photos","Type":"path","Value":"/storage/emulated/0/DCIM"}]}'`
