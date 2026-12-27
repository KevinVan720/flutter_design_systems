import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';

/// A key of the keyboard, in a sentence or beside what it does. In a menu's row
/// give the shortcut to the entry instead.
///
/// ```dart
/// const SpectrumKbd(label: '⌘K')
/// ```
///
/// {@category Containers}
class SpectrumKbd extends StatelessWidget {
  /// The key [label].
  const SpectrumKbd({super.key, required this.label, this.semanticLabel});

  /// What is on the key.
  final String label;

  /// What a screen reader says in its place.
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
