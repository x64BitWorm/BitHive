import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/appbar_widget.dart';
import 'help_bloc.dart';
import 'help_state.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

@Preview(name: 'Help Screen', size: Size(300, 600))
Widget helpScreenPreview() {
  return BlocProvider<HelpBloc>(
    create: (_) => HelpBloc(),
    child: const HelpScreen(),
  );
}

class _HelpScreenState extends State<HelpScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpBloc, HelpState>(
      builder: (BuildContext context, HelpState state) {
        final l10n = AppLocalizations.of(context)!;
        return Scaffold(
          appBar: AppBarWidget(),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  l10n.helpTitle,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text: l10n.helpBody,
                      ),
                      TextSpan(
                        text: l10n.helpReadMore,
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            final url = Uri.parse(l10n.usageDocsUrl);
                            await launchUrl(url);
                          },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12.0),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text: l10n.privacyPolicy,
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            final url = Uri.parse(l10n.privacyPolicyUrl);
                            await launchUrl(url);
                          },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
