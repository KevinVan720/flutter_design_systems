import 'package:appliance_ui/appliance_ui.dart';
import 'package:stint_appliance/design/theme.dart';

import '../preview_platform.dart';

export 'package:appliance_ui/appliance_ui.dart' show applianceLoadFonts;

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
          compact: ApplianceDensity.compact,
          standard: ApplianceDensity.standard,
          fixed: preset == 'lab' || preset == 'desk',
        ),
      );
      return ApplianceApp(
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
