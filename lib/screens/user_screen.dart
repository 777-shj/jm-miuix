import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/configs/login.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/screens/about_screen.dart';
import 'package:jmcomic3/screens/comments_screen.dart';
import 'package:jmcomic3/screens/components/avatar.dart';
import 'package:jmcomic3/screens/pro_oh_screen.dart';
import 'package:jmcomic3/screens/pro_screen.dart';
import 'package:jmcomic3/screens/components/recommend_links_panel.dart';
import 'package:jmcomic3/screens/settings_screen.dart';
import 'package:jmcomic3/screens/view_log_screen.dart';

import '../basic/platform.dart';
import '../configs/daily_sign.dart';
import '../configs/is_pro.dart';
import '../configs/theme.dart';
import 'components/badge.dart';
import 'downloads_screen.dart';
import 'favorites_screen.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<StatefulWidget> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    loginEvent.subscribe(_setState);
    proEvent.subscribe(_setState);
    dailySignEvent.subscribe(_setState);
    super.initState();
  }

  @override
  void dispose() {
    loginEvent.unsubscribe(_setState);
    proEvent.unsubscribe(_setState);
    dailySignEvent.unsubscribe(_setState);
    super.dispose();
  }

  void _setState(_) {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(
        title: context.l10n.profile,
        actions: MediaQuery.sizeOf(context).width < 600
            ? [
                _buildProIcon(),
                _buildSettingsIcon(),
                if (normalPlatform) _buildAboutIcon(),
              ]
            : const [],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            final spacing = constraints.maxWidth >= 600 ? 20.0 : 12.0;
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: EdgeInsets.all(spacing),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: _buildCard()),
                              SizedBox(width: spacing),
                              Expanded(flex: 6, child: _buildLibrary()),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildCard(),
                              SizedBox(height: spacing),
                              _buildLibrary(),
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

  Widget _buildLibrary() {
    if (MediaQuery.sizeOf(context).width < 600) {
      return _buildMobileLibrary();
    }
    final colors = MiuixTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            context.l10n.navLibrary,
            style: MiuixTextStyles.title4.copyWith(
              fontWeight: FontWeight.w500,
              color: colors.onSurface,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth >= 560;
            final width = twoColumns
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildFavorites(),
                _buildViewLog(),
                _buildDownloads(),
                _buildComments(),
              ].map((child) => SizedBox(width: width, child: child)).toList(),
            );
          },
        ),
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: RecommendLinksPanel(padding: EdgeInsets.zero),
        ),
      ],
    );
  }

  Widget _buildMobileLibrary() {
    final semantic = AppSemanticColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MiuixCard(
          key: const ValueKey('profile-library-card'),
          color: _cardColor,
          cornerRadius: 16,
          child: Column(
            children: [
              _buildMobileLibraryAction(
                icon: MiuixIcons.favorite,
                iconColor: semantic.favorite,
                title: context.l10n.favorites,
                onTap: _openFavorites,
              ),
              _buildMobileLibraryAction(
                icon: MiuixIcons.history,
                title: context.l10n.viewHistory,
                onTap: _openViewLog,
              ),
              _buildMobileLibraryAction(
                icon: MiuixIcons.download_outlined,
                title: context.l10n.downloadList,
                onTap: _openDownloads,
              ),
              _buildMobileLibraryAction(
                icon: MiuixIcons.chat_bubble_outline,
                title: context.l10n.comments,
                onTap: _openComments,
                last: true,
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: RecommendLinksPanel(padding: EdgeInsets.zero),
        ),
      ],
    );
  }

  Widget _buildMobileLibraryAction({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
    bool last = false,
  }) {
    final colors = MiuixTheme.of(context).colorScheme;
    final dividerColor = colors.outlineVariant.withValues(alpha: .2);
    return MiuixPressable(
      onTap: onTap,
      borderRadius: 0,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: last ? BorderSide.none : BorderSide(color: dividerColor),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? colors.onSurfaceVariant, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: MiuixTextStyles.title4.copyWith(
                  fontWeight: FontWeight.w400,
                  color: colors.onSurface,
                ),
              ),
            ),
            Icon(
              MiuixIcons.chevron_right,
              color: colors.onSurfaceVariant,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Color get _cardColor {
    final miuix = MiuixTheme.of(context);
    final scheme = miuix.colorScheme;
    return miuix.isDark
        ? scheme.surfaceContainerLow
        : scheme.surfaceContainerLowest;
  }

  Widget _buildAccountPrompt({
    required IconData icon,
    required String title,
    required Widget action,
    String? subtitle,
  }) {
    final colors = MiuixTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: MiuixTextStyles.title4.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: MiuixTextStyles.body2.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        action,
      ],
    );
  }

  Widget _buildCard() {
    late Widget child;
    switch (loginStatus) {
      case LoginStatus.notSet:
        child = _buildAccountPrompt(
          icon: MiuixIcons.account_circle_outlined,
          title: context.l10n.account,
          action: _buildLoginButton(context.l10n.loginRegister),
        );
        break;
      case LoginStatus.logging:
        child = _buildLoginLoading();
        break;
      case LoginStatus.loginSuccess:
        child = _buildSelfInfoCard();
        break;
      case LoginStatus.guest:
        child = _buildGuestCard();
        break;
      case LoginStatus.loginField:
        child = _buildAccountPrompt(
          icon: MiuixIcons.error_outline,
          title: context.l10n.loginFailed,
          action: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildLoginButton(context.l10n.login),
              _buildLoginErrorButton(),
            ],
          ),
        );
        break;
    }
    return MiuixCard(
      key: const ValueKey('profile-account-card'),
      color: _cardColor,
      cornerRadius: 16,
      insideMargin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          child,
          if (MediaQuery.sizeOf(context).width >= 600) ...[
            const SizedBox(height: 12),
            Center(child: _buildUtilityGroup()),
          ],
        ],
      ),
    );
  }

  Widget _buildLoginButton(String title) {
    return MiuixButton(
      primary: true,
      minWidth: 48,
      minHeight: 48,
      onClick: () async {
        await loginDialog(context);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(MiuixIcons.login, size: 18),
          const SizedBox(width: 8),
          Flexible(child: Text(title, textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  Widget _buildLoginLoading() {
    final colors = MiuixTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          const MiuixCircularProgress(size: 28, strokeWidth: 2.5),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              context.l10n.loggingIn,
              style: MiuixTextStyles.body1.copyWith(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginErrorButton() {
    return MiuixButton(
      minWidth: 48,
      minHeight: 48,
      onClick: () async {
        await showMiuixDialog<void>(
          context: context,
          title: context.l10n.loginFailed,
          content: Text(
            loginMessage,
            style: MiuixTextStyles.body1.copyWith(
              color: MiuixTheme.of(context).colorScheme.onSurface,
            ),
          ),
          actionsBuilder: (dialogContext) => [
            MiuixButton(
              primary: true,
              label: context.l10n.confirm,
              onClick: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(MiuixIcons.error_outline, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(context.l10n.viewError, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  Widget _buildSelfInfoCard() {
    final colors = MiuixTheme.of(context).colorScheme;
    final accent = colors.primary;
    final message = selfInfo.message.trim();
    final nickname = selfInfo.fname.trim();
    final email = selfInfo.email.trim();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final signAtRight = constraints.maxWidth / textScale >= 300;
            final stackedIdentity = constraints.maxWidth / textScale < 200;
            final accountName = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      selfInfo.username,
                      style: MiuixTextStyles.title4.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colors.onSurface,
                      ),
                    ),
                    _buildIdentityBadge(
                      'Lv.${selfInfo.level}',
                      foreground: accent,
                      background: accent.withValues(alpha: .12),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'UID ${selfInfo.uid}',
                      style: MiuixTextStyles.footnote1.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (selfInfo.levelName.trim().isNotEmpty)
                      _buildIdentityBadge(
                        selfInfo.levelName,
                        foreground: colors.onTertiaryContainer,
                        background: colors.tertiaryContainer,
                      ),
                  ],
                ),
              ],
            );
            final identity = stackedIdentity
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Avatar(selfInfo.photo, size: 50),
                      const SizedBox(height: 8),
                      accountName,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Avatar(selfInfo.photo, size: 50),
                      const SizedBox(width: 10),
                      Expanded(child: accountName),
                    ],
                  );
            return signAtRight
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: identity),
                      const SizedBox(width: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 106),
                        child: _buildDailySign(),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      identity,
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: _buildDailySign(),
                      ),
                    ],
                  );
          },
        ),
        _buildProfileDivider(),
        LayoutBuilder(
          builder: (context, constraints) {
            // Keep large accessibility text readable instead of shrinking the
            // account's numbers to fit three narrow columns.
            final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final horizontal = constraints.maxWidth / textScale >= 260;
            final stats = [
              _buildProfileStat(
                label: context.l10n.experience,
                value: '${_formatExpPercent(selfInfo.expPercent)}%',
                progress: _experienceProgress,
                accent: accent,
              ),
              _buildProfileStat(
                label: context.l10n.coin,
                value: '${selfInfo.coin}',
              ),
              _buildProfileStat(
                label: context.l10n.badges,
                value: '${selfInfo.badges.length}',
              ),
            ];
            if (!horizontal) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < stats.length; index++) ...[
                    if (index != 0) const SizedBox(height: 14),
                    stats[index],
                  ],
                ],
              );
            }
            return Row(
              key: const ValueKey('profile-statistics-row'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var index = 0; index < stats.length; index++) ...[
                  if (index != 0)
                    Container(
                      width: 1,
                      height: 36,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: colors.outlineVariant.withValues(alpha: .22),
                    ),
                  Expanded(child: stats[index]),
                ],
              ],
            );
          },
        ),
        _buildProfileDivider(),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final inline = constraints.maxWidth / textScale >= 315;
            final emailDetail = _buildProfileDetail(context.l10n.email, email);
            final genderDetail = _buildProfileDetail(
              context.l10n.gender,
              _formatGender(selfInfo.gender),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (inline)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (email.isNotEmpty) ...[
                        Expanded(flex: 3, child: emailDetail),
                        const SizedBox(width: 14),
                      ],
                      Expanded(flex: 2, child: genderDetail),
                    ],
                  )
                else ...[
                  if (email.isNotEmpty) ...[
                    emailDetail,
                    const SizedBox(height: 8),
                  ],
                  genderDetail,
                ],
                if (nickname.isNotEmpty && nickname != selfInfo.username) ...[
                  const SizedBox(height: 8),
                  _buildProfileDetail(context.l10n.nickname, nickname),
                ],
                if (message.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildProfileDetail(context.l10n.signature, message),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildIdentityBadge(
    String value, {
    required Color foreground,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        value,
        style: MiuixTextStyles.footnote2.copyWith(
          color: foreground,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildDailySign() {
    final colors = MiuixTheme.of(context).colorScheme;
    final semantic = AppSemanticColors.of(context);
    final signed = dailySignStatus == DailySignStatus.signed;
    final checking = dailySignStatus == DailySignStatus.checking;
    final error = dailySignStatus == DailySignStatus.error;
    final statusColor = signed
        ? semantic.success
        : error
        ? colors.error
        : colors.onSurfaceVariant;
    final label = signed
        ? dailySignStatusLabel(context)
        : checking
        ? context.l10n.signing
        : context.l10n.manualSign;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: !(checking || signed),
          child: MiuixButton(
            key: const ValueKey('profile-daily-sign'),
            onClick: checking || signed
                ? null
                : () async {
                    await checkDailySignStatus(context, toast: true);
                  },
            minWidth: 48,
            minHeight: 48,
            cornerRadius: 10,
            insideMargin: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 9,
            ),
            backgroundColor: colors.onSurface.withValues(alpha: .05),
            foregroundColor: statusColor,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  signed
                      ? MiuixIcons.check
                      : checking
                      ? MiuixIcons.sync
                      : MiuixIcons.event_available_outlined,
                  size: 17,
                ),
                const SizedBox(width: 5),
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
          ),
        ),
        if (!signed) ...[
          const SizedBox(height: 4),
          Text(
            dailySignStatusLabel(context),
            textAlign: TextAlign.center,
            style: MiuixTextStyles.footnote2.copyWith(color: statusColor),
          ),
        ],
      ],
    );
  }

  Widget _buildProfileDivider() {
    final colors = MiuixTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: MiuixDivider(
        color: colors.outlineVariant.withValues(alpha: .22),
      ),
    );
  }

  double get _experienceProgress {
    final raw = selfInfo.expPercent;
    final normalized = raw <= 1 ? raw : raw / 100;
    return normalized.isNaN ? 0 : normalized.clamp(0.0, 1.0).toDouble();
  }

  Widget _buildProfileStat({
    required String label,
    required String value,
    double? progress,
    Color? accent,
  }) {
    final colors = MiuixTheme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: MiuixTextStyles.footnote1.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          textAlign: TextAlign.center,
          style: MiuixTextStyles.title4.copyWith(
            fontWeight: FontWeight.w500,
            color: colors.onSurface,
          ),
        ),
        if (progress != null) ...[
          const SizedBox(height: 8),
          MiuixLinearProgress(
            value: progress,
            height: 3,
            color: accent,
            backgroundColor: colors.onSurface.withValues(alpha: .12),
          ),
        ],
      ],
    );
  }

  Widget _buildProfileDetail(String label, String value) {
    final colors = MiuixTheme.of(context).colorScheme;
    final style = MiuixTextStyles.footnote1.copyWith(
      color: colors.onSurfaceVariant,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelPainter = TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final labelWidth = labelPainter.width.ceilToDouble();
        labelPainter.dispose();
        if (labelWidth + 8 + MediaQuery.textScalerOf(context).scale(32) >
            constraints.maxWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: style),
              const SizedBox(height: 3),
              Text(value, style: style.copyWith(color: colors.onSurface)),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(label, style: style),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(value, style: style.copyWith(color: colors.onSurface)),
            ),
          ],
        );
      },
    );
  }

  String _formatGender(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      return "-";
    }
    if (value == "m" || value == "male" || value == "1") {
      return context.l10n.male;
    }
    if (value == "f" || value == "female" || value == "2") {
      return context.l10n.female;
    }
    return value;
  }

  String _formatExpPercent(double value) {
    final normalized = value <= 1 ? value * 100 : value;
    final safe = normalized.isNaN ? 0.0 : normalized.clamp(0, 100).toDouble();
    if (safe >= 10) {
      return safe.toStringAsFixed(0);
    }
    return safe.toStringAsFixed(1);
  }

  Widget _buildGuestCard() {
    return _buildAccountPrompt(
      icon: MiuixIcons.explore_outlined,
      title: context.l10n.guestMode,
      subtitle: context.l10n.guestModeSubtitle,
      action: _buildLoginButton(context.l10n.login),
    );
  }

  Widget _buildLibraryAction({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final colors = MiuixTheme.of(context).colorScheme;
    return MiuixCard(
      color: _cardColor,
      cornerRadius: 14,
      onClick: onTap,
      showIndication: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(icon, color: colors.primary, size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: MiuixTextStyles.title4.copyWith(
                  fontWeight: FontWeight.w400,
                  color: colors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              MiuixIcons.chevron_right,
              color: colors.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavorites() {
    return _buildLibraryAction(
      icon: MiuixIcons.favorite_border,
      title: context.l10n.favorites,
      onTap: _openFavorites,
    );
  }

  Widget _buildViewLog() {
    return _buildLibraryAction(
      icon: MiuixIcons.history,
      title: context.l10n.viewHistory,
      onTap: _openViewLog,
    );
  }

  Widget _buildDownloads() {
    return _buildLibraryAction(
      icon: MiuixIcons.download_outlined,
      title: context.l10n.downloadList,
      onTap: _openDownloads,
    );
  }

  Widget _buildComments() {
    return _buildLibraryAction(
      icon: MiuixIcons.chat_bubble_outline,
      title: context.l10n.comments,
      onTap: _openComments,
    );
  }

  Future<void> _openFavorites() async {
    if (!await ensureJwtAccess(
          context,
          feature: context.l10n.featureFavoritesFolder,
        ) ||
        !mounted) {
      return;
    }
    await Navigator.of(context).push(
      MiuixPageRoute(
        builder: (BuildContext context) {
          return const FavoritesScreen();
        },
      ),
    );
  }

  void _openViewLog() {
    Navigator.of(context).push(
      MiuixPageRoute(
        builder: (BuildContext context) {
          return const ViewLogScreen();
        },
      ),
    );
  }

  void _openDownloads() {
    Navigator.of(context).push(
      MiuixPageRoute(
        builder: (BuildContext context) {
          return const DownloadsScreen();
        },
      ),
    );
  }

  void _openComments() {
    Navigator.of(context).push(
      MiuixPageRoute(
        builder: (BuildContext context) {
          return const CommentsScreen();
        },
      ),
    );
  }

  Widget _buildSettingsIcon() {
    return MiuixIconButton(
      tooltip: context.l10n.settings,
      icon: MiuixIcons.settings_outlined,
      size: 48,
      onClick: () async {
        Navigator.of(context).push(
          MiuixPageRoute(
            builder: (BuildContext context) {
              return const SettingsScreen();
            },
          ),
        );
      },
    );
  }

  Widget _buildProIcon() {
    return MiuixIconButton(
      tooltip: context.l10n.tr('发电中心', en: 'Support center'),
      icon: hasProAccess
          ? MiuixIcons.offline_bolt
          : MiuixIcons.offline_bolt_outlined,
      size: 48,
      onClick: () => Navigator.of(context).push(
        MiuixPageRoute(
          builder: (_) =>
              normalPlatform ? const ProScreen() : const ProOhScreen(),
        ),
      ),
    );
  }

  Widget _buildUtilityGroup() {
    final colors = MiuixTheme.of(context).colorScheme;
    final items = <Widget>[
      _buildProIcon(),
      _buildSettingsIcon(),
      if (normalPlatform) _buildAboutIcon(),
    ];
    return MiuixCard(
      key: const ValueKey('profile-utility-group'),
      color: colors.surfaceContainerLow,
      cornerRadius: 14,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0)
              Container(
                width: 1,
                height: 22,
                color: colors.outlineVariant,
              ),
            items[index],
          ],
        ],
      ),
    );
  }

  Widget _buildAboutIcon() {
    final colors = MiuixTheme.of(context).colorScheme;
    return MiuixIconButton(
      tooltip: context.l10n.tr('关于 / 更新', en: 'About / Update'),
      size: 48,
      onClick: () async {
        Navigator.of(context).push(
          MiuixPageRoute(
            builder: (BuildContext context) {
              return const AboutScreen();
            },
          ),
        );
      },
      child: VersionBadged(
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Icon(
            MiuixIcons.info_outlined,
            color: colors.onSurface,
            size: 24,
          ),
        ),
      ),
    );
  }
}
