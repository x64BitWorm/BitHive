import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

Future<String?> showTextInputDialog(BuildContext context, String title, String initialText, {String hintText = "", String helperText = ""}) async {
  final TextEditingController controller = TextEditingController(text: initialText);

  return showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      final l10n = AppLocalizations.of(context)!;
      return AlertDialog(
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: hintText,
            helperText: helperText,
          ),
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            child: Text(l10n.cancel),
            onPressed: () {
              Navigator.of(context).pop(null);
            },
          ),
          ElevatedButton(
            child: Text(l10n.apply),
            onPressed: () {
              Navigator.of(context).pop(controller.text);
            },
          ),
        ],
      );
    },
  );
}
