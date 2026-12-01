import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class LocationTile extends StatefulWidget {
  final String initialDir;
  final String initialPath;

  final ValueChanged<String> onDirChanged;
  final ValueChanged<String> onPathChanged;
  final VoidCallback onDelete;

  const LocationTile({
    super.key,
    required this.initialDir,
    required this.initialPath,
    required this.onDirChanged,
    required this.onPathChanged,
    required this.onDelete,
  });

  @override
  State<LocationTile> createState() => _LocationTileState();
}

class _LocationTileState extends State<LocationTile> {
  late final TextEditingController _controllerDir;
  late final TextEditingController _controllerPath;

  @override
  void initState() {
    super.initState();
    _controllerDir = TextEditingController(text: widget.initialDir);
    _controllerPath = TextEditingController(text: widget.initialPath);
  }

  @override
  void dispose() {
    _controllerDir.dispose();
    _controllerPath.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LocationTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDir != oldWidget.initialDir &&
        widget.initialDir != _controllerDir.text) {
      _controllerDir.text = widget.initialDir;
    }
    if (widget.initialPath != oldWidget.initialPath &&
        widget.initialPath != _controllerPath.text) {
      _controllerPath.text = widget.initialPath;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _controllerDir,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: l10n.directory,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: widget.onDirChanged,
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _controllerPath,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: l10n.path,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: widget.onPathChanged,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 24),
            onPressed: widget.onDelete,
          ),
        ],
      ),
    );
  }
}
