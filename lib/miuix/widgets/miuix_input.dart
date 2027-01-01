// Miuix text fields & search bar — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../shape/squircle_border.dart';
import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';

class MiuixTextField extends StatefulWidget {
  const MiuixTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.leadingIcon,
    this.trailingIcon,
    this.textStyle,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    this.cornerRadius = 16,
    this.backgroundColor,
    this.inputFormatters,
    this.autocorrect = true,
    this.enableSuggestions = true,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int maxLines;
  final int? minLines;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry contentPadding;
  final double cornerRadius;
  final Color? backgroundColor;
  final List<TextInputFormatter>? inputFormatters;
  final bool autocorrect;
  final bool enableSuggestions;

  @override
  State<MiuixTextField> createState() => _MiuixTextFieldState();
}

class _MiuixTextFieldState extends State<MiuixTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsController = false;
  bool _ownsFocusNode = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _ownsController = widget.controller == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_onFocusChanged);
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(MiuixTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && widget.controller != _controller) {
      _controller.removeListener(_onTextChanged);
      if (_ownsController) _controller.dispose();
      _controller = widget.controller!;
      _ownsController = false;
      _controller.addListener(_onTextChanged);
    }
    if (widget.focusNode != null && widget.focusNode != _focusNode) {
      _focusNode.removeListener(_onFocusChanged);
      if (_ownsFocusNode) _focusNode.dispose();
      _focusNode = widget.focusNode!;
      _ownsFocusNode = false;
      _focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _controller.removeListener(_onTextChanged);
    if (_ownsController) _controller.dispose();
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final hasLabel = widget.label != null && widget.label!.isNotEmpty;
    final hasText = _controller.text.isNotEmpty;
    final floating = _focused || hasText;
    final textStyle = (widget.textStyle ?? MiuixTextStyles.main).copyWith(
      color: widget.enabled ? c.onBackground : c.disabledOnSurface,
    );
    final field = EditableText(
      controller: _controller,
      focusNode: _focusNode,
      style: textStyle,
      cursorColor: c.primary,
      backgroundCursorColor: c.disabledOnSurface,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      obscureText: widget.obscureText,
      obscuringCharacter: '•',
      readOnly: widget.readOnly || !widget.enabled,
      autofocus: widget.autofocus,
      enableSuggestions: widget.enableSuggestions && !widget.obscureText,
      autocorrect: widget.autocorrect && !widget.obscureText,
      rendererIgnoresPointer: true,
      showCursor: widget.enabled,
      inputFormatters: widget.inputFormatters,
    );

    Widget content = Padding(
      padding: widget.contentPadding,
      child: Row(
        crossAxisAlignment: widget.maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (widget.leadingIcon != null) ...[
            IconTheme.merge(
              data: IconThemeData(color: c.onSecondaryContainer, size: 22),
              child: widget.leadingIcon!,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (hasLabel)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOut,
                    left: 0,
                    top: floating ? -8 : 0,
                    child: IgnorePointer(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 150),
                        style: (floating
                                ? MiuixTextStyles.footnote2
                                : MiuixTextStyles.main)
                            .copyWith(
                              color: _focused
                                  ? c.primary
                                  : (widget.enabled
                                        ? c.onSecondaryContainer
                                        : c.disabledOnSurface),
                              fontWeight: FontWeight.w500,
                            ),
                        child: Text(widget.label!),
                      ),
                    ),
                  ),
                if (widget.hintText != null && !hasText && !hasLabel)
                  IgnorePointer(
                    child: Text(
                      widget.hintText!,
                      style: MiuixTextStyles.main.copyWith(
                        color: c.onSecondaryContainer,
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: hasLabel && floating ? 4 : 0),
                  child: field,
                ),
              ],
            ),
          ),
          if (widget.trailingIcon != null) ...[
            const SizedBox(width: 8),
            IconTheme.merge(
              data: IconThemeData(color: c.onSecondaryContainer, size: 22),
              child: widget.trailingIcon!,
            ),
          ],
        ],
      ),
    );

    Widget surface = squircleBackground(
      color: widget.enabled
          ? (widget.backgroundColor ?? c.secondaryContainer)
          : c.disabledSecondary,
      cornerRadius: widget.cornerRadius,
      child: content,
    );
    surface = squircleBorder(
      width: _focused ? 2 : 0,
      color: _focused ? c.primary : const Color(0x00000000),
      cornerRadius: widget.cornerRadius,
      child: surface,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (widget.enabled) _focusNode.requestFocus();
      },
      child: surface,
    );
  }
}

class MiuixSearchBar extends StatelessWidget {
  const MiuixSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.autofocus = false,
    this.readOnly = false,
    this.leading,
    this.trailing,
    this.onClear,
    this.minHeight = 45,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool autofocus;
  final bool readOnly;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onClear;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final search = squircleBackground(
      color: c.surfaceContainerHigh,
      cornerRadius: 50,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              leading ??
                  Icon(IconsSearch.icon, size: 20, color: c.onSurfaceContainerHigh),
              const SizedBox(width: 8),
              Expanded(
                child: MiuixTextField(
                  controller: controller,
                  focusNode: focusNode,
                  hintText: hintText,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  autofocus: autofocus,
                  readOnly: readOnly,
                  textInputAction: TextInputAction.search,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  cornerRadius: 50,
                  backgroundColor: const Color(0x00000000),
                  textStyle: MiuixTextStyles.main.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: search,
    );
  }
}

/// Local icon data to avoid importing material_ui from the design layer.
class IconsSearch {
  const IconsSearch._();
  static const icon = IconData(0xe8b6, fontFamily: 'MaterialIcons');
}

// Placeholder to keep search bar hint rendering consistent without material.
class MiuixInputField extends MiuixSearchBar {
  const MiuixInputField({
    super.key,
    super.controller,
    super.focusNode,
    super.hintText,
    super.onChanged,
    super.onSubmitted,
    super.onTap,
    super.autofocus,
    super.readOnly,
    super.leading,
    super.trailing,
    super.onClear,
    super.minHeight,
  });
}
