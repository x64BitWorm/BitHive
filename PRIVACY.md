# BitHive Privacy Policy

Русская версия: [Политика конфиденциальности](Docs/PRIVACY_RU.md)

Revision date: December 19, 2026.

## 1. General provisions

This Policy explains what data the BitHive app for Android (package name `com.bitworm64.bithive`, the "App") processes, for what purposes, where and for how long it is stored, to whom it is transferred and how to delete it.

The person responsible for the processing of personal data is the developer of the BitHive app (the "Developer"). Contact for questions: ilep42@yandex.ru.

## 2. How BitHive works

BitHive backs up files from a phone to a computer or server owned by the user.

- The App is installed on an Android phone.
- The Hive program is installed on a computer or server owned by the user. The user enters the Hive address in the App.
- Backups are transferred from the phone directly to Hive over the local network or the Internet. There are no accounts and no registration.
- The Developer has no servers. The Developer gets no access to the backups and cannot read them.

To find Hive in the local network, the App sends service network packets. They contain only a service name and no information about the user or their files.

## 3. Data collected by the Developer

The Developer does not collect personal data of users.

- The App contains no advertising, no analytics and no automatic error reports.
- The App does not request access to contacts, SMS, call logs, location, camera, microphone or the list of installed apps, and does not use device identifiers (IMEI, advertising ID, Android ID).
- User data is not sold and is not transferred to third parties.
- When a user contacts the Developer by e-mail, the sender address and the message are used only to reply and are kept until the request is resolved.

## 4. Data processed on the user's devices

This data is not transferred to the Developer. It is stored on the phone and on the user's Hive.

| Category | Content | Purpose | Where it is stored | Retention period |
| --- | --- | --- | --- | --- |
| Device details | Device name (Hive assigns a random number at connection, it can be changed in Hive) and an individual access token | Connecting the phone to Hive, the device list in Hive, access management | Phone and Hive | On the phone — until disconnecting from Hive or clearing the App data; on Hive — until the device is disconnected in Hive |
| Backup settings | The list of phone folders selected for backup and synchronization parameters | Scheduled backups | Phone and Hive | Until changed or deleted by the user |
| User files | Content of files from the selected folders and of files shared to the App, and their details: names, location and size | Creating backups, browsing and restoring files | Hive; downloaded files — in the Downloads folder of the phone | Until deleted by the user |
| Image thumbnails | Reduced copies of images from the backups | Browsing Hive files in the App | Hive; not saved on the phone | Until Hive is reset |
| Synchronization history | Date of the last synchronization, number and total size of copied files | Showing the backup status, synchronization reminders | Phone | Until disconnecting from Hive or clearing the App data |
| End-to-end encryption keys | Encryption keys created in the App | Encrypting files on the phone before transferring them to Hive | Phone only | Until deleted by the user, disconnecting from Hive or clearing the App data |
| Connection details | Hive address (IP address or host name and port) entered by the user | Connecting to Hive | Phone | Until disconnecting from Hive or clearing the App data |
| Log | Latest records about the App operation (no more than 300); may contain file names and network addresses | Finding the causes of failures | Phone only | Until disconnecting from Hive or clearing the App data; old records are deleted automatically |

User files may contain personal data. Which folders to back up and whether to use end-to-end encryption is decided by the user.

## 5. Android permissions

| Permission | Purpose |
| --- | --- |
| INTERNET | Transferring files and service data to Hive |
| ACCESS_NETWORK_STATE | Checking the network availability for background synchronization |
| ACCESS_WIFI_STATE, CHANGE_WIFI_MULTICAST_STATE | Finding Hive in the local Wi-Fi network |
| MANAGE_EXTERNAL_STORAGE ("All files access") | Reading files in the folders selected by the user and writing files downloaded from Hive |
| READ_EXTERNAL_STORAGE, WRITE_EXTERNAL_STORAGE, READ_MEDIA_IMAGES, READ_MEDIA_VIDEO, READ_MEDIA_AUDIO | Access to files on different Android versions; the deprecated permissions are only effective on older system versions |
| POST_NOTIFICATIONS, VIBRATE | Reminders to synchronize |
| WAKE_LOCK, RECEIVE_BOOT_COMPLETED, FOREGROUND_SERVICE | Scheduled background synchronization: the phone does not sleep during a transfer, the schedule is restored after a reboot |
| DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION | A service permission of the Android platform, does not affect user data |

The notification permissions are optional: backups work without them, reminders are not shown.

## 6. Transfer of data to third parties

The Developer does not transfer user data to third parties. Data goes only to the Hive chosen by the user.

- If Hive runs on a hosting provider's server, the backups are stored on that server. Their processing is governed by the agreement between the user and the provider.
- When connecting over the Internet, the IP address of the phone is visible to Hive and to the carrier.
- The App contains links to the documentation and to this Policy on GitHub. The rules of GitHub apply when following them.
- The app store through which the App is installed and the operating system of the device process data according to their own rules.

## 7. How data is protected

- The connection to Hive is protected with TLS. When connecting, the authenticity of Hive is verified: the same set of emojis is shown on the screens of the phone and Hive, and the user confirms the match.
- Each device gets a separate access token. The access of a device can be revoked in Hive at any moment.
- When end-to-end encryption is enabled, files are encrypted on the phone with AES-256-GCM before they are transferred to Hive. The keys never leave the phone, Hive stores only encrypted data. A lost key cannot be recovered.
- App data is stored in the private storage of the phone, inaccessible to other apps. Android cloud backups do not include it.
- The Developer keeps no copies of user data and keys and cannot restore them.

## 8. Data retention and deletion

**On the phone.** "Settings" → "Leave Hive" deletes all App data on the phone: connection details, the token, settings, synchronization history, encryption keys and the log. The data on Hive is not deleted. Clearing the App data or uninstalling the App with Android tools has the same result. Files downloaded from Hive remain in the Downloads folder of the phone, the user deletes them.

**On Hive.** "Kick Device" in the device list of Hive revokes the access of the phone and deletes its details; the backup files remain in the storage folder. "Reset Hive" deletes all devices, their settings and thumbnails. Backup files are deleted from the storage folder with the operating system tools, files of unfinished transfers — with the Hive cleanup command.

Copies of data that the user downloaded from Hive or moved to other media are deleted by the user.

## 9. User requests

The user manages their data independently using the methods described in section 8. Send questions about this Policy and requests to ilep42@yandex.ru. The Developer replies within 30 days.

## 10. Changes to the Policy

The current revision is published at https://x64bitworm.github.io/BitHive/PRIVACY.html. The revision date is given at the beginning of the document.

## 11. Contacts

Developer of the BitHive app.

- E-mail: ilep42@yandex.ru
- Source code and documentation: https://github.com/x64BitWorm/BitHive
