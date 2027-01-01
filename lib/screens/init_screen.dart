import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/feedback.dart';
import 'package:jmcomic3/basic/log.dart';
import 'package:jmcomic3/basic/methods.dart';
import 'package:jmcomic3/configs/Authentication.dart';
import 'package:jmcomic3/configs/configs.dart';
import 'package:jmcomic3/configs/login.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import '../basic/web_dav_sync.dart';
import '../configs/passed.dart';
import 'app_screen.dart';
import 'first_login_screen.dart';
import 'network_setting_screen.dart';
import 'components/startup_splash.dart';

class InitScreen extends StatefulWidget {
  const InitScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _InitScreenState();
}

class _InitScreenState extends State<InitScreen> {
  int _stage = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  Widget build(BuildContext context) {
    return MiuixScaffold(
      body: StartupSplash(
        stage: _stage,
        totalStages: 3,
        status: switch (_stage) {
          0 => context.l10n.tr('正在准备阅读空间', en: 'Preparing your reading space'),
          1 => context.l10n.tr('正在载入你的偏好', en: 'Loading your preferences'),
          _ => context.l10n.tr(
            '正在恢复阅读进度',
            en: 'Restoring your reading progress',
          ),
        },
      ),
    );
  }

  Future<void> _init() async {
    try {
      await methods.init();
      if (!mounted) return;
      setState(() => _stage = 1);
      await initConfigs(context);
      if (!mounted) return;
      debugPrient("STATE : $loginStatus");
      if (!currentPassed()) {
        await firstPassed();
      }
      if (!mounted) return;
      setState(() => _stage = 2);
      await webDavSyncAuto(context);
      if (!mounted) return;
      final destination = currentAuthentication()
          ? const AuthScreen()
          : loginStatus == LoginStatus.notSet
          ? firstLoginScreen
          : const AppScreen();
      // Startup work decides when to leave; the decorative loop is never awaited.
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
          pageBuilder: (_, _, _) => destination,
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    } catch (e, st) {
      if (!mounted) return;
      debugPrient("$e\n$st");
      defaultToast(context, context.l10n.initFailedSetNetwork);
      Navigator.of(context).pushReplacement(
        MiuixPageRoute(
          builder: (BuildContext context) {
            return const NetworkSettingScreen();
          },
        ),
      );
    }
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      test();
    });
  }

  Future<void> test() async {
    if (await verifyAuthentication(context)) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MiuixPageRoute(
          builder: (BuildContext context) {
            return const AppScreen();
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(title: context.l10n.authTitle),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  squircleBackground(
                    color: c.primaryContainer,
                    cornerRadius: 16,
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Icon(
                        MiuixIcons.lock_outline_rounded,
                        size: 28,
                        color: c.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  MiuixButton(
                    primary: true,
                    onClick: test,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(MiuixIcons.fingerprint_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(context.l10n.authPrompt),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
