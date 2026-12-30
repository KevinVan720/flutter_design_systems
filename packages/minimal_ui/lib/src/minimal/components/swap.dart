import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/timed.dart';
import '../theme.dart';

/// A small part whose content fades to the new one when [value] changes, such
/// as "Copy" to "Copied".
///
/// A screen reader isn't told; when it should be, put a `Semantics(liveRegion:
/// true)` around it.
///
/// ```dart
/// MinimalSwap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
class MinimalSwap<T> extends StatelessWidget {
  /// Shows what [builder] returns for [value].
  const MinimalSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What it shows. The content changes when this does.
  final T value;

  /// Builds the content for a value.
  final RawSwapBuilder<T> builder;

  /// How the old and the new content line up while the size changes; null keeps
  /// the place of the old one.
  final AlignmentGeometry? alignment;

  /// Its style, over [MinimalComponentThemes.swap].
  ///
  /// Uses only `motion`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        context.minimalTheme.components.swap?.motion ??
        minimalTimed(context.minimalTheme, context.minimalTheme.motion.base),
    transitionBuilder: (context, details, child) =>
        minimalFadeThrough(details.presence, child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<RawSwapBuilder<T>>.has('builder', builder))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
