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
    return Scaffold(
      appBar: AppBarWidget(title: 'Welcome to BitHive!'),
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
                    TextSpan(text: '''
It seems that you running this program for first time. 

BitHive allows you to securely backup data from your Android devices directly to your PC. Private, Free, Locally
'''
                    ),
                    TextSpan(
                      text: 'How can I use the app?',
                      style: TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () async {
                          final url = Uri.parse('https://github.com/x64BitWorm/BitHive/blob/main/USAGE.md');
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
              label: const Text('Lets start'),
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
