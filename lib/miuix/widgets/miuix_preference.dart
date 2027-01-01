// Miuix preference family — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/widgets.dart';

import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';
import 'miuix_selection.dart';
import 'miuix_input.dart';
import 'miuix_surface.dart';

class MiuixArrowPreference extends StatelessWidget {
  const MiuixArrowPreference({
    super.key,
    required this.title,
    this.summary,
    this.titleColor,
    this.summaryColor,
    this.startAction,
    this.endActions,
    this.bottomAction,
    this.insideMargin = const EdgeInsets.all(16),
    this.onClick,
    this.enabled = true,
    this.showArrow = true,
    this.minHeight = 56,
  });

  final String title;
  final String? summary;
  final Color? titleColor;
  final Color? summaryColor;
  final Widget? startAction;
  final Widget? endActions;
  final Widget? bottomAction;
  final EdgeInsetsGeometry insideMargin;
  final VoidCallback? onClick;
  final bool enabled;
  final bool showArrow;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    Widget? end;
    if (endActions != null || showArrow) {
      end = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?endActions,
          if (showArrow) ...[
            if (endActions != null) const SizedBox(width: 4),
            Icon(
              const IconData(0xe5cc, fontFamily: 'MaterialIcons'),
              size: 20,
              color: enabled
                  ? c.onSurfaceVariantActions
                  : c.disabledOnSecondaryVariant,
            ),
          ],
        ],
      );
    }
    return MiuixBasicComponent(
      title: title,
      summary: summary,
      titleColor: titleColor,
      summaryColor: summaryColor,
      startAction: startAction,
      endActions: end,
      bottomAction: bottomAction,
      insideMargin: insideMargin,
      onClick: onClick,
      enabled: enabled,
      minHeight: minHeight,
    );
  }
}

class MiuixSwitchPreference extends StatelessWidget {
  const MiuixSwitchPreference({
    super.key,
    required this.title,
    required this.checked,
    required this.onCheckedChange,
    this.summary,
    this.titleColor,
    this.summaryColor,
    this.startAction,
    this.endActions,
    this.bottomAction,
    this.insideMargin = const EdgeInsets.all(16),
    this.enabled = true,
  });

  final String title;
  final String? summary;
  final Color? titleColor;
  final Color? summaryColor;
  final bool checked;
  final ValueChanged<bool>? onCheckedChange;
  final Widget? startAction;
  final Widget? endActions;
  final Widget? bottomAction;
  final EdgeInsetsGeometry insideMargin;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return MiuixBasicComponent(
      title: title,
      summary: summary,
      titleColor: titleColor,
      summaryColor: summaryColor,
      startAction: startAction,
      endActions: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (endActions != null) ...[endActions!, const SizedBox(width: 8)],
          MiuixSwitch(
            value: checked,
            onChanged: onCheckedChange,
            enabled: enabled,
          ),
        ],
      ),
      bottomAction: bottomAction,
      insideMargin: insideMargin,
      enabled: enabled,
    );
  }
}

class MiuixCheckboxPreference extends StatelessWidget {
  const MiuixCheckboxPreference({
    super.key,
    required this.title,
    required this.checked,
    required this.onCheckedChange,
    this.summary,
    this.insideMargin = const EdgeInsets.all(16),
    this.enabled = true,
    this.tristate = false,
    this.checkboxLocation = MiuixCheckboxLocation.start,
  });

  final String title;
  final String? summary;
  final bool? checked;
  final ValueChanged<bool?>? onCheckedChange;
  final EdgeInsetsGeometry insideMargin;
  final bool enabled;
  final bool tristate;
  final MiuixCheckboxLocation checkboxLocation;

  @override
  Widget build(BuildContext context) {
    final checkbox = MiuixCheckbox(
      value: checked,
      onChanged: onCheckedChange,
      enabled: enabled,
      tristate: tristate,
    );
    return MiuixBasicComponent(
      title: title,
      summary: summary,
      insideMargin: insideMargin,
      enabled: enabled,
      startAction: checkboxLocation == MiuixCheckboxLocation.start ? checkbox : null,
      endActions: checkboxLocation == MiuixCheckboxLocation.end ? checkbox : null,
      onClick: () {
        if (!enabled || onCheckedChange == null) return;
        if (tristate) {
          onCheckedChange!(checked == null ? true : (checked! ? false : null));
        } else {
          onCheckedChange!(!(checked ?? false));
        }
      },
    );
  }
}

enum MiuixCheckboxLocation { start, end }

class MiuixRadioButtonPreference extends StatelessWidget {
  const MiuixRadioButtonPreference({
    super.key,
    required this.title,
    required this.selected,
    required this.onClick,
    this.summary,
    this.insideMargin = const EdgeInsets.all(16),
    this.enabled = true,
  });

  final String title;
  final String? summary;
  final bool selected;
  final VoidCallback? onClick;
  final EdgeInsetsGeometry insideMargin;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return MiuixBasicComponent(
      title: title,
      summary: summary,
      titleColor: selected && enabled ? c.primary : null,
      summaryColor: selected && enabled ? c.primary : null,
      insideMargin: insideMargin,
      enabled: enabled,
      startAction: MiuixRadioButton(
        selected: selected,
        onClick: onClick,
        enabled: enabled,
      ),
      onClick: onClick,
    );
  }
}

class MiuixSliderPreference extends StatelessWidget {
  const MiuixSliderPreference({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.summary,
    this.valueText,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.insideMargin = const EdgeInsets.fromLTRB(16, 12, 16, 8),
    this.enabled = true,
  });

  final String title;
  final String? summary;
  final double value;
  final ValueChanged<double>? onChanged;
  final String? valueText;
  final double min;
  final double max;
  final int? divisions;
  final EdgeInsetsGeometry insideMargin;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Padding(
      padding: insideMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: MiuixTextStyles.headline1.copyWith(
                    fontWeight: FontWeight.w500,
                    color: enabled ? c.onBackground : c.disabledOnSecondaryVariant,
                  ),
                ),
              ),
              if (valueText != null)
                Text(
                  valueText!,
                  style: MiuixTextStyles.body2.copyWith(
                    color: c.onSurfaceVariantSummary,
                  ),
                ),
            ],
          ),
          if (summary != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                summary!,
                style: MiuixTextStyles.body2.copyWith(
                  color: c.onSurfaceVariantSummary,
                ),
              ),
            ),
          const SizedBox(height: 4),
          MiuixSlider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
            enabled: enabled,
          ),
        ],
      ),
    );
  }
}

class MiuixTextFieldPreference extends StatelessWidget {
  const MiuixTextFieldPreference({
    super.key,
    required this.title,
    required this.controller,
    this.summary,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.insideMargin = const EdgeInsets.all(16),
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
  });

  final String title;
  final TextEditingController controller;
  final String? summary;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final EdgeInsetsGeometry insideMargin;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Padding(
      padding: insideMargin,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: MiuixTextStyles.headline1.copyWith(
                    fontWeight: FontWeight.w500,
                    color: enabled ? c.onBackground : c.disabledOnSecondaryVariant,
                  ),
                ),
                if (summary != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      summary!,
                      style: MiuixTextStyles.body2.copyWith(
                        color: c.onSurfaceVariantSummary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: MiuixTextField(
              controller: controller,
              enabled: enabled,
              obscureText: obscureText,
              keyboardType: keyboardType,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              hintText: placeholder,
              textStyle: MiuixTextStyles.body1,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              cornerRadius: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class MiuixDropdownPreference<T> extends StatelessWidget {
  const MiuixDropdownPreference({
    super.key,
    required this.title,
    required this.value,
    required this.onClick,
    this.summary,
    this.insideMargin = const EdgeInsets.all(16),
    this.enabled = true,
  });

  final String title;
  final String? summary;
  final T value;
  final VoidCallback? onClick;
  final EdgeInsetsGeometry insideMargin;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return MiuixArrowPreference(
      title: title,
      summary: summary,
      insideMargin: insideMargin,
      enabled: enabled,
      onClick: onClick,
      endActions: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 160),
        child: Text(
          value.toString(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: MiuixTextStyles.body2.copyWith(
            color: c.onSurfaceVariantSummary,
          ),
        ),
      ),
    );
  }
}
