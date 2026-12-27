import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/theme.dart';

/// A key of the keyboard, for words about a shortcut.
///
/// ```dart
/// const Row(
///   mainAxisSize: MainAxisSize.min,
///   spacing: 4,
///   children: [AuroraKbd('Ctrl'), AuroraKbd('K')],
/// )
/// ```
///
/// {@category Actions}
class AuroraKbd extends StatelessWidget {
  /// The key that reads [label].
  const AuroraKbd(this.label, {super.key, this.semanticLabel});

  /// What stands on the key.
  final String label;

  /// Its name for a screen reader, where [label] is a sign.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final c = theme.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return AuroraSurface(
      face: AuroraFace(fill: c.raised, hairline: 0.12, radius: 6, reach: 0),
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
