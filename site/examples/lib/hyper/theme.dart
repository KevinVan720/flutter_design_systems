import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_hyper_design/design/theme.dart';
export 'package:hyper_design_ui/hyper_design_ui.dart' show hyperLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return HyperApp(
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
