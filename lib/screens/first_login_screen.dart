import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/basic/app_links.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import '../configs/versions.dart';
import '../configs/is_pro.dart';
import '../configs/login.dart';
import 'components/network_api_host_setting.dart';
import 'components/network_cdn_host_setting.dart';
import 'app_screen.dart';
import 'components/login_agreement.dart';
import 'components/login_form.dart';
import 'components/recommend_links_panel.dart';

const firstLoginScreen = FirstLoginScreen();

class FirstLoginScreen extends StatefulWidget {
  const FirstLoginScreen({super.key});

  @override
  State<FirstLoginScreen> createState() => _FirstLoginScreenState();
}

class _FirstLoginScreenState extends State<FirstLoginScreen> {
  bool _busy = false;
  int _onClickVersion = 0;

  void _versionAction() {
    if (++_onClickVersion >= 7) {
      openUrl(
        String.fromCharCodes(
          base64Decode('aHR0cHM6Ly9qbWNvbWljMS5yb2Nrcy9zaWdudXA='),
        ),
      );
    }
  }

  void _openApp() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MiuixPageRoute(builder: (_) => const AppScreen()),
    );
  }

  Future<String?> _login(String username, String password) async {
    await login(username, password, context);
    if (!mounted) return null;
    if (loginStatus != LoginStatus.loginSuccess) {
      return loginMessage.isEmpty ? context.l10n.loginFailed : loginMessage;
    }
    await reloadIsPro();
    _openApp();
    return null;
  }

  Future<void> _continueAsGuest() async {
    await enterGuestMode();
    await reloadIsPro();
    _openApp();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final miuix = MiuixTheme.of(context);
    final c = miuix.colors;
    final cardSurface = miuix.isDark
        ? c.surfaceContainer
        : MiuixPalette.white;
    final appIcon = squircleBackground(
      color: cardSurface,
      cornerRadius: 20,
      side: BorderSide(color: c.dividerLine.withValues(alpha: .8)),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Image.asset(
          'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
          key: const ValueKey('login-app-icon'),
          width: 72,
          height: 72,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
    return MiuixScaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 32 : 24,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Align(
                  alignment: const Alignment(0, -0.16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      key: const ValueKey('login-page-content'),
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: appIcon),
                        const SizedBox(height: 18),
                        Text(
                          l10n.tr('登录 JMComic3', en: 'Sign in to JMComic3'),
                          textAlign: TextAlign.center,
                          style: MiuixTextStyles.title2.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 24),
                        LoginForm(
                          onLogin: _login,
                          onGuest: _continueAsGuest,
                          onBusyChanged: (value) =>
                              setState(() => _busy = value),
                          agreement: const LoginAgreementHint(
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 24),
                        MiuixCard(
                          key: const PageStorageKey('login-connections'),
                          insideMargin: EdgeInsets.zero,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  14,
                                  16,
                                  10,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      MiuixIcons.alt_route_rounded,
                                      size: 22,
                                      color: c.onBackgroundVariant,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            l10n.tr(
                                              '连接设置',
                                              en: 'Connection settings',
                                            ),
                                            style: MiuixTextStyles.body1
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            l10n.tr(
                                              '设置 API 和图片线路',
                                              en: 'Choose API and image routes',
                                            ),
                                            style: MiuixTextStyles.footnote1
                                                .copyWith(
                                                  color:
                                                      c.onBackgroundVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const MiuixDivider(),
                              ExcludeFocus(
                                excluding: _busy,
                                child: IgnorePointer(
                                  ignoring: _busy,
                                  child: apiHostSetting(),
                                ),
                              ),
                              const MiuixDivider(),
                              ExcludeFocus(
                                excluding: _busy,
                                child: IgnorePointer(
                                  ignoring: _busy,
                                  child: cdnHostSetting(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const RecommendLinksPanel(),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.center,
                          child: MiuixTextButton(
                            onClick: _busy ? null : _versionAction,
                            child: Text(
                              currentVersion(),
                              style: MiuixTextStyles.footnote2.copyWith(
                                color: c.onBackgroundVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
