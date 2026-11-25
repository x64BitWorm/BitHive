import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/bridge_service.dart';
import '../../main.dart';
import '../../widgets/appbar_widget.dart';
import '../pairing/pairing_screen.dart';
import 'add_device_bloc.dart';
import 'add_device_event.dart';
import 'add_device_state.dart';

class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  State<StatefulWidget> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  final BridgeService bridgeService = getIt<BridgeService>();

  @override
  void initState() {
    super.initState();
    context.read<AddDeviceBloc>().add(AddDeviceStartEvent());
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          bridgeService.newDeviceStopListener();
          Navigator.of(context).pop();
        }
      },
      child: BlocListener<AddDeviceBloc, AddDeviceState>(
        listener: (context, state) {
          if (state is AddDeviceApproveState) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PairingScreen(token: state.token, beeIP: state.beeIP),
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBarWidget(
            title: 'Adding devices',
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                FractionallySizedBox(
                  widthFactor: 0.75,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium,
                          children: const [
                            TextSpan(text: '''
Congrats! You created your hive. For adding new device -
  1. Download android app
  2. Continue connecting in app
'''
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Column(
                    children: [
                      Text('Android app page',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold
                        ),
                      ),
                      Image.asset('assets/qr-code.png',
                        width: 248,
                        height: 292,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
