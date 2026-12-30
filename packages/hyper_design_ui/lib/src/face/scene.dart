import 'dart:ui' as ui show Vertices;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../first_use.dart';
import '../theme/theme.dart';
import 'bend.dart';

/// The ground of a page in place of the look's grey: a picture, or a colour.
///
/// With a [shade] everything on it is glass of that colour, as on a weather
/// page. Without one the page keeps its light or dark look over the [picture],
/// as a gallery does.
///
/// {@category Surfaces}
@immutable
class HyperBackdrop with Diagnosticable {
  /// A ground of [picture], or of [shade] alone.
  const HyperBackdrop({this.shade, this.picture})
    : assert(shade != null || picture != null, 'A ground needs one of them.');

  /// A deep colour out of the picture, on which white words are read. Cards,
  /// bars and menus are glass tinted with it; null for the look's own glass.
  final Color? shade;

  /// What fills the page: an image, a gradient, a painter of the app's own. A
  /// screen reader passes over it.
  final Widget? picture;

  @override
  bool operator ==(Object other) =>
      other is HyperBackdrop &&
      other.shade == shade &&
      other.picture == picture;

  @override
  int get hashCode => Object.hash(shade, picture);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('shade', shade));
  }
}

/// A page on a ground of its own, as a weather page or a player is.
///
/// Everything in [child] is glass by itself: cards, buttons, fields, chips,
/// segments, switches, sliders and charts, with white words, and white where a
/// plain page has the accent. A new [backdrop] comes in slowly over the old
/// one; without one, [child] stands on a plain page, in another scene too.
///
/// ```dart
/// HyperScene(
///   backdrop: HyperBackdrop(
///     shade: const Color(0xFF2A4C80),
///     picture: Image.asset('assets/sky.webp', fit: BoxFit.cover),
///   ),
///   child: const Weather(),
/// )
/// ```
///
/// {@category Surfaces}
class HyperScene extends StatelessWidget {
  /// [child] on [backdrop].
  const HyperScene({super.key, required this.backdrop, required this.child});

  /// The ground; null for the look's plain page.
  final HyperBackdrop? backdrop;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) => HyperSceneTheme(
    backdrop: backdrop,
    child: HyperGrounded(backdrop: backdrop, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HyperBackdrop>('backdrop', backdrop));
  }
}

/// The look of what stands on [backdrop]. Not exported.
class HyperSceneTheme extends StatefulWidget {
  /// Gives [child] the look for [backdrop].
  const HyperSceneTheme({
    super.key,
    required this.backdrop,
    required this.child,
  });

  /// The ground; null for the look as it is.
  final HyperBackdrop? backdrop;

  /// What stands on it.
  final Widget child;

  @override
  State<HyperSceneTheme> createState() => _HyperSceneThemeState();
}

class _HyperSceneThemeState extends State<HyperSceneTheme> {
  // The theme this one was made from, and the one made.
  HyperThemeData? _plain, _scene;
  Color? _shade;

  HyperThemeData _on(HyperThemeData plain, Color? shade) {
    final known = _scene;
    if (known != null && plain == _plain && shade == _shade) return known;
    _plain = plain;
    _shade = shade;
    return _scene = plain.onScene(shade);
  }

  @override
  Widget build(BuildContext context) {
    final backdrop = widget.backdrop;
    final here = HyperTheme.of(context);
    final outer = context.dependOnInheritedWidgetOfExactType<_Plain>();
    final plain = here == outer?.scene ? outer!.plain : here;
    final data = backdrop == null ? plain : _on(plain, backdrop.shade);
    return AnnotatedRegion(
      value: backdrop?.shade != null || plain.colors.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: HyperTheme(
        data: data,
        child: _Plain(plain: plain, scene: data, child: widget.child),
      ),
    );
  }
}

/// Where a route opened from [context] takes its themes: outside the scene
/// [context] stands in, which makes a theme of its own of the one round it, and
/// what that scene stands on. Not exported.
({BuildContext from, HyperBackdrop? backdrop}) hyperThemesFrom(
  BuildContext context,
) {
  var from = context;
  var inScene = false;
  HyperSceneTheme? scene;
  context.visitAncestorElements((element) {
    switch (element.widget) {
      case _Plain():
        inScene = true;
      case final HyperSceneTheme nearest:
        scene ??= nearest;
        from = element;
        inScene = false;
      // A theme an app gave a part of its page.
      case HyperTheme() when !inScene:
        return false;
    }
    return true;
  });
  return (from: from, backdrop: scene?.backdrop);
}

// The look before a scene changed it, for a page in it that is plain again.
class _Plain extends InheritedWidget {
  const _Plain({
    required this.plain,
    required this.scene,
    required super.child,
  });

  final HyperThemeData plain, scene;

  @override
  bool updateShouldNotify(_Plain old) =>
      plain != old.plain || scene != old.scene;
}

/// [child] on its ground: [backdrop], which comes in slowly over the one
/// before. Not exported.
class HyperGrounded extends StatefulWidget {
  /// Paints [backdrop] behind [child].
  const HyperGrounded({
    super.key,
    required this.backdrop,
    this.paints = true,
    this.place,
    this.picture,
    required this.child,
  });

  /// The ground; null for the look's plain page.
  final HyperBackdrop? backdrop;

  /// Whether it is painted here; false where only the pieces in [child] have
  /// to know of it, and each page brings its own.
  final bool paints;

  /// Which page [child] is. Another page has its ground at once: the two go
  /// past each other whole.
  final Object? place;

  /// Where the ground is kept, when another keeps it.
  final HyperPicture? picture;

  /// What stands on it.
  final Widget child;

  @override
  State<HyperGrounded> createState() => _HyperGroundedState();
}

class _HyperGroundedState extends State<HyperGrounded> {
  late final HyperPicture? _own = widget.picture == null
      ? HyperPicture()
      : null;
  HyperPicture get _picture => _own ?? widget.picture!;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _tell() {
    final backdrop = widget.backdrop;
    if (backdrop != null && widget.paints) {
      HyperFirstUse.sceneIn(context, backdrop, _picture);
    }
  }

  @override
  void initState() {
    super.initState();
    _tell();
  }

  @override
  void didUpdateWidget(HyperGrounded old) {
    super.didUpdateWidget(old);
    _tell();
    if (old.backdrop != null && old.backdrop != widget.backdrop) _before = null;
  }

  // The colour of the plain page the ground came in over.
  Color? _before;

  RenderBox? _box() => context.findRenderObject() as RenderBox?;

  // The edges that bend a picture come and go with it.
  static Widget _fades(Widget child, Animation<double> way) => FadeTransition(
    key: ValueKey<Key?>(child.key),
    opacity: way,
    child: child is HyperKept
        ? HyperKept(
            key: child.key,
            picture: child.picture,
            fade: way,
            child: child.child,
          )
        : child,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final backdrop = widget.backdrop;
      if (backdrop == null) _before = HyperTheme.of(context).colors.page;
      _picture.before = _before;
      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: AnimatedSwitcher(
                key: ValueKey(widget.place),
                duration: rawReduceMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                // Soon thin: the words of a plain page already stand on it.
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: _fades,
                layoutBuilder: (now, before) =>
                    Stack(fit: StackFit.expand, children: [...before, ?now]),
                child: backdrop == null || !widget.paints
                    ? null
                    : HyperKept(
                        key: ValueKey(backdrop),
                        picture: _picture,
                        child: ColoredBox(
                          color:
                              backdrop.shade ??
                              HyperTheme.of(context).colors.page,
                          child: backdrop.picture ?? const SizedBox.expand(),
                        ),
                      ),
              ),
            ),
          ),
          _Ground(
            backdrop: backdrop,
            size: box.biggest,
            scene: _box,
            picture: _picture,
            child: widget.child,
          ),
        ],
      );
    },
  );
}

// The ground, for what paints a piece of it again.
class _Ground extends InheritedWidget {
  const _Ground({
    required this.backdrop,
    required this.size,
    required this.scene,
    required this.picture,
    required super.child,
  });

  final HyperBackdrop? backdrop;
  final Size size;
  final RenderBox? Function() scene;
  final HyperPicture picture;

  @override
  bool updateShouldNotify(_Ground old) =>
      backdrop != old.backdrop || size != old.size;
}

/// The picture right behind [context] and the box it fills; null on a plain
/// page, on one colour, and where the piece [under] it lies between the two.
/// Not exported.
(HyperPicture, RenderBox? Function())? hyperPictureOf(
  BuildContext context, {
  BuildContext? under,
}) {
  final at = context.getElementForInheritedWidgetOfExactType<_Ground>();
  if (at == null) return null;
  final ground = context.dependOnInheritedWidgetOfExactType<_Ground>()!;
  if (ground.backdrop?.picture == null) return null;
  if (under != null && (under as Element).depth > at.depth) return null;
  return (ground.picture, ground.scene);
}

/// Whether the page at [context] has a ground of its own. Not exported.
bool hyperHasGround(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Ground>()?.backdrop != null;

/// A piece that floats over a scene, in the look for [backdrop]; in the plain one
/// while [isOff], where a plain page lies between the two. Not exported.
class HyperOffScene extends StatelessWidget {
  /// Gives [child] the look for what is behind it.
  const HyperOffScene({
    super.key,
    required this.isOff,
    required this.backdrop,
    required this.child,
  });

  /// Whether a plain page lies over the scene.
  final bool isOff;

  /// The scene's ground.
  final HyperBackdrop? backdrop;

  /// The piece.
  final Widget child;

  static final HyperPicture _none = HyperPicture();

  @override
  Widget build(BuildContext context) {
    final ground = context.dependOnInheritedWidgetOfExactType<_Ground>();
    final isPlain = isOff || ground == null;
    return HyperSceneTheme(
      backdrop: isOff ? null : backdrop,
      child: _Ground(
        backdrop: isPlain ? null : ground.backdrop,
        size: isPlain ? Size.zero : ground.size,
        scene: isPlain ? () => null : ground.scene,
        picture: isPlain ? _none : ground.picture,
        child: child,
      ),
    );
  }
}

/// The piece of the scene's ground that lies behind it, painted again and as
/// strong as [fades] says: what a page goes under at its bar. Not exported.
class HyperGroundSlice extends StatelessWidget {
  /// The piece behind it.
  const HyperGroundSlice({super.key, required this.fades});

  /// How much of it is there, by the alpha of its colours, from the top to the
  /// foot.
  final LinearGradient fades;

  @override
  Widget build(BuildContext context) {
    final ground = context.dependOnInheritedWidgetOfExactType<_Ground>();
    final backdrop = ground?.backdrop;
    if (ground == null || backdrop == null || !ground.size.isFinite) {
      return const SizedBox.expand();
    }
    final shade = backdrop.shade ?? HyperTheme.of(context).colors.page;
    // Cut round the mask too: a browser masks a drawing as large as the whole
    // window otherwise, for this strip of it.
    final masked = ClipRect(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: fades.createShader,
        child: _Slice(
          scene: ground.scene,
          extent: ground.size,
          child: ExcludeSemantics(
            child: ColoredBox(
              color: shade,
              child: backdrop.picture ?? const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    if (!RawBackdropScope.shares) return masked;
    if (backdrop.picture == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: fades.begin,
            end: fades.end,
            colors: [
              for (final color in fades.colors)
                shade.withValues(alpha: color.a),
            ],
            stops: fades.stops,
          ),
        ),
        child: const SizedBox.expand(),
      );
    }
    return _Fading(
      fades: fades,
      scene: ground.scene,
      extent: ground.size,
      picture: ground.picture,
      child: masked,
    );
  }
}

// The slice drawn out of the ground's picture once that is there, and [child]
// until then. In a browser a mask is a drawing of its own, made anew in every
// frame, and once more for each pane of glass over it. This needs none.
class _Fading extends SingleChildRenderObjectWidget {
  const _Fading({
    required this.fades,
    required this.scene,
    required this.extent,
    required this.picture,
    super.child,
  });

  final LinearGradient fades;
  final RenderBox? Function() scene;
  final Size extent;
  final HyperPicture picture;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFading(this);

  @override
  void updateRenderObject(BuildContext context, _RenderFading renderObject) =>
      renderObject.of = this;
}

class _RenderFading extends RenderProxyBox {
  _RenderFading(this._of);

  _Fading _of;
  set of(_Fading to) {
    final from = _of;
    _of = to;
    if (attached && to.picture != from.picture) {
      from.picture.removeListener(markNeedsPaint);
      to.picture.addListener(markNeedsPaint);
    }
    if (to.fades != from.fades ||
        to.extent != from.extent ||
        to.picture != from.picture) {
      markNeedsPaint();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _of.picture.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _of.picture.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final image = _of.picture.image, ground = _of.scene();
    if (image == null || ground == null || !ground.attached) {
      super.paint(context, offset);
      return;
    }
    final at =
        offset -
        MatrixUtils.transformPoint(getTransformTo(ground), Offset.zero);
    final box = offset & size, fades = _of.fades;
    final points = ui.Vertices(
      VertexMode.triangleStrip,
      [
        for (final stop in fades.stops!)
          for (final x in [box.left, box.right])
            Offset(x, box.top + box.height * stop),
      ],
      colors: [
        for (final color in fades.colors) ...[color, color],
      ],
    );
    context.canvas.drawVertices(
      points,
      // The picture, as strong as the points are.
      BlendMode.srcIn,
      Paint()
        ..shader = ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          (Matrix4.translationValues(at.dx, at.dy, 0)..scaleByDouble(
                _of.extent.width / image.width,
                _of.extent.height / image.height,
                1,
                1,
              ))
              .storage,
          filterQuality: FilterQuality.low,
        ),
    );
    points.dispose();
  }
}

class _Slice extends SingleChildRenderObjectWidget {
  const _Slice({required this.scene, required this.extent, super.child});

  final RenderBox? Function() scene;
  final Size extent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSlice(scene, extent);

  @override
  void updateRenderObject(BuildContext context, _RenderSlice renderObject) =>
      renderObject
        ..scene = scene
        ..extent = extent;
}

class _RenderSlice extends RenderProxyBox {
  _RenderSlice(this.scene, this._extent);

  RenderBox? Function() scene;

  Size _extent;
  set extent(Size value) {
    if (value == _extent) return;
    _extent = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    child?.layout(BoxConstraints.tight(_extent));
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final ground = scene();
    final child = this.child;
    if (ground == null || !ground.attached || child == null) return;
    final at = MatrixUtils.transformPoint(getTransformTo(ground), Offset.zero);
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) => context.paintChild(child, offset - at),
      oldLayer: layer as ClipRectLayer?,
    );
  }
}
