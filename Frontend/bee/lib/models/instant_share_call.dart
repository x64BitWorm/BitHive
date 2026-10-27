enum InstantShareCallMode {
  upload,
  download,
}

class InstantShareCall {
  final InstantShareCallMode mode;
  final List<String>? uploadFiles;
  final int? downloadNewerThanDays;

  InstantShareCall({required this.mode, this.uploadFiles, this.downloadNewerThanDays});
}
