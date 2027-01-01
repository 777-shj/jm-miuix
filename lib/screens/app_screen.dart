import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:jmcomic3/basic/background_update.dart';
import 'package:jmcomic3/configs/daily_sign.dart';
import 'package:jmcomic3/configs/login.dart';
import 'package:jmcomic3/configs/versions.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/browser_screen.dart';
import 'package:jmcomic3/screens/comic_search_screen.dart';
import 'package:jmcomic3/screens/components/badge.dart';
import 'package:jmcomic3/screens/components/floating_search_bar.dart';
import 'package:jmcomic3/screens/components/jm_logo.dart';
import 'package:jmcomic3/screens/user_screen.dart';
import 'package:jmcomic3/screens/components/update_dialog.dart';

import 'components/comic_floating_search_bar.dart';

class AppScreen extends StatefulWidget {
  const AppScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> with WidgetsBindingObserver {
  final _searchBarController = FloatingSearchBarController();
  Timer? _dailySignTimer;

  List<AppScreenData> _screens(BuildContext context) {
    final l10n = context.l10n;
    return [
      AppScreenData(
        BrowserScreenWrapper(searchBarController: _searchBarController),
        l10n.navBrowse,
        const Icon(MiuixIcons.menu_book_outlined),
        const Icon(MiuixIcons.menu_book),
      ),
      AppScreenData(
        const UserScreen(),
        l10n.navLibrary,
        const VersionBadged(child: Icon(MiuixIcons.collections_bookmark_outlined)),
        const VersionBadged(child: Icon(MiuixIcons.collections_bookmark)),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    setBackgroundUpdateOpenListener(_onBackgroundUpdateOpenRequested);
    loginEvent.subscribe(_dailySignAccountChanged);
    _scheduleDailySignReset();
    Future.delayed(Duration.zero, () async {
      if (!mounted) return;
      final openedUpdate = await openBackgroundUpdateIfRequested(context);
      if (!mounted) return;
      if (!openedUpdate) versionPop(context);
      await checkDailySignStatus(context);
      if (!mounted) return;
      versionEvent.subscribe(_versionSub);
    });
  }

  void _onBackgroundUpdateOpenRequested() {
    if (!mounted) return;
    unawaited(openBackgroundUpdateIfRequested(context));
  }

  @override
  void dispose() {
    setBackgroundUpdateOpenListener(null);
    WidgetsBinding.instance.removeObserver(this);
    loginEvent.unsubscribe(_dailySignAccountChanged);
    _dailySignTimer?.cancel();
    versionEvent.unsubscribe(_versionSub);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _dailySignTimer?.cancel();
    if (state == AppLifecycleState.resumed) {
      unawaited(openBackgroundUpdateIfRequested(context));
      _refreshDailySign();
      _scheduleDailySignReset();
    }
  }

  void _dailySignAccountChanged(_) {
    refreshDailySignScope();
    // Login broadcasts can run while another widget is completing its build.
    scheduleMicrotask(_refreshDailySign);
  }

  void _refreshDailySign() {
    if (!mounted) return;
    refreshDailySignScope();
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) {
      unawaited(checkDailySignStatus(context));
    }
  }

  void _scheduleDailySignReset() {
    _dailySignTimer?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _dailySignTimer = Timer(tomorrow.difference(now), () {
      _refreshDailySign();
      if (mounted) _scheduleDailySignReset();
    });
  }

  _versionSub(_) {
    versionPop(context);
  }

  var _selectedIndex = 0;
  late final _pageController = PageController(initialPage: 0);

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = _screens(context);
    return ComicFloatingSearchBarScreen(
      onQuery: (value) {
        Navigator.of(context).push(
          MiuixPageRoute(
            builder: (_) {
              return ComicSearchScreen(initKeywords: value);
            },
          ),
        );
      },
      controller: _searchBarController,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useRail = constraints.maxWidth >= 840;
          return MiuixScaffold(
            body: Row(
              children: [
                if (useRail) _buildNavigationRail(context, screens),
                Expanded(
                  key: const ValueKey('app-pages'),
                  child: PageView(
                    physics: const NeverScrollableScrollPhysics(),
                    allowImplicitScrolling: false,
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    children: screens.map((e) => e.screen).toList(),
                  ),
                ),
              ],
            ),
            bottomBar: useRail
                ? null
                : _buildBottomNavigationBar(context, screens),
          );
        },
      ),
    );
  }

  Widget _buildNavigationRail(
    BuildContext context,
    List<AppScreenData> screens,
  ) {
    return MiuixNavigationRail(
      header: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: squircleBackground(
          color: MiuixTheme.colorsOf(context).surfaceContainer,
          cornerRadius: 12,
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: JmLogo(size: 28),
          ),
        ),
      ),
      items: screens
          .map(
            (screen) => MiuixNavigationRailItemData(
              icon: screen.icon,
              activeIcon: screen.activeIcon,
              label: screen.title,
            ),
          )
          .toList(),
      selectedIndex: _selectedIndex,
      onSelected: _onItemTapped,
    );
  }

  Widget _buildBottomNavigationBar(
    BuildContext context,
    List<AppScreenData> screens,
  ) {
    return MiuixFloatingNavigationBar(
      items: screens
          .map(
            (e) => MiuixNavigationBarItemData(
              icon: e.icon,
              activeIcon: e.activeIcon,
              label: e.title,
            ),
          )
          .toList(),
      selectedIndex: _selectedIndex,
      onSelected: _onItemTapped,
    );
  }
}

class AppScreenData {
  final Widget screen;
  final String title;
  final Widget icon;
  final Widget activeIcon;

  const AppScreenData(this.screen, this.title, this.icon, this.activeIcon);
}
