import 'package:frosted_ui/frosted_ui.dart';
import 'package:stint_frosted/design/theme.dart';

import '../preview_platform.dart';

export 'package:frosted_ui/frosted_ui.dart' show frostedLoadFonts;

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
          compact: FrostedDensity.compact,
          standard: FrostedDensity.standard,
          fixed: preset == 'studio',
        ),
      );
      return FrostedApp(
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
