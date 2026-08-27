import 'package:flutter/material.dart';

import '../models/device_settings.dart';

class LocationsWidget extends StatefulWidget {
  final List<FolderBinding> items;
  final Function(List<FolderBinding>) onSelectionChanged;
  final List<FolderBinding>? initialSelected;

  const LocationsWidget({
    super.key,
    required this.items,
    required this.onSelectionChanged,
    this.initialSelected,
  });

  @override
  State<LocationsWidget> createState() => _LocationsWidgetState();
}

class _LocationsWidgetState extends State<LocationsWidget> {
  late Set<int> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = {
      ...?widget.initialSelected?.map((item) => item.id),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: widget.items.map((item) {
          final isSelected = _selectedIds.contains(item.id);
          return ListTile(
            title: Text(
              item.dir,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              item.value ?? item.type,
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
                  _selectedIds.remove(item.id);
                } else {
                  _selectedIds.add(item.id);
                }

                final selectedItems = widget.items
                    .where((i) => _selectedIds.contains(i.id))
                    .toList();
                widget.onSelectionChanged(selectedItems);
              });
            },
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          );
        }).toList(),
      ),
    );
  }
}
