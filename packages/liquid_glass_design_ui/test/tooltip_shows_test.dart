// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => WidgetsApp(
      color: const Color(0xFF0088FF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => GlassScope(child: child!),
      home: home,
    ),
    tooltip: (message, child) => GlassTooltip(message: message, child: child),
    iconButton: (name) => GlassTooltip(
      message: name,
      child: GlassButton.round(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
