import 'package:flutter/material.dart';

class AppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onClose;
  final List<Widget>? actions;

  const AppBarWidget({super.key, required this.title, this.onClose, this.actions});

  @override
  State<StatefulWidget> createState() => _AppBarWidgetState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _AppBarWidgetState extends State<AppBarWidget> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      title: Row(
        children: [
          Text(widget.title, style: TextStyle(fontWeight: FontWeight.w400, color: Colors.white)),
        ],
      ),
      actions: widget.actions,
    );
  }
}
