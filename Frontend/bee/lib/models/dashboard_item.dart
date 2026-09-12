import 'package:flutter/cupertino.dart';

class DashboardItemButton {
  final String text;
  final Color color;
  final void Function()? onPressed;

  const DashboardItemButton({
    required this.text,
    required this.color,
    required this.onPressed,
  });
}

class DashboardItem {
  final String title;
  final String info;
  final IconData icon;
  final Color color;
  final DashboardItemButton? button;

  const DashboardItem({
    required this.title,
    required this.info,
    required this.icon,
    required this.color,
    this.button,
  });
}
