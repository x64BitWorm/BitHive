import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/presentation/permissions/permissions_bloc.dart';
import 'package:bit_hive/presentation/permissions/permissions_event.dart';
import 'package:bit_hive/presentation/permissions/permissions_state.dart';
import 'package:flutter/material.dart';
import 'package:bit_hive/widgets/appbar_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _PermissionsScreenPairing();
}

class _PermissionsScreenPairing extends State<PermissionsScreen> {
  bool requestForFiles = false;
  bool requestForNotifications = false;

  @override
  void initState() {
    super.initState();
    context.read<PermissionsBloc>().add(PermissionsInitEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<PermissionsBloc, PermissionsState>(
      listener: (context, state) {
        if (state is PermissionsButtonsState) {
          setState(() {
            requestForFiles = state.requestFiles;
            requestForNotifications = state.requestNotifications;
          });
        } else if (state is PermissionsSplashState) {
          context.go("/");
        }
      },
      child: Scaffold(
        appBar: AppBarWidget(),
        body: Padding(
          padding: .all(10.0),
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisAlignment: .start,
            children: [
              Text(l10n.permissionsTitle, style: Theme.of(context).textTheme.bodyLarge),
              Text(
                l10n.permissionsIntro,
              ),
              SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Column(
                  crossAxisAlignment: .stretch,
                  mainAxisAlignment: .center,
                  spacing: 5,
                  children: [
                    permissionButton(
                        l10n.permissionsBattery, Icons.battery_full,
                            () => context.read<PermissionsBloc>().add(PermissionsOpenSettingsEvent())
                    ),
                    if (requestForFiles)
                      permissionButton(
                          l10n.permissionsGrantFiles, Icons.file_open,
                              () => context.read<PermissionsBloc>().add(PermissionsFilesRequestedEvent())
                      ),
                    if (requestForNotifications)
                      permissionButton(
                          l10n.permissionsGrantNotifications, Icons.notifications,
                              () => context.read<PermissionsBloc>().add(PermissionsNotificationsRequestedEvent())
                      ),
                  ],
                ),
              ),
              SizedBox(height: 30),
              Text(
                l10n.permissionsPowerManagementHint,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget permissionButton(String text, IconData icon, void Function()? onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      iconAlignment: .start,
      label: Text(text),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
