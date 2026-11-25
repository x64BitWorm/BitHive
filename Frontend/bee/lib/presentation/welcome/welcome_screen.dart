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
  final TextEditingController _controller = TextEditingController(text: "");

  String label = "";
  bool loading = false;
  bool showAddressInputField = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
            showAddressInputField = true;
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
              if (showAddressInputField)
                Center(
                  child: Card(
                    margin: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text('Do you have a specific address or domain? Enter it here',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'IP / Domain',
                            labelStyle: Theme.of(context).textTheme.bodyMedium,
                            prefixIcon: Icon(Icons.router_outlined),
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                          controller: _controller,
                        )
                      ].map((widget) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: widget,
                      )).toList(),
                    ),
                  ),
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
                          final url = Uri.parse('https://github.com/x64BitWorm/BitHive/blob/main/USAGE.md');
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
                  final address = _controller.text.trim();
                  context.read<WelcomeBloc>().add(WelcomeConnectToHiveEvent(
                      address: address.isEmpty ? null : address,
                  ));
                },
                icon: loading
                  ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.inversePrimary,
                        ),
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
