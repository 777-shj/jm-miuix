import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/comic_sort.dart';
import 'package:jmcomic3/basic/entities.dart';

Widget buildOrderSwitch(
  BuildContext context,
  SortBy value,
  ValueChanged<SortBy> valueChanged,
) {
  final scheme = MiuixTheme.of(context).colorScheme;
  return MiuixPressable(
    borderRadius: 8,
    onTap: () async {
      final target = await chooseSortBy(context);
      if (target != null) {
        valueChanged(target);
      }
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(MiuixIcons.sort, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            sortByName(context, value),
            style: MiuixTextStyles.footnote1.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
