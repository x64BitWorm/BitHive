import 'package:bit_hive/presentation/splash/splash_bloc.dart';
import 'package:bit_hive/presentation/splash/splash_event.dart';
import 'package:bit_hive/presentation/splash/splash_state.dart';
import 'package:bit_hive/presentation/welcome/welcome_bloc.dart';
import 'package:bit_hive/presentation/welcome/welcome_event.dart';
import 'package:bit_hive/presentation/welcome/welcome_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/appbar_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SplashBloc>().add(SplashShowEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state is SplashRouteWelcomeState) {
          context.go("/welcome");
        } else if (state is SplashRouteMainState) {
          context.go("/home");
        }
      },
      child: Scaffold(
        body: Padding(
          padding: .all(16.0),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}
