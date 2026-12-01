import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/presentation/welcome/welcome_bloc.dart';
import 'package:bit_hive/presentation/welcome/welcome_event.dart';
import 'package:bit_hive/presentation/welcome/welcome_state.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/appbar_widget.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback? onPressed;

  const WelcomeScreen({super.key, this.onPressed});

  @override
  State<StatefulWidget> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBarWidget(title: l10n.welcomeTitle),
      body: Padding(
        padding: .all(16.0),
        child: FractionallySizedBox(
          widthFactor: 0.75,
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            children: [
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium,
                  children: [
                    TextSpan(text: l10n.welcomeIntro),
                    TextSpan(
                      text: l10n.welcomeHowToUse,
                      style: TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () async {
                          final url = Uri.parse(l10n.usageGuideUrl);
                          await launchUrl(url);
                        },
                    ),
                  ],
                ),
              ),
              BlocListener<WelcomeBloc, WelcomeState>(
                listener: (context, state) {
                  if (state is WelcomeCompletedState) {
                    context.go("/create-hive");
                  }
                },
                child: Container(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: .all(10.0),
        child: Row(
          mainAxisAlignment: .end,
          children: [
            FilledButton.icon(
              onPressed: () => context.read<WelcomeBloc>().add(LetsStartEvent()),
              icon: const Icon(Icons.arrow_forward),
              iconAlignment: .end,
              label: Text(l10n.letsStart),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
