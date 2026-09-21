import 'package:bit_hive/presentation/pairing/pairing_bloc.dart';
import 'package:bit_hive/presentation/pairing/pairing_event.dart';
import 'package:bit_hive/presentation/pairing/pairing_state.dart';
import 'package:flutter/material.dart';
import 'package:bit_hive/widgets/appbar_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<StatefulWidget> createState() => _PairingScreenPairing();
}

class _PairingScreenPairing extends State<PairingScreen> {
  String emojis = "";
  bool loading = false;

  @override
  void initState() {
    super.initState();
    context.read<PairingBloc>().add(PairingInitEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PairingBloc, PairingState>(
      listener: (context, state) {
        if (state is PairingDisplayState) {
          setState(() {
            emojis = state.token;
          });
        } else if (state is PairingLoadingState) {
          setState(() {
            loading = true;
          });
        } else if (state is PairingToSplashState) {
          context.go("/");
        } else if (state is PairingErrorState) {
          Fluttertoast.showToast(msg: "Error: ${state.message}");
          context.go("/");
        }
      },
      child: Scaffold(
        appBar: AppBarWidget(),
        body: Padding(
          padding: .all(10.0),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            children: [
              Text(
                'Hive Pairing',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                'For a secure connection, please ensure your PC displays same emojis -',
              ),
              SizedBox(height: 25),
              Text(
                emojis,
                style: TextStyle(fontSize: 36.0),
                textAlign: .center,
              ),
              SizedBox(height: 15),
              Card(
                color: Colors.cyan.shade50,
                elevation: 2.0,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Is Hive not showing emojis?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text('Make sure you click the "+" in the top right corner in Hive. Then click "Deny" here and try again.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: Padding(
          padding: .all(10.0),
          child: loading
              ? const CircularProgressIndicator()
              : Row(
                  mainAxisAlignment: .end,
                  children: [
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<PairingBloc>().add(PairingDenyEvent()),
                      icon: const Icon(Icons.close),
                      iconAlignment: .end,
                      label: const Text('Deny'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    FilledButton.icon(
                      onPressed: () => context.read<PairingBloc>().add(
                        PairingConnectEvent(),
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      iconAlignment: .end,
                      label: const Text('Connect'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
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
