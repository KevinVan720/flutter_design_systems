import 'package:sketch_ui/sketch_ui.dart';
import 'package:stint_sketch/design/theme.dart';

import '../preview_platform.dart';

export 'package:sketch_ui/sketch_ui.dart' show sketchLoadFonts;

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
          compact: SketchDensity.compact,
          standard: SketchDensity.standard,
        ),
      );
      return SketchApp(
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
