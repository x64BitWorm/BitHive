import 'package:bit_hive/models/device_short_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../main.dart';
import '../../widgets/warning_widget.dart';
import '../device_settings/device_settings_screen.dart';
import '../error/error_screen.dart';

import '../../widgets/appbar_widget.dart';
import 'home_bloc.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeScreen extends StatefulWidget {
  late int sizeGb;
  late int filesCount;
  late List<DeviceShortInfo> devices;
  late bool isWritable;

  HomeScreen({
    super.key,
    required this.devices,
    required this.sizeGb,
    required this.filesCount,
    required this.isWritable,
  });

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(HomeStartEvent());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    context.read<HomeBloc>().add(HomeStartEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) {
          if (state is HomeInitialState) {
            setState(() {
              widget.devices = state.devices;
              widget.sizeGb = state.sizeGb;
              widget.filesCount = state.filesCount;
              widget.isWritable = state.isWritable;
            });
          } else if (state is HomeErrorState) {
            showErrorDialog(
              context: context,
              title: 'Error',
              message: state.errorMessage,
              isFatal: false,
            );
          } else if (state is HomeAddDeviceState) {
            context.push('/add-device');
          }
        },
        child: widget.devices.isEmpty
            ? _buildEmptyDeviceList()
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: FractionallySizedBox(
                  widthFactor: 0.85,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      if (!widget.isWritable)
                        WarningBlockWidget(
                          icon: Icons.sd_storage_outlined,
                          labelText: 'Content storage device is unavailable',
                          buttonText: 'Retry',
                          onPressed: () => context.read<HomeBloc>().add(HomeStartEvent()),
                        ),
                      RichText(
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium,
                          children: [
                            const TextSpan(text: 'Content Size - '),
                            TextSpan(
                              text: widget.sizeGb.toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(text: ' Gb, Files - '),
                            TextSpan(
                              text: widget.filesCount.toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(text: ', Devices - '),
                            TextSpan(
                              text: widget.devices.length.toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _buildDeviceList(),
                      ),
                    ],
                  ),
                ),
              ),
      ),
      floatingActionButton: SizedBox(
        width: 60,
        height: 60,
        child: FloatingActionButton(
          onPressed: () => context.read<HomeBloc>().add(HomeHiveFolderEvent()),
          tooltip: 'Open Content Folder',
          child: const Icon(Icons.folder_outlined, size: 40),
        ),
      ),
    );
  }

  PreferredSizeWidget? _buildAppBar() {
    return AppBarWidget(
      title: 'Hive',
      actions: [
        IconButton(
          icon: Icon(Icons.add),
          color: Colors.white,
          tooltip: 'Add Device',
          onPressed: () => context.read<HomeBloc>().add(HomeAddDeviceEvent()),
        ),
        IconButton(
          icon: Icon(Icons.settings),
          color: Colors.white,
          tooltip: 'Settings',
          onPressed: () => context.push("/settings"),
        ),
        IconButton(
          icon: Icon(Icons.help_outline),
          color: Colors.white,
          tooltip: 'Help',
          onPressed: () => context.push("/help"),
        ),
      ],
    );
  }

  Widget _buildEmptyDeviceList() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.devices, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Add your first device!',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Connect your Android device to start backing up.',
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.read<HomeBloc>().add(HomeAddDeviceEvent()),
            icon: const Icon(Icons.add),
            label: const Text('Add device'),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceList() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text('Devices List', style: TextStyle(fontWeight: FontWeight.bold)),
          SingleChildScrollView(
            child: GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.5,
              ),
              itemCount: widget.devices.length,
              itemBuilder: (context, index) {
                return _buildCard(widget.devices[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(DeviceShortInfo item) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.android, size: 24, color: Colors.cyan),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            item.lastConnect ?? "",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DeviceSettingsScreen(
                            deviceId: item.id,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
