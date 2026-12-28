import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_neumorphism/design/theme.dart';

import '../preview_platform.dart';

export 'package:neumorphism_ui/neumorphism_ui.dart' show neumorphicLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  return Builder(
    builder: (context) {
      final own = siteTheme(preset, palette, brightness);
      final theme = own.copyWith(
        density: previewDensity(
          context,
          own.density,
          compact: NeumorphicDensity.compact,
          standard: NeumorphicDensity.standard,
          fixed: preset == 'console',
        ),
      );
      return NeumorphicApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
