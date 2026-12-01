import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/presentation/syncback/syncback_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../models/instant_share_call.dart';
import '../../widgets/appbar_widget.dart';
import 'syncback_bloc.dart';
import 'syncback_state.dart';

class SyncbackScreen extends StatefulWidget {
  const SyncbackScreen({super.key});

  @override
  State<SyncbackScreen> createState() => _SyncbackScreenState();
}

class _SyncbackScreenState extends State<SyncbackScreen> {
  DateTime _newerThanDate = DateTime.now().subtract(Duration(days: 180));

  @override
  void initState() {
    super.initState();
    context.read<SyncbackBloc>().add(SyncbackOpenedEvent());
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _newerThanDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _newerThanDate) {
      setState(() {
        _newerThanDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncbackBloc, SyncbackState>(
      builder: (BuildContext context, SyncbackState state) {
        final l10n = AppLocalizations.of(context)!;
        return Scaffold(
          appBar: AppBarWidget(caption: l10n.syncBackTitle),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(l10n.syncBackDescription),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.syncBackFilesAfter(_newerThanDate.toIso8601String().split('T')[0]),
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      icon: const Icon(Icons.date_range),
                      onPressed: () => _pickDate(context),
                    ),
                  ],
                ),
                Spacer(),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.start),
                    iconAlignment: .end,
                    label: Text(l10n.syncBackRun),
                    onPressed: () {
                      context.go("/instant", extra: InstantShareCall(
                          mode: .download,
                          downloadNewerThanDays: _calendarDaysAgo(_newerThanDate)),
                      );
                    },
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

int _calendarDaysAgo(DateTime date) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final chosen = DateTime.utc(date.year, date.month, date.day);
  return today.difference(chosen).inDays;
}
