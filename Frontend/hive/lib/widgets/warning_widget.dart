import 'dart:io';

import 'package:disk_space_2/disk_space_2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

class WarningBlockWidget extends StatefulWidget {
  final IconData icon;
  final String labelText;
  final String buttonText;
  final void Function()? onPressed;

  const WarningBlockWidget({super.key, required this.icon, required this.buttonText, required this.labelText, required this.onPressed});

  @override
  State<StatefulWidget> createState() => _WarningBlockWidgetState();
}

class _WarningBlockWidgetState extends State<WarningBlockWidget> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.orangeAccent,
              width: 2.0,
            ),
          ),
        ),
        child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      children: [
                        Icon(widget.icon, size: 20, color: Colors.orangeAccent),
                        const SizedBox(width: 10),
                        Text(
                          widget.labelText,
                          style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w400),
                        ),
                        Spacer(),
                        TextButton(
                          onPressed: widget.onPressed,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.orangeAccent,
                          ),
                          child: Text(widget.buttonText),
                        )
                      ]
                  )
                ]
            )
        )
    );
  }
}
