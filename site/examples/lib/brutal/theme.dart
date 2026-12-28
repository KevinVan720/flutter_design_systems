import 'package:brutal_ui/brutal_ui.dart';
import 'package:stint_brutal/design/theme.dart';

import '../preview_platform.dart';

export 'package:brutal_ui/brutal_ui.dart' show brutalLoadFonts;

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
          compact: BrutalDensity.compact,
          standard: BrutalDensity.standard,
          fixed: preset == 'ledger',
        ),
      );
      return BrutalApp(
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
