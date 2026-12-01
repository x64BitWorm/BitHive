import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/appbar_widget.dart';
import 'instant_share_bloc.dart';
import 'instant_share_event.dart';
import 'instant_share_state.dart';

class InstantShareScreen extends StatefulWidget {
  const InstantShareScreen({super.key});

  @override
  State<InstantShareScreen> createState() => _InstantShareScreenState();
}

class _InstantShareScreenState extends State<InstantShareScreen> {
  @override
  void initState() {
    super.initState();
    context.read<InstantShareBloc>().add(InstantShareInitEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InstantShareBloc, InstantShareState>(
      builder: (BuildContext context, InstantShareState state) {
        final l10n = AppLocalizations.of(context)!;
        final progressBar = state is InstantShareBaseState
            ? state.progressBlock
            : null;
        return Scaffold(
          appBar: AppBarWidget(caption: l10n.instantShareTitle),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: progressBar != null
                    ? [
                        Row(
                          mainAxisAlignment: .start,
                          children: [
                            Icon(Icons.send, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              progressBar.title,
                              style: TextStyle(fontSize: 18),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => context
                                  .read<InstantShareBloc>()
                                  .add(ShareStopEvent()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progressBar.value / progressBar.maxValue,
                        ),
                      ]
                    : [const CircularProgressIndicator()],
              ),
            ),
          ),
        );
      },
    );
  }
}
