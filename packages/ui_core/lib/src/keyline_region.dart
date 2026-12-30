/// Two deprecated widgets that mark areas for the checks in
/// `package:ui_core_test`. Version 4.0.0 removes them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Marks [child] as a card or a section whose content lines up.
///
/// Deprecated: it has no effect.
///
/// ```dart
/// RawKeylineRegion(
///   label: 'Settings',
///   indents: const [40],
///   child: const Text('Settings'),
/// )
/// ```
///
/// {@category Layout}
@Deprecated(
  'It has no effect; a keyline review names the widgets that hold regions '
  'by their type. This was deprecated in ui_core 3.1.0.',
)
class RawKeylineRegion extends StatelessWidget {
  /// Marks [child] as a card or a section.
  const RawKeylineRegion({
    super.key,
    this.label,
    this.indents = const [],
    this.trailingIndents = const [],
    this.mixedHeights,
    this.startAligned = false,
    required this.child,
  });

  /// The name of the area. It has no effect.
  final String? label;

  /// How far rows can be indented at the start. It has no effect.
  final List<double> indents;

  /// How far rows can be indented at the end. It has no effect.
  final List<double> trailingIndents;

  /// Why controls in a row can have different heights. It has no effect.
  final String? mixedHeights;

  /// Whether every row starts at the same line. It has no effect.
  final bool startAligned;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        IterableProperty<double>(
          'indents',
          indents,
          defaultValue: const <double>[],
        ),
      )
      ..add(
        IterableProperty<double>(
          'trailingIndents',
          trailingIndents,
          defaultValue: const <double>[],
        ),
      )
      ..add(StringProperty('mixedHeights', mixedHeights, defaultValue: null))
      ..add(
        FlagProperty(
          'startAligned',
          value: startAligned,
          ifTrue: 'startAligned',
          defaultValue: false,
        ),
      );
  }
}

/// Marks [child] as the visible box of a control, for the checks in
/// `package:ui_core_test`. It changes nothing on the screen.
///
/// Deprecated: give the checks the types of such widgets instead, as in
/// `DesignLabelCheck(faces: {GlassPane})`.
///
/// ```dart
/// RawKeylineFace(child: SizedBox(width: 120, height: 40))
/// ```
///
/// {@category Layout}
@Deprecated(
  "Pass the widget types that draw such faces to ui_core_test's checks "
  '(faces:). This was deprecated in ui_core 3.1.0.',
)
class RawKeylineFace extends StatelessWidget {
  /// Marks [child] as the visible box of a control.
  const RawKeylineFace({super.key, required this.child});

  /// The visible box.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
