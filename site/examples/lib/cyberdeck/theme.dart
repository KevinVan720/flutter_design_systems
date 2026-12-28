import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:stint_cyberdeck/design/theme.dart';

import '../preview_platform.dart';

export 'package:cyberdeck_ui/cyberdeck_ui.dart' show cyberdeckLoadFonts;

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
          compact: CyberdeckDensity.compact,
          standard: CyberdeckDensity.standard,
        ),
      );
      return CyberdeckApp(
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
