// Navigation shim: keeps MaterialPageRoute semantics (routeObserver,
// predictive back, settings) while business code avoids material_ui imports.
import 'package:material_ui/material_ui.dart' as material;

class MiuixPageRoute<T> extends material.MaterialPageRoute<T> {
  MiuixPageRoute({
    required super.builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
  });
}
