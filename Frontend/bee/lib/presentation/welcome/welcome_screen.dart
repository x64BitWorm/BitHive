import 'package:bit_hive/l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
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
            Fluttertoast.showToast(msg: AppLocalizations.of(context)!.welcomeHiveNotFound);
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
              Text(l10n.welcomeTitle,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (showAddressInputField)
                Center(
                  child: Card(
                    margin: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(l10n.welcomeAddressPrompt,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: l10n.welcomeAddressLabel,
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
                    TextSpan(text: l10n.welcomeIntro),
                    TextSpan(text: l10n.welcomeOtherwisePlease),
                    TextSpan(
                      text: l10n.welcomeSetupHiveFirst,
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
                    TextSpan(text: label),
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
                label: Text(l10n.welcomeConnectToHive),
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
