part of '../checks.dart';

/// Whether every blur a screen draws is one its renderer draws quickly: none is
/// of half a pixel or less.
///
/// Impeller, which draws a Flutter app on a phone, has a short way to blur a
/// box, a round box or a circle, unless the blur's sigma is 0.5 or less. It
/// takes that for no blur, and then blurs the shape the long way, in passes of
/// its own, in every frame. One such shadow under each of seven keys took
/// longer than all the rest of their page. A sigma of 0.51 looks the same and
/// takes the short way.
///
/// In a browser every blur costs more, and with [mostOnWeb] the check counts them all.
/// The engine has that short way for fewer there: a box or a circle, and a round box
/// whose sides are longer than twice its corner's radius and three sigmas. The shadow
/// of a pill, of a key or of any other outline takes it some seven passes, again in
/// every frame, also while a page only scrolls: on a phone a screen with a dozen of
/// them no longer keeps up. The shadow of a large round box it blurs once. But for
/// the first one it compiles some seven programs, and the page stands still until
/// they are done: a plain page's first menu took a second in Safari's engine on a
/// computer. `paintSoftShadow`, `paintInnerShadow`, `paintSoftBorder`,
/// `RawBoxDecoration` and `RawShapeDecoration` of ui_core look the same and need no
/// blur. It then also names what makes a net of points (`Vertices`) anew when it only
/// moves, as a row does in every frame while its list scrolls: that costs a phone more
/// than drawing it.
///
/// It finds a `MaskFilter.blur` in anything that paints: a painter, a
/// decoration, a render object. A [BoxShadow] with a [BoxShadow.blurRadius]
/// always has a sigma over 0.5, so one is never named.
///
/// ```dart
/// const DesignBlurCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
///
/// Where the screen is meant for a browser as well:
///
/// ```dart
/// const DesignBlurCheck(label: 'Mine', mostOnWeb: 0)
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
///
/// It reads what is painted by painting it once more, on a canvas that only
/// listens. A state that draws a blur of its own (a press, a focus) has to be
/// on the screen. Flutter tells a blur's sigma to one decimal place, so one
/// between two hundredths, 0.475, can go unnoticed.
@immutable
class DesignBlurCheck implements DesignCheck {
  /// A check whose messages name [label].
  const DesignBlurCheck({this.label = '', this.mostOnWeb});

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// How many blurs may be on the screen in a browser; null: they aren't counted.
  final int? mostOnWeb;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    // In a frame, as everything is painted: some paint by the frame's time.
    late DesignReport report;
    (Object, StackTrace)? thrown;
    tester.binding.addPostFrameCallback((_) {
      try {
        report = check(_testedContext(tester, at));
      } on Object catch (error, stack) {
        thrown = (error, stack);
      }
    });
    tester.binding.scheduleFrame();
    await tester.pump();
    if (thrown case (final error, final stack)) {
      Error.throwWithStackTrace(error, stack);
    }
    return report;
  }

  /// Checks everything painted under [context]. A screen that paints by the
  /// frame's time can only be read in a frame, as [DesignChecks.runDesignCheck]
  /// does it.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    // Once further up, as while a page scrolls, and then where it is: some render
    // objects keep the place they were painted at last.
    final moved = mostOnWeb == null
        ? null
        : _heard(root, const Offset(0, -37.3));
    final heard = _heard(root, Offset.zero);
    return DesignReport(label, [
      for (final (box, sigma) in heard.fine)
        '${_casterName(box)} draws a blur of $sigma, which a phone blurs the '
            'long way in every frame: 0.51 looks the same and is drawn quickly',
      if (mostOnWeb case final most? when heard.onWeb.length > most)
        for (final (box, what) in heard.onWeb)
          '${_casterName(box)} blurs $what (${heard.onWeb.length} such blurs, '
              '$most allowed): paintSoftShadow of ui_core needs none',
      if (moved != null)
        for (final box in heard.madeSince(moved))
          '${_casterName(box)} makes a net of points anew when it only moves, as in '
              'every frame while a page scrolls, which costs a phone more than '
              'drawing it: keep the Vertices and move the canvas',
    ]);
  }

  // What [root] paints [by] away from its place.
  static _BlurCanvas _heard(RenderBox root, Offset by) {
    final heard = _BlurCanvas();
    final painting = _BlurContext(heard);
    // A test draws box shadows hard; an app doesn't.
    final hard = debugDisableShadows;
    debugDisableShadows = false;
    try {
      heard.painting = root;
      root.paint(painting, _offsetInLayer(root) + by);
    } finally {
      debugDisableShadows = hard;
      painting.dispose();
    }
    return heard;
  }

  // Where [box] is painted in its layer, so that painting it once more leaves
  // the layers under it where they are.
  static Offset _offsetInLayer(RenderBox box) {
    RenderObject up = box;
    while (!up.isRepaintBoundary && up.parent != null) {
      up = up.parent!;
    }
    return up == box
        ? Offset.zero
        : MatrixUtils.transformPoint(box.getTransformTo(up), Offset.zero);
  }
}

// Paints on [ear], and tells it which render object paints.
class _BlurContext extends TestRecordingPaintingContext {
  _BlurContext(this.ear) : super(ear);

  final _BlurCanvas ear;

  // Held until everything is painted, and by what keeps one after that.
  final List<LayerHandle<Layer>> _handles = [];

  L _hold<L extends Layer>(L layer) {
    _handles.add(LayerHandle<Layer>(layer));
    return layer;
  }

  @override
  void paintChild(RenderObject child, Offset offset) {
    final outer = ear.painting;
    ear.painting = child;
    final at = child.isRepaintBoundary ? Offset.zero : offset;
    child.paint(this, at);
    // The painter of a shape keeps the hard shadows a test's own frames draw: only
    // one made now draws them soft.
    if (child case RenderDecoratedBox(:final ShapeDecoration decoration)
        when decoration.shadows?.isNotEmpty ?? false) {
      decoration.createBoxPainter(() {})
        ..paint(ear, at, child.configuration.copyWith(size: child.size))
        ..dispose();
    }
    ear.painting = outer;
  }

  @override
  OpacityLayer pushOpacity(
    Offset offset,
    int alpha,
    PaintingContextCallback painter, {
    OpacityLayer? oldLayer,
  }) {
    painter(this, offset);
    // The one on the screen stays.
    return oldLayer ?? _hold(OpacityLayer());
  }

  @override
  ColorFilterLayer pushColorFilter(
    Offset offset,
    ColorFilter colorFilter,
    PaintingContextCallback painter, {
    ColorFilterLayer? oldLayer,
  }) {
    painter(this, offset);
    return oldLayer ?? _hold(ColorFilterLayer());
  }

  @override
  void dispose() {
    for (final handle in _handles) {
      handle.layer = null;
    }
    super.dispose();
  }
}

// A canvas that draws nothing and listens for blurs drawn the long way.
class _BlurCanvas implements Canvas {
  RenderObject? painting;

  /// The boxes that draw one, each with its sigma.
  final Set<(RenderBox, String)> fine = {};

  /// All that a browser blurs, each with what it is and what that costs.
  final List<(RenderBox, String)> onWeb = [];

  /// The nets of points, each with what draws it.
  final Map<ui.Vertices, RenderObject?> nets = Map.identity();

  /// The boxes that draw a net which [before] did not draw.
  Set<RenderBox> madeSince(_BlurCanvas before) => {
    for (final MapEntry(key: net, value: from) in nets.entries)
      if (!before.nets.containsKey(net)) ?_boxOf(from),
  };

  static RenderBox? _boxOf(RenderObject? from) {
    RenderObject? box = from;
    while (box != null && box is! RenderBox) {
      box = box.parent;
    }
    return box as RenderBox?;
  }

  @override
  void noSuchMethod(Invocation call) {
    if (call.positionalArguments case [final ui.Vertices net, ...]) {
      nets[net] = painting;
    }
    for (final paint in call.positionalArguments.whereType<Paint>()) {
      final sigma = switch (paint.maskFilter) {
        final filter? => _fineSigma(filter),
        null => null,
      };
      final what = switch (paint.maskFilter) {
        final filter? => _onWeb(call, paint, filter),
        null => null,
      };
      if (sigma == null && what == null) continue;
      final box = _boxOf(painting);
      if (box == null) continue;
      if (sigma != null) fine.add((box, sigma));
      if (what != null) onWeb.add((box, what));
    }
  }

  // What [call] blurs with [filter], and what that costs a browser.
  static String? _onWeb(Invocation call, Paint paint, MaskFilter filter) {
    final told = RegExp(r', (\d+\.\d)\)$').firstMatch('$filter')?[1];
    final sigma = told == null ? 0.0 : double.parse(told);
    if (sigma == 0) return null;
    final box = paint.style == PaintingStyle.stroke
        ? null
        : switch ((call.memberName, call.positionalArguments)) {
            (#drawRect || #drawCircle, _) => RRect.zero,
            (#drawOval, [final Rect rect, _]) => RRect.fromRectXY(
              rect,
              rect.width / 2,
              rect.height / 2,
            ),
            (#drawRRect, [final RRect box, _]) => box.scaleRadii(),
            _ => null,
          };
    const again = 'which a browser does in several passes in every frame';
    if (box == null) return 'an outline that is no round box, $again';
    final r = box.tlRadius;
    final even =
        r.x == r.y && {r, box.trRadius, box.brRadius, box.blRadius}.length == 1;
    final least = 2 * (r.x + 3 * sigma);
    if (even &&
        (r.x == 0 ||
            box.width > least && box.height > least ||
            box.width == box.height && r.x >= box.width / 2)) {
      return 'a shape for which a browser first has to compile programs of their '
          'own, while the page stands still';
    }
    return even
        ? 'a box of ${box.width.toStringAsFixed(0)} by '
              '${box.height.toStringAsFixed(0)}, too small for its corners, $again'
        : 'a box whose corners differ, $again';
  }

  @override
  int getSaveCount() => 1;

  @override
  Float64List getTransform() => Matrix4.identity().storage;

  @override
  Rect getLocalClipBounds() => Rect.largest;

  @override
  Rect getDestinationClipBounds() => Rect.largest;

  // [filter]'s sigma where it is over 0 and at most 0.5. A mask filter tells
  // its sigma in words alone, to one decimal place; past that, it equals the
  // filter made with the same one.
  static String? _fineSigma(MaskFilter filter) {
    final told = RegExp(r', (\d+\.\d)\)$').firstMatch('$filter')?[1];
    if (told == null || double.parse(told) > 0.5) return null;
    bool isOf(double sigma) => BlurStyle.values.any(
      (style) => filter == MaskFilter.blur(style, sigma),
    );
    if (isOf(0)) return null;
    for (var hundredths = 1; hundredths <= 50; hundredths++) {
      // A paint keeps it in single precision.
      final sigma = hundredths / 100;
      if (isOf(Float32List.fromList([sigma]).single)) return '$sigma';
    }
    return told == '0.5' ? null : 'about $told';
  }
}
