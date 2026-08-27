import 'package:bit_hive/presentation/home/home_event.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/material.dart';
import 'package:bit_hive/models/dashboard_item.dart';
import 'package:bit_hive/widgets/appbar_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'home_bloc.dart';
import 'home_presentation_event.dart';
import 'home_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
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
        }
      },
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (BuildContext context, HomeState state) {
          final items = state is HomeSetItemsState ? state.items : [];
          final actionsAvailable =
              state is HomeSetItemsState && state.isHostDetected;
          return Scaffold(
            appBar: AppBarWidget(
              actions: [
                IconButton(
                  icon: Icon(Icons.help_outline),
                  tooltip: 'Help',
                  onPressed: () {
                    context.push("/help");
                  },
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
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
            ),
            floatingActionButton: actionsAvailable
                ? SizedBox(
                    width: 60,
                    height: 60,
                    child: FloatingActionButton(
                      onPressed: () =>
                          context.read<HomeBloc>().add(HomeOpenFilesEvent()),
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
          padding: const EdgeInsets.all(16.0),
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
            ],
          ),
        ),
      ),
    );
  }
}
