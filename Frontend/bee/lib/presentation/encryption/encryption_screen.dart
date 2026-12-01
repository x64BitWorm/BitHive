import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../utils/date.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/string_dialog.dart';
import 'encryption_bloc.dart';
import 'encryption_event.dart';
import 'encryption_state.dart';

class EncryptionScreen extends StatefulWidget {
  const EncryptionScreen({super.key});

  @override
  State<EncryptionScreen> createState() => _EncryptionScreenState();
}

class _EncryptionScreenState extends State<EncryptionScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EncryptionBloc>().add(EncryptionOpenedEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EncryptionBloc, EncryptionState>(
      builder: (BuildContext context, EncryptionState state) {
        final l10n = AppLocalizations.of(context)!;
        final activeKey = state.activeKey;
        final keys = state.keys;

        return Scaffold(
          appBar: AppBarWidget(
            caption: l10n.encryptionTitle,
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (String value) async {
                  if (value == 'add') {
                    final idValue = await showTextInputDialog(context, l10n.encryptionAddKeyTitle, "",
                      helperText: l10n.encryptionAddKeyHelper,
                      hintText: l10n.encryptionAddKeyHint,
                    );
                    if (idValue == null) {
                      return;
                    }
                    var parts = idValue.split(":");
                    if (parts.length == 1) {
                      parts = ["", ""];
                    }
                    context.read<EncryptionBloc>().add(EncryptionAddKeyEvent(
                      id: parts[0],
                      value: parts[1],
                    ));
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'add',
                    child: Row(
                      children: [
                        const Icon(Icons.add),
                        const SizedBox(width: 12),
                        Text(l10n.encryptionAdd),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: SingleChildScrollView(
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Card(
                  color: Colors.cyan.shade50,
                  elevation: 2.0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.encryptionExperimentalTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(l10n.encryptionExperimentalBody),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: keys.length,
                  itemBuilder: (context, index) {
                    final key = keys[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: activeKey == key.id ? null : Color.fromARGB(0, 0, 0, 0),
                        child: const Icon(Icons.key),
                      ),
                      title: Text(key.id!),
                      subtitle: Text(formatDate(key.createdAt, includeYear: true)),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_horiz),
                        onSelected: (String value) async {
                          if (value == 'activate') {
                            context.read<EncryptionBloc>().add(EncryptionSelectKeyEvent(id: key.id!));
                            await _showRestartDialog(context);
                          } else if (value == 'disable') {
                            context.read<EncryptionBloc>().add(EncryptionDisableKeyEvent());
                            await _showRestartDialog(context);
                          } else if (value == 'copy') {
                            await Clipboard.setData(ClipboardData(text: "${key.id!}:${key.value!}"));
                            Fluttertoast.showToast(msg: l10n.encryptionKeyCopied);
                          } else if (value == 'delete') {
                            final confirm = await showConfirmDialog(context, l10n.encryptionDeleteKeyTitle, l10n.encryptionDeleteKeyMessage);
                            if (confirm != true) {
                              return;
                            }
                            context.read<EncryptionBloc>().add(EncryptionDeleteKeyEvent(id: key.id!));
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          if (activeKey != key.id)
                            PopupMenuItem<String>(
                              value: 'activate',
                              child: ListTile(
                                leading: const Icon(Icons.arrow_forward_outlined),
                                title: Text(l10n.encryptionActivate),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          if (activeKey == key.id)
                            PopupMenuItem<String>(
                              value: 'disable',
                              child: ListTile(
                              leading: const Icon(Icons.close),
                              title: Text(l10n.encryptionDisable),
                              contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          PopupMenuItem<String>(
                            value: 'copy',
                            child: ListTile(
                              leading: const Icon(Icons.copy),
                              title: Text(l10n.copy),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          if (activeKey != key.id)
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: ListTile(
                                leading: const Icon(Icons.delete, color: Colors.redAccent),
                                title: Text(l10n.delete, style: const TextStyle(color: Colors.redAccent)),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}

Future<void> _showRestartDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        title: Text(l10n.encryptionRestartTitle),
        content: Text(l10n.encryptionRestartBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.ok),
          ),
        ],
      );
    },
  );
}
