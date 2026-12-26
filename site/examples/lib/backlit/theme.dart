import 'package:backlit_ui/backlit_ui.dart';
import 'package:stint_backlit/design/theme.dart';

/// The typefaces, and the light's program before the first frame.
Future<void> loadBacklit() =>
    Future.wait([backlitLoadFonts(), warmUpBacklit()]);

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return BacklitApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
