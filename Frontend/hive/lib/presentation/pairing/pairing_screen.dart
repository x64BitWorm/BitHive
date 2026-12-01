import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../widgets/appbar_widget.dart';
import 'pairing_bloc.dart';
import 'pairing_event.dart';
import 'pairing_state.dart';

class PairingScreen extends StatelessWidget {
  final String token;
  final String beeIP;

  const PairingScreen({super.key, required this.token, required this.beeIP});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PairingBloc>(
      create: (_) => PairingBloc()..add(PairingShowEvent(token: token, beeIP: beeIP)),
      child: _PairingBody(),
    );
  }
}

class _PairingBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<PairingBloc, PairingState>(
      listener: (context, state) {
        if (state is PairingDeniedState || state is PairingConnectedState) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        if (state is! PairingDisplayState) {
          return const SizedBox.shrink();
        }

        return Scaffold(
          appBar: AppBarWidget(title: l10n.beePairingTitle),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(l10n.pairingIncomingRequest),
                Text(l10n.pairingEmojisNotice),
                const SizedBox(height: 30),
                Center(
                  child: Column(
                    children: [
                      Text(
                        state.token,
                        style: const TextStyle(fontSize: 36.0),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        l10n.beeIpIs(state.beeIP),
                        style: const TextStyle(fontSize: 18.0),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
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
                  onPressed: () =>
                      context.read<PairingBloc>().add(PairingDenyEvent()),
                  icon: const Icon(Icons.close),
                  iconAlignment: IconAlignment.end,
                  label: Text(l10n.deny),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                FilledButton.icon(
                  onPressed: () =>
                      context.read<PairingBloc>().add(PairingConnectEvent()),
                  icon: const Icon(Icons.arrow_forward),
                  iconAlignment: IconAlignment.end,
                  label: Text(l10n.connect),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
