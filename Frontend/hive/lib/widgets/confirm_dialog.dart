import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

Future<bool?> showConfirmDialog(BuildContext context, String title, String description) async {
  return showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        title: Text(title),
        content: Text(description),
        actions: <Widget>[
          TextButton(
            child: Text(l10n.cancel),
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.red.shade900,
            ),
            child: Text(l10n.confirm),
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
          ),
        ],
      );
    },
  );
}
