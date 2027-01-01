import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/feedback.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/screens/components/comic_pager.dart';
import 'package:jmcomic3/screens/components/content_builder.dart';

import '../basic/methods.dart';

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  late Future<WeekData> _weekData;
  final ValueNotifier<String?> _categoryNotifier = ValueNotifier<String?>(null);

  List<WeekCategory> _categories = const [];
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _weekData = methods.week(0);
  }

  @override
  void dispose() {
    _categoryNotifier.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _weekData = methods.week(0);
      _categories = const [];
      _categoryId = null;
      _categoryNotifier.value = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(
        title: context.l10n.weekMustSee,
        actions: [
          if (_categories.isNotEmpty && _categoryId != null)
            _buildCategorySelector(context),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: ContentBuilder<WeekData>(
            future: _weekData,
            onRefresh: _refresh,
            successBuilder: (context, data) {
              final weekData = data.requireData;
              final selectedCategoryId = _resolveCategoryId(
                weekData.categories,
                _categoryId,
              );
              if (!_sameCategories(_categories, weekData.categories) ||
                  _categoryId != selectedCategoryId) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) {
                    return;
                  }
                  _syncAppBarState(weekData.categories, selectedCategoryId);
                });
              }
              return WeekContent(
                key: ValueKey(
                  'week_content_${weekData.categories.length}_${weekData.types.length}',
                ),
                data: weekData,
                initialCategoryId: selectedCategoryId,
                categoryNotifier: _categoryNotifier,
                onCategoryChanged: (value) {
                  _syncAppBarState(weekData.categories, value);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(BuildContext context) {
    final selectedCategoryId = _resolveCategoryId(_categories, _categoryId);
    if (selectedCategoryId == null) {
      return const SizedBox.shrink();
    }
    final selectedCategory = _categories.firstWhere(
      (category) => category.id == selectedCategoryId,
      orElse: () => _categories.first,
    );
    final textStyle = _categorySelectorTextStyle(context);
    final selectorWidth = _calcCategorySelectorWidth(context, textStyle);
    final c = MiuixTheme.colorsOf(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Center(
        child: MiuixPressable(
          borderRadius: 12,
          onTap: () => _chooseCategory(selectedCategoryId),
          child: squircleBackground(
            color: c.surfaceContainerHigh.withValues(alpha: .7),
            cornerRadius: 12,
            child: SizedBox(
              width: selectorWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          selectedCategory.time,
                          maxLines: 1,
                          style: textStyle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      MiuixIcons.keyboard_arrow_down,
                      size: 18,
                      color: c.onBackgroundVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _chooseCategory(String selectedCategoryId) async {
    final value = await showMiuixListPopup<String>(
      context: context,
      items: [
        for (final category in _categories)
          MiuixPopupItem<String>(
            label: category.time,
            value: category.id,
            selected: category.id == selectedCategoryId,
          ),
      ],
      maxWidth: 320,
    );
    if (!mounted || value == null || value == _categoryId) {
      return;
    }
    setState(() {
      _categoryId = value;
      _categoryNotifier.value = value;
    });
  }

  TextStyle _categorySelectorTextStyle(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return MiuixTextStyles.body2.copyWith(
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
      height: 1.1,
      color: c.onSurface,
    );
  }

  double _calcCategorySelectorWidth(BuildContext context, TextStyle textStyle) {
    final textDirection = Directionality.of(context);
    var longestWidth = 0.0;
    for (final category in _categories) {
      final painter = TextPainter(
        text: TextSpan(text: category.time, style: textStyle),
        maxLines: 1,
        textDirection: textDirection,
      )..layout();
      longestWidth = math.max(longestWidth, painter.width);
    }
    // 文字宽度 + 左右内边距 + 下拉图标空间。
    final preferredWidth = longestWidth + 46;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = screenWidth * .52;
    return preferredWidth.clamp(126.0, maxWidth).toDouble();
  }

  void _syncAppBarState(List<WeekCategory> categories, String? selectedId) {
    final nextId = _resolveCategoryId(categories, selectedId);
    if (categories.isEmpty || nextId == null) {
      if (_categories.isEmpty && _categoryId == null) {
        return;
      }
      setState(() {
        _categories = const [];
        _categoryId = null;
        _categoryNotifier.value = null;
      });
      return;
    }

    final changed =
        !_sameCategories(_categories, categories) || _categoryId != nextId;
    if (changed) {
      setState(() {
        _categories = List<WeekCategory>.unmodifiable(categories);
        _categoryId = nextId;
      });
    }
    if (_categoryNotifier.value != nextId) {
      _categoryNotifier.value = nextId;
    }
  }

  static String? _resolveCategoryId(
    List<WeekCategory> categories,
    String? candidate,
  ) {
    if (categories.isEmpty) {
      return null;
    }
    if (candidate != null &&
        categories.any((element) => element.id == candidate)) {
      return candidate;
    }
    return categories.first.id;
  }

  static bool _sameCategories(List<WeekCategory> a, List<WeekCategory> b) {
    if (identical(a, b)) {
      return true;
    }
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].time != b[i].time) {
        return false;
      }
    }
    return true;
  }
}

class WeekContent extends StatefulWidget {
  final WeekData data;
  final String? initialCategoryId;
  final ValueNotifier<String?> categoryNotifier;
  final ValueChanged<String> onCategoryChanged;

  const WeekContent({
    super.key,
    required this.data,
    required this.initialCategoryId,
    required this.categoryNotifier,
    required this.onCategoryChanged,
  });

  @override
  State<WeekContent> createState() => _WeekContentState();
}

class _WeekContentState extends State<WeekContent> {
  late List<WeekType> _displayTypes;
  late String _categoryId;
  late String _typeId;

  @override
  void initState() {
    super.initState();
    _displayTypes = _buildDisplayTypes(widget.data.types);
    _categoryId = _resolveInitialCategoryId();
    _typeId = _displayTypes.isNotEmpty ? _displayTypes.first.id : '';
    widget.categoryNotifier.addListener(_onCategoryChangedFromAppBar);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _categoryId.isEmpty) {
        return;
      }
      widget.onCategoryChanged(_categoryId);
    });
  }

  @override
  void didUpdateWidget(covariant WeekContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_needsRebuildTypes(oldWidget.data.types, widget.data.types)) {
      _displayTypes = _buildDisplayTypes(widget.data.types);
      final keepType = _typeId;
      _typeId =
          _displayTypes.isNotEmpty &&
              _displayTypes.any((element) => element.id == keepType)
          ? keepType
          : (_displayTypes.isNotEmpty ? _displayTypes.first.id : '');
    }
    final resolvedCategoryId = _resolveInitialCategoryId();
    if (resolvedCategoryId != _categoryId) {
      _categoryId = resolvedCategoryId;
      if (_categoryId.isNotEmpty) {
        widget.onCategoryChanged(_categoryId);
      }
    }
  }

  @override
  void dispose() {
    widget.categoryNotifier.removeListener(_onCategoryChangedFromAppBar);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.categories.isEmpty || _displayTypes.isEmpty) {
      return Center(child: Text(context.l10n.noContentAvailable));
    }
    final selectedTypeIndex = _displayTypes.indexWhere(
      (element) => element.id == _typeId,
    );
    return Column(
      children: [
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: MiuixTabRow(
            labels: _displayTypes
                .map((e) => e.title)
                .toList(growable: false),
            selectedIndex: selectedTypeIndex < 0 ? 0 : selectedTypeIndex,
            onSelected: (index) {
              final nextTypeId = _displayTypes[index].id;
              if (nextTypeId == _typeId) {
                return;
              }
              setState(() {
                _typeId = nextTypeId;
              });
            },
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ComicPager(
            key: ValueKey('week_filter_${_categoryId}_$_typeId'),
            onPage: _onPage,
            appendList: widget.data.categories.length > 1
                ? [_buildNextCard()]
                : null,
          ),
        ),
      ],
    );
  }

  Future<InnerComicPage> _onPage(int page) async {
    // 分页缓存统一交给 ComicPager 管理；重复缓存会让分页器的强制刷新再次返回旧结果。
    final response = await methods.weekFilter(_categoryId, _typeId, page);
    return InnerComicPage(total: response.total, list: response.list);
  }

  Widget _buildNextCard() {
    final c = MiuixTheme.colorsOf(context);
    return MiuixPressable(
      borderRadius: 16,
      onTap: _switchToNextCategory,
      child: squircleSurface(
        color: c.surfaceContainer,
        cornerRadius: 16,
        side: BorderSide(color: c.dividerLine.withValues(alpha: .7)),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  MiuixIcons.arrow_forward_rounded,
                  size: 24,
                  color: c.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.nextIssue,
                  textAlign: TextAlign.center,
                  style: MiuixTextStyles.footnote1.copyWith(
                    color: c.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _switchToNextCategory() {
    final currentIndex = widget.data.categories.indexWhere(
      (item) => item.id == _categoryId,
    );
    if (currentIndex < 0 || currentIndex + 1 >= widget.data.categories.length) {
      defaultToast(context, context.l10n.noMoreIssue);
      return;
    }
    final nextId = widget.data.categories[currentIndex + 1].id;
    setState(() {
      _categoryId = nextId;
    });
    widget.categoryNotifier.value = nextId;
    widget.onCategoryChanged(nextId);
    defaultToast(context, context.l10n.switchedToNextIssue);
  }

  void _onCategoryChangedFromAppBar() {
    final value = widget.categoryNotifier.value;
    if (value == null || value == _categoryId) {
      return;
    }
    final exists = widget.data.categories.any((element) => element.id == value);
    if (!exists) {
      return;
    }
    setState(() {
      _categoryId = value;
    });
  }

  String _resolveInitialCategoryId() {
    final fallback = widget.data.categories.isNotEmpty
        ? widget.data.categories.first.id
        : '';
    final candidate = widget.initialCategoryId;
    if (candidate == null || candidate.isEmpty) {
      return fallback;
    }
    return widget.data.categories.any((element) => element.id == candidate)
        ? candidate
        : fallback;
  }

  List<WeekType> _buildDisplayTypes(List<WeekType> types) {
    // The source retired this category, but older cached responses can retain it.
    return types.reversed
        .where((type) => type.id.trim().toLowerCase() != 'hanman')
        .toList(growable: false);
  }

  bool _needsRebuildTypes(List<WeekType> oldTypes, List<WeekType> newTypes) {
    if (oldTypes.length != newTypes.length) {
      return true;
    }
    for (var i = 0; i < oldTypes.length; i++) {
      if (oldTypes[i].id != newTypes[i].id ||
          oldTypes[i].title != newTypes[i].title) {
        return true;
      }
    }
    return false;
  }
}
