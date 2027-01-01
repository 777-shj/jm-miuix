// Miuix text styles — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0
//
// Source: miuix-ui/.../theme/TextStyles.kt. Colors are injected at use time;
// no fontFamily / letterSpacing / lineHeight except `paragraph` (1.2em).

import 'package:flutter/widgets.dart';

@immutable
class MiuixTextStyles {
  const MiuixTextStyles();

  static const TextStyle main = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle paragraph = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.2,
  );
  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle button = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle footnote1 = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle footnote2 = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle headline1 = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle headline2 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle subtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle title1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle title2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle title3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle title4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
  );

  static const Map<String, TextStyle> all = <String, TextStyle>{
    'main': main,
    'paragraph': paragraph,
    'body1': body1,
    'body2': body2,
    'button': button,
    'footnote1': footnote1,
    'footnote2': footnote2,
    'headline1': headline1,
    'headline2': headline2,
    'subtitle': subtitle,
    'title1': title1,
    'title2': title2,
    'title3': title3,
    'title4': title4,
  };

  static MiuixTextStyles of(BuildContext context) => const MiuixTextStyles();

  static TextStyle withColor(TextStyle style, Color color) =>
      style.copyWith(color: color);
}
