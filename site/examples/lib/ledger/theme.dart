import 'package:ledger_ui/ledger_ui.dart';
import 'package:stint_core/stint_core.dart' show shownDensity;
import 'package:stint_ledger/design/theme.dart';
export 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;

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
      // Ledger's own book has one density on every device.
      final book =
          (preset ?? 'default') == 'default' &&
          (palette ?? 'preset') == 'preset';
      final theme = own.copyWith(
        density: shownDensity(
          context,
          own.density,
          compact: LedgerDensity.compact,
          standard: LedgerDensity.standard,
          fixed: preset == 'till' || book,
        ),
      );
      return LedgerApp(
        currency: 'USD',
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
