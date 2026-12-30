import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';

/// A key of the keyboard, to show a shortcut.
///
/// ```dart
/// const Row(
///   mainAxisSize: MainAxisSize.min,
///   spacing: 4,
///   children: [WeKbd('Ctrl'), WeKbd('K')],
/// )
/// ```
///
/// {@category Actions}
class WeKbd extends StatelessWidget {
  /// A key with [label].
  const WeKbd(this.label, {super.key, this.semanticLabel});

  /// The label.
  final String label;

  /// The name for a screen reader, when [label] is a symbol.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final c = theme.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return WeSurface(
      face: WeFace(fill: c.fill, radius: theme.corners.tag),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 22 * scale,
          minHeight: 22 * scale,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              semanticsLabel: semanticLabel,
              maxLines: 1,
              style: theme.textTheme.caption.copyWith(color: c.inkMuted),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}
