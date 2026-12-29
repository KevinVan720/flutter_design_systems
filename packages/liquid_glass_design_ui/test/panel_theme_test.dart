// What opens over a page follows the app's brightness when it changes, and keeps one that stands round what opened it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/panel_theme.dart';

void main() {
  Widget host(Brightness brightness, Widget child) =>
      GlassHost(brightness: brightness, toasts: false, child: child);

  group('on the app\'s navigator:', () {
    _panels(
      app: (brightness, home) => GlassApp(brightness: brightness, home: home),
      theme: host,
    );
  });
  // As where a tab bar stays over all pages: what opens goes over the bar, to the app's navigator.
  group('on a navigator of the page\'s own:', () {
    _panels(
      app: (brightness, home) => GlassApp(
        brightness: brightness,
        home: Navigator(
          onGenerateRoute: (_) => GlassPageRoute<void>(builder: (_) => home),
        ),
      ),
      theme: host,
    );
  });
}

void _panels({
  required Widget Function(Brightness brightness, Widget home) app,
  required Widget Function(Brightness brightness, Widget child) theme,
}) {
  testPanelTheme(
    app: app,
    theme: theme,
    card: (child) => GlassCard(child: child),
    panels: {
      'an alert': (context, words) => showGlassAlert(
        context,
        title: words,
        actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
      ),
      'a sheet': (context, words) => showGlassSheet<void>(
        context,
        builder: (context) => Center(child: Text(words)),
      ),
      'a command palette': (context, words) => showGlassCommandPalette(
        context,
        commands: [GlassCommand(label: words, onPressed: () {})],
      ),
      'a menu that a function opens': (context, words) => showGlassMenu(
        context,
        items: [GlassMenuItem(label: words, onPressed: () {})],
      ),
    },
    controls: {
      'a menu': (words) => GlassMenu(
        semanticLabel: 'Sort',
        items: [GlassMenuItem(label: words, onPressed: () {})],
        child: const Text('Sort'),
      ),
      'a menu picker': (words) => GlassMenuPicker<String>(
        semanticLabel: 'Folder',
        value: 'Notes',
        options: ['Notes', words],
        onChanged: (_) {},
      ),
      'a confirmation dialog': (words) => _Opens(
        (open, set) => GlassConfirmationDialog(
          open: open,
          onOpenChanged: set,
          title: words,
          actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
          child: GlassButton(
            onPressed: () => set(true),
            child: const Text('Ask'),
          ),
        ),
      ),
      'a sheet of the page': (words) => _Opens(
        (open, set) => GlassSheet(
          open: open,
          onOpenChanged: set,
          content: (context) => Center(child: Text(words)),
          child: GlassButton(
            onPressed: () => set(true),
            child: const Text('Open'),
          ),
        ),
      ),
      'a popover': (words) => _Opens(
        (open, set) => GlassPopover(
          open: open,
          onOpenChanged: set,
          content: (context) =>
              Padding(padding: const EdgeInsets.all(20), child: Text(words)),
          child: GlassButton(
            onPressed: () => set(true),
            child: const Text('Info'),
          ),
        ),
      ),
    },
  );
}

// A part whose app holds whether it is open.
class _Opens extends StatefulWidget {
  const _Opens(this.builder);

  final Widget Function(bool open, ValueChanged<bool> set) builder;

  @override
  State<_Opens> createState() => _OpensState();
}

class _OpensState extends State<_Opens> {
  bool _open = false;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_open, (open) => setState(() => _open = open));
}
