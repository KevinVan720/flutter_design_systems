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

  /// What stands on it.
  final Widget child;

  @override
  State<HyperGrounded> createState() => _HyperGroundedState();
}

class _HyperGroundedState extends State<HyperGrounded> {
  final HyperPicture _picture = HyperPicture();

  @override
  void dispose() {
    _picture.dispose();
    super.dispose();
  }

  void _tell() {
    final backdrop = widget.backdrop;
    if (backdrop != null && widget.paints) {
      HyperFirstUse.sceneIn(context, backdrop);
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

/// The piece of the scene's ground that lies behind it, painted again: what a
/// page goes under at its bar. Not exported.
class HyperGroundSlice extends StatelessWidget {
  /// The piece behind it.
  const HyperGroundSlice({super.key});

  @override
  Widget build(BuildContext context) {
    final ground = context.dependOnInheritedWidgetOfExactType<_Ground>();
    final backdrop = ground?.backdrop;
    if (ground == null || backdrop == null || !ground.size.isFinite) {
      return const SizedBox.expand();
    }
    return _Slice(
      scene: ground.scene,
      extent: ground.size,
      child: ExcludeSemantics(
        child: ColoredBox(
          color: backdrop.shade ?? HyperTheme.of(context).colors.page,
          child: backdrop.picture ?? const SizedBox.expand(),
        ),
      ),
    );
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
