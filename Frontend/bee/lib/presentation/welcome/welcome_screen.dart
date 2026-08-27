import 'package:bit_hive/presentation/welcome/welcome_bloc.dart';
import 'package:bit_hive/presentation/welcome/welcome_event.dart';
import 'package:bit_hive/presentation/welcome/welcome_state.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/appbar_widget.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

@Preview(
    name: 'Welcome Screen',
    size: Size(300, 600),
)
Widget welcomeScreenPreview() {
  return BlocProvider<WelcomeBloc>(
    create: (_) => WelcomeBloc(),
    child: const WelcomeScreen(),
  );
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String label = "";
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WelcomeBloc, WelcomeState>(
      listener: (context, state) {
        if (state is WelcomeNavigateToConnectHiveState) {
          setState(() {
            label = state.label;
            loading = state.loading;
          });
        } else if (state is WelcomeHiveFoundState) {
          if (state.found) {
            context.go("/pairing");
          } else {
            Fluttertoast.showToast(msg: "Unable to find Hive in the same network");
          }
          setState(() {
            loading = false;
          });
        }
      },
      child: Scaffold(
        appBar: AppBarWidget(),
        body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text('Welcome to BitHive!',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium,
                  children: [
                    TextSpan(text: '''
It allows you to securely backup data from your devices (Android/IOS) directly to your PC. Private, Free, Locally

If you already setup a Hive -
1. Connect to same WiFi network as your PC with running Hive
2. On PC, if you don't see the "Adding\u00a0devices" heading, click "Add\u00a0Device" button at top right corner
3. Proceed with "Connect\u00a0to\u00a0Hive" button below

'''
                    ),
                    TextSpan(text: 'Otherwise, please '),
                    TextSpan(
                      text: 'setup Hive first',
                      style: TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () async {
                          final url = Uri.parse('https://flutter.dev'); // todo real url
                          await launchUrl(url);
                        },
                    ),
                    TextSpan(text: label),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FilledButton.icon(
                onPressed: () {
                  if (loading) {
                    return;
                  }
                  context.read<WelcomeBloc>().add(WelcomeConnectToHiveEvent());
                },
                icon: loading
                  ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)
                    )
                  : const Icon(Icons.arrow_forward),
                iconAlignment: IconAlignment.end,
                label: const Text('Connect to Hive'),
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
      ),
    );
  }
}
