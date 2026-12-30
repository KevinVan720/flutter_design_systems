import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/typed.dart';
import '../style.dart';
import '../theme.dart';

/// Changes a small widget, such as an icon or a word, with a short animation.
///
/// A screen reader isn't told of the change: add a `Semantics(liveRegion:
/// true)` where it must be.
///
/// ```dart
/// TermSwap<bool>(value: copied, builder: (context, copied) => Text(copied ?
/// 'copied' : 'copy'))
/// ```
class TermSwap<T> extends StatelessWidget {
  /// Shows what [builder] makes of [value].
  const TermSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown; another value starts the animation.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; null keeps the place of the
  /// old one.
  final AlignmentGeometry? alignment;

  /// Its style, over [TermComponentThemes.swap].
  ///
  /// Uses only `motion`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion:
          style?.motion ??
          TermTheme.of(context).components.swap?.motion ??
          termTypingOf(context),
      sizeStep: Size(grid.cellWidth, grid.lineHeight),
      transitionBuilder: (context, details, child) => TermTyped(
        presence: details.presence,
        ahead: details.isAhead,
        covered: () => details.covered,
        room: () => details.room,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawSwapBuilder<T>>.has('builder', builder))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}
