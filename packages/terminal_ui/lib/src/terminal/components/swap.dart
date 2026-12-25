import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/typed.dart';
import '../style.dart';
import '../theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of
/// text. When [value] changes, the cursor types the new piece over
/// the old one cell by cell, and the width follows in whole cells.
/// Changed back half way, it goes back the way it came. Under Reduce Motion
/// the new piece stands there at once.
///
/// The old piece takes no taps and no focus and isn't read; a control that
/// held the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// TermSwap<bool>(value: copied, builder: (context, copied) => Text(copied ?
/// 'copied' : 'copy'))
/// ```
class TermSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const TermSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown; another value is a change.
  final T value;

  /// Builds the piece for a value.
  final RawSwapBuilder<T> builder;

  /// Where the pieces stand while the size moves; null: at the top, where the
  /// lines of the old and the new piece meet and the cursor writes the one
  /// over the other line for line, and in the columns where the old one stood,
  /// so in a button with room to spare the word keeps its place.
  final AlignmentGeometry? alignment;

  /// This part's style, over the theme's
  /// [TermComponentThemes.swap].
  ///
  /// Reads only `motion`.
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
