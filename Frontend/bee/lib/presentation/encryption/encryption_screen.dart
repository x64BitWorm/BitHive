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
        final activeKey = state.activeKey;
        final keys = state.keys;

        return Scaffold(
          appBar: AppBarWidget(
            caption: 'Encryption',
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (String value) async {
                  if (value == 'add') {
                    final idValue = await showTextInputDialog(context, "Add key", "",
                      helperText: "Leave empty for auto generation",
                      hintText: "id(4 bytes):key(32 bytes)",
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
                  const PopupMenuItem<String>(
                    value: 'add',
                    child: Row(
                      children: [
                        Icon(Icons.add),
                        SizedBox(width: 12),
                        Text('Add'),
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
                      children: const [
                        Text('Experimental feature!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('At the moment, encryption is applied only to file contents, not to file names'),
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
                            Fluttertoast.showToast(msg: "<ID:KEY> copied to clipboard! Share it to another bee via safe way");
                          } else if (value == 'delete') {
                            final confirm = await showConfirmDialog(context, "Are you sure?", "Once the key is deleted, you will no longer be able to use it to encrypt or decrypt data on this device");
                            if (confirm != true) {
                              return;
                            }
                            context.read<EncryptionBloc>().add(EncryptionDeleteKeyEvent(id: key.id!));
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          if (activeKey != key.id)
                            const PopupMenuItem<String>(
                              value: 'activate',
                              child: ListTile(
                                leading: Icon(Icons.arrow_forward_outlined),
                                title: Text('Activate'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          if (activeKey == key.id)
                            const PopupMenuItem<String>(
                              value: 'disable',
                              child: ListTile(
                              leading: Icon(Icons.close),
                              title: Text('Disable'),
                              contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          const PopupMenuItem<String>(
                            value: 'copy',
                            child: ListTile(
                              leading: Icon(Icons.copy),
                              title: Text('Copy'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          if (activeKey != key.id)
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: ListTile(
                                leading: Icon(Icons.delete, color: Colors.redAccent),
                                title: Text('Delete', style: TextStyle(color: Colors.redAccent)),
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
    builder: (dialogContext) => AlertDialog(
      title: const Text('Restart required'),
      content: const Text('The encryption key will be applied after the app restarts.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
