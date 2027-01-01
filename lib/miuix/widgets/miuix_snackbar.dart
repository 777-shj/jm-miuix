// Miuix snackbar — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/widgets.dart';

import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';
import 'miuix_button.dart';
import 'miuix_liquid_glass.dart';

class MiuixSnackbar extends StatelessWidget {
  const MiuixSnackbar({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.onClose,
    this.showClose = false,
    this.cornerRadius = 16,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;
  final bool showClose;
  final double cornerRadius;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: MiuixLiquidGlass(
        cornerRadius: cornerRadius,
        blurSigma: 18,
        refraction: 8,
        edgeWidth: 18,
        // Snackbars invert the theme (dark on light, light on dark).
        tone: MiuixTheme.of(context).isDark
            ? MiuixGlassTone.light
            : MiuixGlassTone.dark,
        shadowBlur: 16,
        shadowOffset: const Offset(0, 6),
        shadowOpacity: 0.16,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MiuixTextStyles.body2.copyWith(
                      color: c.secondaryVariant,
                    ),
                  ),
                ),
                if (actionLabel != null) ...[
                  const SizedBox(width: 12),
                  MiuixButton(
                    label: actionLabel,
                    onClick: onAction,
                    primary: true,
                    minWidth: 26,
                    minHeight: 26,
                    cornerRadius: 50,
                    insideMargin: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: MiuixTextStyles.body2,
                  ),
                ],
                if (showClose && onClose != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onClose,
                    child: Icon(
                      const IconData(0xe5cd, fontFamily: 'MaterialIcons'),
                      size: 20,
                      color: c.onSurfaceContainerVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
