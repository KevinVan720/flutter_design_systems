import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_keycap/design/theme.dart';

import '../preview_platform.dart';

export 'package:keycap_ui/keycap_ui.dart' show keycapLoadFonts;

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
          compact: KeycapDensity.compact,
          standard: KeycapDensity.standard,
        ),
      );
      return KeycapApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        // The app sets its own scrolling below its builder.
        home: PreviewScrolling(child: home),
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
