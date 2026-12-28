import 'package:nothing_ui/nothing_ui.dart';
import 'package:stint_nothing/design/theme.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
export 'package:nothing_ui/nothing_ui.dart' show nothingLoadFonts;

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
      // Compact in a computer's wide window, as the look's own rule has it
      // (NothingDensity.of), which asks the reader's device.
      final density = switch (RawPlatformScope.of(context)) {
        TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux
            when MediaQuery.sizeOf(context).width >= 900 =>
          NothingDensity.compact,
        _ => NothingDensity.comfortable,
      };
      final theme = siteTheme(
        preset,
        palette,
        brightness,
      ).copyWith(density: density);
      return NothingApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        scrollBehavior: const _ScrollBehavior(),
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}

/// The look's scrolling, on the platform in force instead of the reader's
/// device.
class _ScrollBehavior extends NothingScrollBehavior {
  const _ScrollBehavior();

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      RawPlatformScope.of(context);
}
