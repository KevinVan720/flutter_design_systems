import 'package:studio_ui/studio_ui.dart';
import 'package:stint_studio/design/theme.dart';

import '../preview_platform.dart';

export 'package:studio_ui/studio_ui.dart' show studioLoadFonts;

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
          compact: StudioDensity.compact,
          standard: StudioDensity.standard,
          fixed: preset == 'broadcast-desk',
        ),
      );
      return StudioApp(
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
