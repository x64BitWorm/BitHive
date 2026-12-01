import 'package:flutter/material.dart';
import 'package:collection/collection.dart';

import 'package:bit_hive/l10n/app_localizations.dart';

import '../models/device_settings.dart';
import 'location_tile.dart';

class LocationsWidget extends StatefulWidget {
  final List<FolderBinding> basicItems;
  final Function(List<FolderBinding>) onSelectionChanged;
  final List<FolderBinding> initialSelected;

  const LocationsWidget({
    super.key,
    required this.basicItems,
    required this.onSelectionChanged,
    required this.initialSelected,
  });

  @override
  State<LocationsWidget> createState() => _LocationsWidgetState();
}

class _LocationsWidgetState extends State<LocationsWidget> {
  late Set<FolderBinding> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {
      ...widget.initialSelected,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        child: Column(
          children: [
            ...widget.basicItems.map((item) {
              final isSelected = _selected.contains(item);
              return _buildBasicTile(item, isSelected);
            }),
            ..._selected.where((item) => item.type == "path")
                .toList().sortedBy((item) => item.dir).map((item) {
              return LocationTile(
                key: ValueKey(item.guid),
                initialDir: item.dir,
                initialPath: item.value!,
                onDirChanged: (v) {
                  _selected.remove(item);
                  item.dir = v;
                  _selected.add(item);
                  _selectedChanged();
                },
                onPathChanged: (v) {
                  _selected.remove(item);
                  item.value = v;
                  _selected.add(item);
                  _selectedChanged();
                },
                onDelete: () {
                  setState(() {
                    _selected.remove(item);
                    _selectedChanged();
                  });
                },
              );
            }),
            Align(
              alignment: Alignment.bottomRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _selected.add(FolderBinding.create(dir: 'CustomPath', type: 'path', value: '/storage/emulated/0/books'));
                  });
                },
                style: TextButton.styleFrom(),
                child: Text(
                  l10n.addCustomPath,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicTile(FolderBinding item, bool isSelected) {
    return ListTile(
      title: Text(
        item.dir,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        item.type,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Colors.green, size: 24)
          : const Icon(Icons.radio_button_unchecked, color: Colors.grey, size: 24),
      onTap: () {
        setState(() {
          if (isSelected) {
            _selected.remove(item);
          } else {
            _selected.add(item);
          }

          _selectedChanged();
        });
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  void _selectedChanged() {
    widget.onSelectionChanged(_selected.toList());
  }
}
