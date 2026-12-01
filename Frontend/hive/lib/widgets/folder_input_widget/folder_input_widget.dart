import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'folder_input_bloc.dart';

class FolderInputWidget extends StatelessWidget {
  final String initialValue;
  final String label;
  final String hint;
  final ValueChanged<String>? onChanged;

  const FolderInputWidget({
    super.key,
    required this.initialValue,
    required this.label,
    this.hint = '',
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FolderInputBloc()..add(FolderInputInit(initialValue)),
      child: _FolderInputView(
        label: label,
        hint: hint,
        onChanged: onChanged,
      ),
    );
  }
}

class _FolderInputView extends StatefulWidget {
  final String label;
  final String hint;
  final ValueChanged<String>? onChanged;

  const _FolderInputView({required this.label, required this.hint, this.onChanged});

  @override
  State<_FolderInputView> createState() => _FolderInputViewState();
}

class _FolderInputViewState extends State<_FolderInputView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<FolderInputBloc, FolderInputState>(
      listener: (context, state) {
        if (state is FolderInputReady && _controller.text != state.value) {
          _controller.text = state.value;
          widget.onChanged?.call(state.value);
        }
      },
      child: TextField(
        controller: _controller,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.hint,
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          suffixIcon: IconButton(
            icon: Icon(Icons.folder),
            tooltip: l10n.selectFolder,
            onPressed: () => context.read<FolderInputBloc>().add(FolderInputSelectDir()),
          ),
        ),
        onChanged: (value) {
          context.read<FolderInputBloc>().add(FolderInputChanged(value));
          widget.onChanged?.call(value);
        },
      ),
    );
  }
}
