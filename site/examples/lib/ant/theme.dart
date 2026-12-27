import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:stint_ant_design/design/theme.dart';
export 'package:stint_ant_design/fonts.dart' show loadAntDesignSiteFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return AntApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
