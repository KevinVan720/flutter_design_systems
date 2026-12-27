import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../theme/theme.dart';

/// A key of the keyboard, for words about a shortcut.
///
/// ```dart
/// const Row(
///   mainAxisSize: MainAxisSize.min,
///   spacing: 4,
///   children: [HyperKbd('Ctrl'), HyperKbd('K')],
/// )
/// ```
///
/// {@category Actions}
class HyperKbd extends StatelessWidget {
  /// The key that reads [label].
  const HyperKbd(this.label, {super.key, this.semanticLabel});

  /// What stands on the key.
  final String label;

  /// Its name for a screen reader, where [label] is a sign.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final c = theme.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return HyperSurface(
      face: HyperFace(
        fill: HyperGround.of(context).fillColor(c),
        radius: 6,
        smooth: HyperFace.soft,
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
