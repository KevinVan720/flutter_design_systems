import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';

/// Keeps all of [child] in view where a page scrolls to a part of it.
///
/// A page scrolls to the caret as a text grows, and to no more than that. What
/// stands under the words of a message field, its send button first of all,
/// then stays below the window's foot. Put this round the whole field, its
/// frame included.
///
/// Where [child] is higher than the page shows, the page goes by the part it
/// was asked for.
///
/// ```dart
/// RawWholeInView(
///   child: Column(
///     children: [
///       RawTextField(controller: draft, maxLines: null),
///       sendButton,
///     ],
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawWholeInView extends SingleChildRenderObjectWidget {
  /// Keeps all of [child] in view.
  const RawWholeInView({
    super.key,
    this.margin = 8,
    required Widget super.child,
  });

  /// The room kept between [child] and the edge of what scrolls, over it and
  /// under it.
  final double margin;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWholeInView(margin);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderWholeInView).margin = margin;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('margin', margin, defaultValue: 8));
  }
}

class _RenderWholeInView extends RenderProxyBox implements RawPaintsNothing {
  _RenderWholeInView(this.margin);

  double margin;

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    final asked = descendant ?? this;
    final part = MatrixUtils.transformRect(
      asked.getTransformTo(this),
      rect ?? asked.paintBounds,
    );
    final whole = part.expandToInclude(
      Rect.fromLTRB(0, -margin, size.width, size.height + margin),
    );
    final page = RenderAbstractViewport.maybeOf(this);
    final shows = page is RenderBox ? (page! as RenderBox).size.height : null;
    super.showOnScreen(
      descendant: this,
      rect: shows != null && whole.height <= shows ? whole : part,
      duration: duration,
      curve: curve,
    );
  }
}
