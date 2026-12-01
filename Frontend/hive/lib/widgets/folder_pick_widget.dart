import 'dart:io';

import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:disk_space_2/disk_space_2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

class FolderPickWidget extends StatefulWidget {
  final TextEditingController? controller;
  final String labelText;

  const FolderPickWidget({super.key, this.controller, required this.labelText});

  @override
  State<StatefulWidget> createState() => _FolderPickWidgetState();
}

class _FolderPickWidgetState extends State<FolderPickWidget> {
  int? freeSpaceGb;

  @override
  void initState() {
    super.initState();
    _setupControllerListener();
  }

  Future<void> _pickDirectory() async {
    String? initDir = widget.controller?.text;
    if (initDir != null && !await Directory(initDir).exists()) {
      initDir = null;
    }

    String? selectedDirectory = await FilePicker.getDirectoryPath(
        initialDirectory: initDir
    );
    if (selectedDirectory != null) {
      widget.controller?.text = selectedDirectory;
    }
  }

  void _setupControllerListener() {
    widget.controller?.addListener(() async {
      var selectedDirectory = widget.controller?.text;
      if (selectedDirectory != null && selectedDirectory != "") {
        double? freeMB = await DiskSpace.getFreeDiskSpaceForPath(p.rootPrefix(selectedDirectory));
        setState(() {
          if (freeMB != null) {
            freeSpaceGb = (freeMB / 1024).toInt();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextField(
      controller: widget.controller,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        isDense: true,
        labelText: widget.labelText,
        helperText: freeSpaceGb == null ? "" : l10n.freeSpaceGb(freeSpaceGb!),
        labelStyle: Theme.of(context).textTheme.bodyMedium,
        helperStyle: Theme.of(context).textTheme.bodySmall,
        border: OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(Icons.folder),
          onPressed: _pickDirectory,
        ),
      ),
    );
  }
}
