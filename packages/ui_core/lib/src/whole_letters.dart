/// Text that is cut off with "…" without losing the bottom of letters such as g
/// ([RawWholeLetters]).
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'cap_center.dart' show RawCapCenter;
import 'internal/cut_line.dart';

/// Keeps letters whole in a [Text] that is cut off with "…".
///
/// Flutter cuts such a text off at its line height. If that is small, the
/// bottom of letters such as g and p is missing. Put this directly round the
/// [Text]; a label in a [RawCapCenter] doesn't need it.
///
/// It has no effect on text that can be selected, fades out or has widgets in
/// it.
///
/// ```dart
/// RawWholeLetters(
///   child: Text(
///     'Paying by the end of July',
///     maxLines: 1,
///     overflow: TextOverflow.ellipsis,
///     style: TextStyle(fontSize: 14, height: 1),
///   ),
/// )
/// ```
///
/// {@category Styles & themes}
class RawWholeLetters extends SingleChildRenderObjectWidget {
  /// Keeps the letters of [child] whole.
  const RawWholeLetters({super.key, required Widget super.child});

  @override
  RenderWholeLetters createRenderObject(BuildContext context) =>
      RenderWholeLetters();
}

/// The render object of [RawWholeLetters].
///
/// {@category Styles & themes}
class RenderWholeLetters extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) paintWholeLetters(context, child, offset);
  }
}
