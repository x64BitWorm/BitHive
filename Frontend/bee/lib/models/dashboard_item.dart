import 'package:flutter/cupertino.dart';

class DashboardItem {
  final String title;
  final String info;
  final IconData icon;
  final Color color;

  const DashboardItem({
    required this.title,
    required this.info,
    required this.icon,
    required this.color,
  });
}
