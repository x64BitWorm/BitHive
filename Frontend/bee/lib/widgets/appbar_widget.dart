import 'package:flutter/material.dart';

class AppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  final List<Widget>? actions;
  final String? caption;

  const AppBarWidget({super.key, this.actions, this.caption});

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
          Image.asset(
            'assets/logo.png',
            width: 32,
            height: 32,
          ),
          const SizedBox(width: 8),
          Text(widget.caption ?? 'BitHive', style: TextStyle(fontWeight: FontWeight.w400)),
        ],
      ),
      actions: widget.actions,
    );
  }
}
