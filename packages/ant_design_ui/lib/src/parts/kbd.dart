import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// A key of the keyboard, in a sentence or beside what it does. In a menu's row
/// give the shortcut to the row instead.
///
/// ```dart
/// const AntKbd(label: '⌘K')
/// ```
///
/// {@category Containers}
class AntKbd extends StatelessWidget {
  /// The key [label].
  const AntKbd({super.key, required this.label, this.semanticLabel});

  /// What is on the key.
  final String label;

  /// What a screen reader says in its place.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final strong = theme.colors.isStrong;
    final around = DefaultTextStyle.of(context).style;
    final em = (around.fontSize ?? 14) * 0.9;
    final line = strong
        ? theme.colors.border
        : const Color.fromRGBO(100, 100, 100, 0.2);
    return Container(
      padding: EdgeInsets.fromLTRB(em * 0.4, em * 0.15, em * 0.4, em * 0.1 + 1),
      decoration: _Key(line),
      child: Text(
        label,
        semanticsLabel: semanticLabel,
        maxLines: 1,
        style: theme.textTheme.code.copyWith(
          color: around.color,
          fontSize: em,
          height: 1.2,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// A faint box whose lower edge is twice as thick.
class _Key extends Decoration {
  const _Key(this.line);

  final Color line;

  @override
  EdgeInsetsGeometry get padding => const EdgeInsets.fromLTRB(1, 1, 1, 2);

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _KeyPainter(line);

  @override
  bool operator ==(Object other) => other is _Key && other.line == line;

  @override
  int get hashCode => line.hashCode;
}

class _KeyPainter extends BoxPainter {
  _KeyPainter(this.line);

  final Color line;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = offset & configuration.size!;
    final outside = RRect.fromRectAndRadius(box, const Radius.circular(3));
    final inside = RRect.fromLTRBR(
      box.left + 1,
      box.top + 1,
      box.right - 1,
      box.bottom - 2,
      const Radius.circular(2),
    );
    canvas
      ..drawRRect(
        outside,
        Paint()..color = const Color.fromRGBO(150, 150, 150, 0.06),
      )
      ..drawDRRect(outside, inside, Paint()..color = line);
  }
}
