// In a browser the signs of the keyboard have a font, in the look's text and in an app's typeface.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  Widget app(Widget home, {TextStyle? textStyle}) => WidgetsApp(
    color: const Color(0xFF0088FF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    builder: (context, child) => GlassHost(textStyle: textStyle, child: child!),
    home: home,
  );
  testKeySigns(
    app: app,
    ownTypeface: (home) =>
        app(home, textStyle: const TextStyle(fontFamily: 'Mine')),
    parts: () => [const GlassKeyCap(child: Text('⌘'))],
  );
}
