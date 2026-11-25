import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/appbar_widget.dart';
import 'help_bloc.dart';
import 'help_state.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

@Preview(name: 'Help Screen', size: Size(300, 600))
Widget helpScreenPreview() {
  return BlocProvider<HelpBloc>(
    create: (_) => HelpBloc(),
    child: const HelpScreen(),
  );
}

class _HelpScreenState extends State<HelpScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpBloc, HelpState>(
      builder: (BuildContext context, HelpState state) {
        return Scaffold(
          appBar: AppBarWidget(),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'How to use it?',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text: '''
For the app to create backups, your smartphone and computer only need to be on the same Wi-Fi network occasionally.
You don't even need to launch the app to initiate a backup — your device will automatically start it when it's time for the next sync.
You can configure backup folders from your computer running Hive.
''',
                      ),
                      TextSpan(
                        text: 'Read more about usecases',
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
                    ],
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
