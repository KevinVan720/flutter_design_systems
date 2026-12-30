import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';

/// Scrolls all of [child] into view when the text field in it is scrolled into
/// view.
///
/// While you type, Flutter scrolls only as far as the cursor, and the send
/// button of a message field can stay out of view. Put this round the whole
/// field.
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

  /// The space above and below [child] when it is scrolled into view.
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
