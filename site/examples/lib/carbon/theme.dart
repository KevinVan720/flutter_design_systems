import 'package:carbon_ui/carbon_ui.dart';
import 'package:stint_carbon/design/theme.dart';

import '../preview_platform.dart';

export 'package:carbon_ui/carbon_ui.dart' show carbonLoadFonts;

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
          compact: CarbonDensity.compact,
          standard: CarbonDensity.standard,
        ),
      );
      return CarbonApp(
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
