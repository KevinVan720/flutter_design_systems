// testTooltip on Flutter's own RawTooltip: a design system that adds nothing passes.
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/tooltip.dart';

Widget _tooltip(Widget words, Widget child, {String? message}) => RawTooltip(
  semanticsTooltip: message,
  tooltipBuilder: (context, animation) => words,
  child: child,
);

void main() {
  testTooltip(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) =>
          PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
      home: home,
    ),
    tooltip: (message, child) =>
        _tooltip(Text(message), child, message: message),
    richTooltip: (words, child) => _tooltip(Text(words), child),
    iconButton: (name) => _tooltip(
      Text(name),
      Semantics(
        button: true,
        label: name,
        child: const SizedBox.square(dimension: 48),
      ),
    ),
  );
}
