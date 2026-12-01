import 'package:flutter/material.dart';

import 'controllers/game_controller.dart';
import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

class MathGridApp extends StatefulWidget {
  const MathGridApp({super.key, required this.controller});

  final GameController controller;

  @override
  State<MathGridApp> createState() => _MathGridAppState();
}

class _MathGridAppState extends State<MathGridApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    widget.controller.onBillingBanner = (msg) {
      _messengerKey.currentState?.showSnackBar(SnackBar(content: Text(msg)));
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        return MaterialApp(
          title: 'MindForge',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _messengerKey,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: ctrl.themeMode,
          home: ctrl.progress.onboardingCompleted
              ? AppShell(controller: ctrl)
              : OnboardingScreen(
                  onFinish: () async {
                    await ctrl.updateSettings(onboardingCompleted: true);
                    await ctrl.analytics.logOnboardingComplete(skipped: false);
                  },
                ),
        );
      },
    );
  }
}
