import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';

/// A key of the keyboard, for words about a shortcut.
///
/// ```dart
/// const Row(
///   mainAxisSize: MainAxisSize.min,
///   spacing: 4,
///   children: [NothingKbd('Ctrl'), NothingKbd('K')],
/// )
/// ```
///
/// {@category Actions}
class NothingKbd extends StatelessWidget {
  /// The key that reads [label].
  const NothingKbd(this.label, {super.key, this.semanticLabel});

  /// What stands on the key.
  final String label;

  /// Its name for a screen reader, where [label] is a sign.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final c = theme.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return NothingSurface(
      face: NothingFace(
        fill: c.disc,
        radius: math.min(6, theme.corners.control),
      ),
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
              style: theme.textTheme.caption.copyWith(color: c.ink),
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
