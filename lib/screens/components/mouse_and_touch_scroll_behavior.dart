import 'dart:ui';
import 'package:flutter/widgets.dart';

final mouseAndTouchScrollBehavior = MouseAndTouchScrollBehavior();

class MouseAndTouchScrollBehavior extends ScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}
