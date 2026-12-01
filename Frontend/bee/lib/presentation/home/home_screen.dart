import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/presentation/home/home_event.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/material.dart';
import 'package:bit_hive/models/dashboard_item.dart';
import 'package:bit_hive/widgets/appbar_widget.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../models/instant_share_call.dart';
import 'home_bloc.dart';
import 'home_presentation_event.dart';
import 'home_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
}

@Preview(name: 'Home Screen', size: Size(300, 600))
Widget homeScreenPreview() {
  return BlocProvider<HomeBloc>(
    create: (_) => HomeBloc(),
    child: const HomeScreen(),
  );
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(HomeInitEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<HomeBloc, HomePresentationEvent>(
      listener: (context, event) {
        if (event is HomeToastPresentationEvent) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(event.message)));
        } else if (event is SyncSettingsEvent) {
          context.push("/settings");
        } else if (event is FilesSharedEvent) {
          context.go("/instant", extra: InstantShareCall(mode: .upload, uploadFiles: event.files));
        }
      },
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (BuildContext context, HomeState state) {
          final items = state is HomeSetItemsState ? state.items : [];
          final progressBar = state is HomeSetItemsState ? state.progressBlock: null;
          final actionsAvailable =
              state is HomeSetItemsState && state.isHostDetected;
          return Scaffold(
            appBar: _buildActionBar(actionsAvailable),
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if (progressBar != null)
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: .center,
                          crossAxisAlignment: .start,
                          children: [
                            Row(
                              mainAxisAlignment: .start,
                              children: [
                                Icon(progressBar.status == .fail
                                    ? Icons.warning
                                    : progressBar.status == .done
                                      ? Icons.done
                                      : Icons.sync, size: 24),
                                const SizedBox(width: 8),
                                Text(
                                  progressBar.title,
                                  style: TextStyle(fontSize: 18),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () =>
                                      context.read<HomeBloc>().add(SyncStopEvent()),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(value: progressBar.value / progressBar.maxValue),
                          ],
                        ),
                      ),
                    ),
                  if (items.isNotEmpty)
                    SingleChildScrollView(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: List.generate(items.length, (index) {
                          final isLastOdd =
                              index == items.length - 1 && items.length % 2 != 0;

                          final width = isLastOdd
                              ? double.infinity
                              : (MediaQuery.of(context).size.width - (8 * 2 + 12)) /
                              2; // padding (8*2) and spacing (12)

                          return SizedBox(
                            width: width,
                            child: _buildCard(items[index]),
                          );
                        }),
                      ),
                    ),
                  if (items.isEmpty)
                    LinearProgressIndicator(),
                ],
              ),
            ),
            floatingActionButton: actionsAvailable
                ? SizedBox(
                    width: 60,
                    height: 60,
                    child: FloatingActionButton(
                      onPressed: () => context.push("/explore"),
                      child: const Icon(Icons.explore, size: 40),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget _buildCard(DashboardItem item) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 2.0),
          child: Column(
            mainAxisAlignment: .center,
            crossAxisAlignment: .start,
            children: [
              Row(
                mainAxisAlignment: .start,
                children: [
                  Icon(item.icon, size: 24, color: item.color),
                  const SizedBox(width: 8),
                  Text(
                    item.title,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(item.info, style: TextStyle(color: Colors.grey.shade600)),
              if (item.button case final button?)
                SizedBox(
                  height: 35.0,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: button.color,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: button.onPressed,
                      child: Text(button.text),
                    ),
                  ),
                )
              else
                const SizedBox(height: 35.0),
            ],
          ),
        ),
      ),
    );
  }

  AppBarWidget _buildActionBar(bool actionsAvailable) {
    final l10n = AppLocalizations.of(context)!;
    return AppBarWidget(
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (String value) {
            if (value == 'help') {
              context.push("/help");
            } else if (value == 'logs') {
              context.push("/logs");
            } else if (value == 'syncBack') {
              context.push("/syncback");
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'help',
              child: Row(
                children: [
                  const Icon(Icons.help_outline),
                  const SizedBox(width: 12),
                  Text(l10n.homeHelp),
                ],
              ),
            ),
            if (actionsAvailable)
              PopupMenuItem<String>(
                value: 'syncBack',
                child: Row(
                  children: [
                    const Icon(Icons.backup),
                    const SizedBox(width: 12),
                    Text(l10n.homeSyncBack),
                  ],
                ),
              ),
            PopupMenuItem<String>(
              value: 'logs',
              child: Row(
                children: [
                  const Icon(Icons.monitor_heart),
                  const SizedBox(width: 12),
                  Text(l10n.homeLogs),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
