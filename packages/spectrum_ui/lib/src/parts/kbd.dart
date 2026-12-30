import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';

/// A key of the keyboard, for help texts and lists of shortcuts.
///
/// In a menu, set [SpectrumMenuEntry.shortcut] instead.
///
/// ```dart
/// const SpectrumKbd('⌘K')
/// ```
///
/// {@category Containers}
class SpectrumKbd extends StatelessWidget {
  /// The key [label].
  const SpectrumKbd(this.label, {super.key, this.semanticLabel});

  /// The name of the key.
  final String label;

  /// The name for a screen reader, such as "Command" for "⌘".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.ui.s;
    final least = MediaQuery.textScalerOf(context)
        .scale(words.fontSize! * words.height! + 4);
    return SpectrumSurface(
      face: SpectrumFace(fill: c.gray[100], radius: theme.corners.box),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: least, minHeight: least),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              semanticsLabel: semanticLabel,
              maxLines: 1,
              style: words.copyWith(color: c.subdued),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
