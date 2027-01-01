import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/comic_sort.dart';
import 'package:jmcomic3/basic/methods.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/screens/components/comic_pager.dart';
import 'package:jmcomic3/screens/components/content_builder.dart';
import 'package:jmcomic3/screens/components/floating_search_bar.dart';

import '../configs/categories_sort.dart';
import '../configs/login.dart';
import 'components/actions.dart';
import 'components/browser_bottom_sheet.dart';
import 'components/comic_floating_search_bar.dart';
import 'components/content_error.dart';
import 'components/content_loading.dart';
import 'week_screen.dart';

class BrowserScreenWrapper extends StatefulWidget {
  final FloatingSearchBarController searchBarController;

  const BrowserScreenWrapper({Key? key, required this.searchBarController})
    : super(key: key);

  @override
  State<StatefulWidget> createState() => _BrowserScreenWrapperState();
}

class _BrowserScreenWrapperState extends State<BrowserScreenWrapper> {
  @override
  void initState() {
    loginEvent.subscribe(_setState);
    super.initState();
  }

  @override
  void dispose() {
    loginEvent.unsubscribe(_setState);
    super.dispose();
  }

  void _setState(_) {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    switch (loginStatus) {
      case LoginStatus.loginSuccess:
      case LoginStatus.guest:
        return BrowserScreen(searchBarController: widget.searchBarController);
      case LoginStatus.loginField:
        return ContentError(
          error: context.l10n.pleaseLogin,
          stackTrace: StackTrace.current,
          onRefresh: () async {},
        );
      case LoginStatus.logging:
        return ContentLoading(label: context.l10n.loggingIn);
      case LoginStatus.notSet:
        return ContentError(
          error: context.l10n.pleaseLogin,
          stackTrace: StackTrace.current,
          onRefresh: () async {},
        );
    }
  }
}

class BrowserScreen extends StatefulWidget {
  final FloatingSearchBarController searchBarController;

  const BrowserScreen({Key? key, required this.searchBarController})
    : super(key: key);

  @override
  State<StatefulWidget> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late Future<CategoriesResponse> _future;
  late Key _key;
  String _slug = "";
  SortBy _sortBy = sortByDefault;

  Future<CategoriesResponse> _categories() async {
    final rsp = await methods.categories();
    blockStore = rsp.blocks;
    sortCategories(rsp.categories);
    return rsp;
  }

  @override
  void initState() {
    _future = _categories();
    _key = UniqueKey();
    super.initState();
    categoriesSortEvent.subscribe(_resort);
  }

  @override
  void dispose() {
    categoriesSortEvent.unsubscribe(_resort);
    super.dispose();
  }

  void _resort(_) {
    setState(() {
      _future = _categories();
      _key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final compact = MediaQuery.sizeOf(context).width < 840;
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(
        title: l10n.browse,
        actions: [
          MiuixIconButton(
            tooltip: l10n.weekMustSee,
            onClick: () {
              Navigator.push(
                context,
                MiuixPageRoute(builder: (context) => const WeekScreen()),
              );
            },
            icon: MiuixIcons.calendar_month_outlined,
          ),
          if (compact)
            MiuixIconButton(
              tooltip: l10n.tr('搜索', en: 'Search'),
              onClick: _openSearch,
              icon: MiuixIcons.search,
            ),
          const BrowserBottomSheetAction(),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!compact)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                    child: _buildSearchEntry(context),
                  ),
                Expanded(
                  child: ContentBuilder(
                    key: _key,
                    future: _future,
                    onRefresh: () async {
                      setState(() {
                        _future = _categories();
                        _key = UniqueKey();
                      });
                    },
                    successBuilder:
                        (
                          BuildContext context,
                          AsyncSnapshot<CategoriesResponse> snapshot,
                        ) {
                          final categories = snapshot.requireData.categories;
                          if (categories.isEmpty) {
                            _slug = "";
                            return Center(
                              child: Text(
                                l10n.tr(
                                  "暂无可用分类",
                                  en: "No categories available",
                                ),
                              ),
                            );
                          }
                          final slugExists = categories.any(
                            (element) => element.slug == _slug,
                          );
                          if (_slug.isEmpty || !slugExists) {
                            _slug = categories.first.slug;
                          }
                          return Column(
                            children: [
                              _buildCategoryFilters(context, categories),
                              Expanded(
                                child: ComicPager(
                                  key: Key("$_slug:$_sortBy"),
                                  onPage: (int page) async {
                                    final response = await methods.comics(
                                      _slug,
                                      _sortBy,
                                      page,
                                    );
                                    return InnerComicPage(
                                      total: response.total,
                                      list: response.content,
                                      pageSize:
                                          response.pageSize ??
                                          browseComicPageSize,
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSearch() async {
    searchHistories = await methods.lastSearchHistories(20);
    if (!mounted) return;
    widget.searchBarController.display(modifyInput: '');
  }

  Widget _buildSearchEntry(BuildContext context) {
    final miuix = MiuixTheme.of(context);
    final c = miuix.colors;
    final fill = miuix.isDark ? c.surfaceContainer : MiuixPalette.white;
    return MiuixPressable(
      borderRadius: 16,
      onTap: _openSearch,
      child: squircleBackground(
        color: fill,
        cornerRadius: 16,
        side: BorderSide(color: c.dividerLine.withValues(alpha: .85)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(
                MiuixIcons.search_rounded,
                size: 20,
                color: c.onBackgroundVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.tr(
                    '搜索漫画、作者或关键词',
                    en: 'Search comics, authors or keywords',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MiuixTextStyles.body2.copyWith(
                    color: c.onBackgroundVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(
    BuildContext context,
    List<Categories> categories,
  ) {
    final c = MiuixTheme.colorsOf(context);
    if (MediaQuery.sizeOf(context).width < 840) {
      // Compact phone bar: sleek horizontal tabs + sort switch on a single row.
      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            bottom: BorderSide(
              color: c.dividerLine.withValues(alpha: .55),
              width: .6,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _CompactCategoryTabs(
                categories: categories,
                selectedSlug: _slug,
                onTab: (index) =>
                    setState(() => _slug = categories[index].slug),
              ),
            ),
            if (MediaQuery.textScalerOf(context).scale(14) > 20)
              MiuixIconButton(
                tooltip:
                    '${context.l10n.chooseSort}: ${sortByName(context, _sortBy)}',
                onClick: () async {
                  final value = await chooseSortBy(context);
                  if (!mounted || value == null) return;
                  setState(() => _sortBy = value);
                },
                icon: MiuixIcons.sort,
              )
            else
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: buildOrderSwitch(context, _sortBy, (value) {
                  if (mounted) setState(() => _sortBy = value);
                }),
              ),
          ],
        ),
      );
    }
    // Expanded desktop bar: airy tonal category chips + sort button.
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final category in categories)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: MiuixChip(
                        label: category.name,
                        selected: category.slug == _slug,
                        onClick: () {
                          if (category.slug != _slug) {
                            setState(() => _slug = category.slug);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6, end: 16),
            child: MiuixIconButton(
              tooltip:
                  '${context.l10n.chooseSort}: ${sortByName(context, _sortBy)}',
              onClick: () async {
                final value = await chooseSortBy(context);
                if (!mounted || value == null) return;
                setState(() => _sortBy = value);
              },
              icon: MiuixIcons.sort_rounded,
              iconSize: 20,
              backgroundColor: c.secondaryContainer,
              color: c.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactCategoryTabs extends StatelessWidget {
  final List<Categories> categories;
  final String selectedSlug;
  final ValueChanged<int> onTab;

  const _CompactCategoryTabs({
    required this.categories,
    required this.selectedSlug,
    required this.onTab,
  });

  int get _selectedIndex {
    final index = categories.indexWhere(
      (category) => category.slug == selectedSlug,
    );
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    return MiuixTabRow(
      labels: categories.map((category) => category.name).toList(growable: false),
      selectedIndex: _selectedIndex,
      onSelected: onTab,
      height: 36,
      minWidth: 76,
      maxWidth: 140,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    );
  }
}
