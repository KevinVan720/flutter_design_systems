// testPanelTheme on a bare design system: a dialog that takes the themes round it
// along, as Flutter's InheritedTheme.capture gives them, and a menu in the page's
// own overlay.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/panel_theme.dart';

class _Theme extends InheritedTheme {
  const _Theme({required this.dark, required super.child});

  final bool dark;

  static bool darkOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Theme>()!.dark;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _Theme(dark: dark, child: child);

  @override
  bool updateShouldNotify(_Theme old) => old.dark != dark;
}

Color _paper(bool dark) =>
    dark ? const Color(0xFF101418) : const Color(0xFFFFFFFF);

// A panel in the colours of the theme round it.
class _Panel extends StatelessWidget {
  const _Panel(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final dark = _Theme.darkOf(context);
    return ColoredBox(
      color: _paper(dark),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(words, style: TextStyle(color: _paper(!dark))),
      ),
    );
  }
}

Future<void> _open(BuildContext context, String words) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    RawModalDialogRoute<void>(
      builder: (context, details) => themes.wrap(Center(child: _Panel(words))),
    ),
  );
}

void main() {
  testPanelTheme(
    app: (brightness, home) => _Theme(
      dark: brightness == Brightness.dark,
      child: WidgetsApp(
        color: const Color(0xFFFFFFFF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: home,
      ),
    ),
    theme: (brightness, child) =>
        _Theme(dark: brightness == Brightness.dark, child: child),
    card: (child) => Padding(padding: const EdgeInsets.all(16), child: child),
    panels: {'a dialog': (context, words) => unawaited(_open(context, words))},
    controls: {
      'a menu': (words) => RawPopover(
        anchorBuilder: (context, anchor) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: anchor.toggle,
          child: const SizedBox(width: 80, height: 40),
        ),
        overlayBuilder: (context, info) => _Panel(words),
      ),
    },
  );
}
