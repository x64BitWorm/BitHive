import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'error_bloc.dart';
import 'error_event.dart';
import 'error_state.dart';

/// Shows an error dialog with title, message and OK button.
///
/// If [isFatal] is `true`, pressing OK closes the application.
/// Otherwise the dialog is simply dismissed.
Future<void> showErrorDialog({
  required BuildContext context,
  required String title,
  required String message,
  bool isFatal = false,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return BlocProvider<ErrorBloc>(
        create: (_) => ErrorBloc()
          ..add(ShowErrorEvent(
            title: title,
            message: message,
            isFatal: isFatal,
          )),
        child: ErrorDialog(),
      );
    },
  );
}

class ErrorDialog extends StatelessWidget {
  const ErrorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ErrorBloc, ErrorState>(
      listener: (context, state) {
        if (state is ErrorHiddenState) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        if (state is! ErrorDisplayState) {
          return const SizedBox.shrink();
        }

        return AlertDialog(
          title: Text(state.title),
          content: SingleChildScrollView(
            child: Text(state.message),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                if (state.isFatal) {
                  exit(0);
                } else {
                  context.read<ErrorBloc>().add(DismissErrorEvent());
                }
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
