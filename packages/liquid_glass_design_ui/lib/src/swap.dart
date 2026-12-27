import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How a [GlassSwap] changes what it shows, as SwiftUI's content transitions do.
enum GlassSwapStyle {
  /// The old and the new cross in place, as SwiftUI changes a [Text], and letters they share stay as they are: for words.
  fade,

  /// The old shrinks to half its size and the new grows from there, as SF Symbols replace each other: for icons.
  symbol,
}

/// Something small that turns into something else where it stands: "Copy" to "Copied", play to pause, an arrow to a stop.
///
/// ```dart
/// GlassSwap<bool>.symbol(value: playing, builder: (context, playing) => Icon(playing ? Symbols.pause : Symbols.play_arrow))
/// ```
///
/// It changes when [value] does, and its width goes along, so what stands beside it follows. Changed back half way it goes back the way it
/// came. With Reduce Motion the size is there at once and the two only fade. What leaves takes no taps and no focus and isn't read; a screen
/// reader isn't told of the change: put a [Semantics] with `liveRegion` round one it must hear at once.
class GlassSwap<T> extends StatelessWidget {
  /// Changes in the way of [style].
  const GlassSwap({
    super.key,
    required this.value,
    required this.builder,
    this.style = GlassSwapStyle.fade,
    this.alignment,
  });

  /// Changes one icon for another.
  const GlassSwap.symbol({
    super.key,
    required this.value,
    required this.builder,
    this.alignment = Alignment.center,
  }) : style = GlassSwapStyle.symbol;

  /// What is shown; a value unlike the last is a change.
  final T value;

  /// Builds what stands for a value.
  final Widget Function(BuildContext context, T value) builder;

  /// How it changes.
  final GlassSwapStyle style;

  /// Where the old and the new stand while the width changes; null: where the old one stood, so that a word in the middle of a button stays there.
  final AlignmentGeometry? alignment;

  // Measured from SwiftUI on iOS and macOS: words cross, and the width goes along, on its own spring, without a bounce; a symbol is replaced
  // eased in and out, the old one gone at half its size when the new one shows at half its own.
  static const _fade = RawMotion.spring(dampingRatio: 1, stiffness: 170),
      _replace = RawMotion.timed(
        duration: Duration(milliseconds: 430),
        curve: Curves.easeInOutQuad,
      );

  @override
  Widget build(BuildContext context) => _Together(
    child: RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      // A long word on its way out isn't drawn over what stands beside it. A symbol only gets smaller.
      clipBehavior: style == GlassSwapStyle.symbol ? Clip.none : Clip.hardEdge,
      motion: style == GlassSwapStyle.symbol ? _replace : _fade,
      transitionBuilder: (context, details, child) => switch (style) {
        GlassSwapStyle.fade => _Crossed(
          presence: details.presence,
          child: child,
        ),
        GlassSwapStyle.symbol => _Replaced(
          presence: details.presence,
          child: child,
        ),
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(EnumProperty('style', style))
      ..add(DiagnosticsProperty('alignment', alignment, defaultValue: null));
  }
}

// A symbol on its way: as large as it is there, and not seen under half its size, where the other one takes over.
class _Replaced extends AnimatedWidget {
  const _Replaced({required Animation<double> presence, required this.child})
    : super(listenable: presence);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final there = (listenable as Animation<double>).value;
    return Opacity(
      opacity: there < .5 ? 0 : 1,
      child: Transform.scale(scale: there.clamp(.5, 1), child: child),
    );
  }
}

// A word on its way, as strong as it is there.
class _Crossed extends SingleChildRenderObjectWidget {
  const _Crossed({required this.presence, super.child});

  final Animation<double> presence;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCrossed(presence);

  @override
  void updateRenderObject(BuildContext context, _RenderCrossed renderObject) =>
      renderObject.presence = presence;
}

class _RenderCrossed extends RenderProxyBox {
  _RenderCrossed(this._presence);

  _RenderTogether? _together;

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (value == _presence) return;
    if (attached) {
      _presence.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _presence = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _presence.addListener(markNeedsPaint);
    var above = parent;
    while (above != null && above is! _RenderTogether) {
      above = above.parent;
    }
    _together = above as _RenderTogether?;
    _together?._crossing.add(this);
  }

  @override
  void detach() {
    _together?._crossing.remove(this);
    _together = null;
    _presence.removeListener(markNeedsPaint);
    super.detach();
  }

  // Where it draws, with room for letters that reach out of their line.
  Rect get _reach => (Offset.zero & size).inflate(size.height / 2);

  @override
  void paint(PaintingContext context, Offset offset) {
    final there = _presence.value.clamp(0.0, 1.0),
        adds = _together?._adds ?? false;
    // At rest it costs nothing.
    if (there == 0 || there == 1 && !adds) {
      layer = null;
      if (there == 1) super.paint(context, offset);
      return;
    }
    if (needsCompositing) {
      layer = context.pushOpacity(
        offset,
        (there * 255).round(),
        super.paint,
        oldLayer: layer as OpacityLayer?,
      );
      return;
    }
    layer = null;
    context.canvas.saveLayer(
      _reach.shift(offset),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, there)
        ..blendMode = adds ? BlendMode.plus : BlendMode.srcOver,
    );
    super.paint(context, offset);
    context.canvas.restore();
  }
}

// What two words that cross are drawn on: there their strengths add up, so that a letter both have stays as dark as it is, where two that fade
// over each other would let the ground through.
class _Together extends SingleChildRenderObjectWidget {
  const _Together({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTogether();
}

class _RenderTogether extends RenderProxyBox {
  final Set<_RenderCrossed> _crossing = {};

  // Only what is drawn on one canvas can be added up.
  bool get _adds => _crossing.length > 1 && !needsCompositing;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_adds) return super.paint(context, offset);
    var reach = Offset.zero & size;
    for (final piece in _crossing) {
      reach = reach.expandToInclude(
        MatrixUtils.transformRect(piece.getTransformTo(this), piece._reach),
      );
    }
    context.canvas.saveLayer(reach.shift(offset), Paint());
    super.paint(context, offset);
    context.canvas.restore();
  }
}
