import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_northern_lights/design/theme.dart';

/// The typefaces, and the light's program before the first frame.
Future<void> loadNorthernLights() =>
    Future.wait([auroraLoadFonts(), warmUpNorthernLights()]);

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
      final theme = siteThemeOn(context, preset, palette, brightness);
      return AuroraApp(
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
