import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_one_design/design/theme.dart';
export 'package:one_design_ui/one_design_ui.dart' show oneLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return OneApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
