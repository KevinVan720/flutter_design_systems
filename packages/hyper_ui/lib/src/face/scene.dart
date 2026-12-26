import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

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
/// one; without one, [child] stands on a plain page.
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
class HyperScene extends StatefulWidget {
  /// [child] on [backdrop].
  const HyperScene({super.key, required this.backdrop, required this.child});

  /// The ground; null for the look's plain page.
  final HyperBackdrop? backdrop;

  /// The page.
  final Widget child;

  @override
  State<HyperScene> createState() => _HyperSceneState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<HyperBackdrop>('backdrop', backdrop));
  }
}

class _HyperSceneState extends State<HyperScene> {
  // The theme this one was made from, and the one made.
  HyperThemeData? _plain, _scene;
  Color? _shade;
  final HyperPicture _picture = HyperPicture();

  @override
  void dispose() {
    _picture.dispose();
    super.dispose();
  }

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
    final plain = HyperTheme.of(context);
    final page = LayoutBuilder(
      builder: (context, box) => _page(plain, backdrop, box.biggest),
    );
    return AnnotatedRegion(
      value: backdrop?.shade != null || plain.colors.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: page,
    );
  }

  Widget _page(HyperThemeData plain, HyperBackdrop? backdrop, Size size) =>
      Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: AnimatedSwitcher(
                duration: rawReduceMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                layoutBuilder: (now, before) =>
                    Stack(fit: StackFit.expand, children: [...before, ?now]),
                child: backdrop == null
                    ? null
                    : HyperKept(
                        key: ValueKey(backdrop),
                        picture: _picture,
                        child: ColoredBox(
                          color: backdrop.shade ?? plain.colors.page,
                          child: backdrop.picture ?? const SizedBox.expand(),
                        ),
                      ),
              ),
            ),
          ),
          HyperTheme(
            data: backdrop == null ? plain : _on(plain, backdrop.shade),
            child: _Ground(
              backdrop: backdrop,
              size: size,
              scene: _box,
              picture: _picture,
              child: widget.child,
            ),
          ),
        ],
      );

  RenderBox? _box() => context.findRenderObject() as RenderBox?;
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
