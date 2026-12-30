import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';

/// What a [MinimalPlaceholderImage] stands for, which gives it its icon.
enum MinimalMediaKind {
  /// Something to eat or drink.
  food,

  /// A journey or a place to stay.
  travel,

  /// Something to buy.
  product,

  /// A room or a house.
  interior,

  /// Nothing in particular.
  abstract,

  /// A person.
  avatar,

  /// Sport.
  athletic,

  /// An event.
  event,

  /// Nature.
  nature,
}

/// A drawn picture for a place where a photo is still missing. The same [kind]
/// and [index] always give the same one.
///
/// ```dart
/// MinimalPlaceholderImage(MinimalMediaKind.product, 3)
/// ```
@immutable
class MinimalPlaceholderImage {
  /// The drawn picture [index] of [kind].
  const MinimalPlaceholderImage(this.kind, this.index);

  /// What it stands for.
  final MinimalMediaKind kind;

  /// Which one it is; they differ a little in their grey.
  final int index;
}

/// A picture with a thin border: a photo with [MinimalMedia.photo], or a drawn
/// one until there is a photo.
///
/// A screen reader skips it unless it has a [semanticLabel].
///
/// ```dart
/// MinimalMedia.photo(AssetImage('assets/bakery.jpg'), height: 180)
/// ```
class MinimalMedia extends StatelessWidget {
  /// The drawn picture [src].
  const MinimalMedia(
    MinimalPlaceholderImage this.src, {
    super.key,
    this.width,
    this.height,
    this.radius,
    this.shape,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.style,
  }) : photo = null;

  /// The photo [photo]. The [placeholder] shows while it loads and when it
  /// can't be loaded.
  const MinimalMedia.photo(
    ImageProvider this.photo, {
    super.key,
    MinimalPlaceholderImage? placeholder,
    this.width,
    this.height,
    this.radius,
    this.shape,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.style,
  }) : src = placeholder;

  /// The drawn picture; for a photo, the one that shows until it is loaded, or
  /// a plain one when null.
  final MinimalPlaceholderImage? src;

  /// The photo; null for a drawn picture.
  final ImageProvider? photo;

  /// The placeholder of a photo that gives none.
  static const _quiet = MinimalPlaceholderImage(MinimalMediaKind.abstract, 0);

  /// Its width; null uses the whole width.
  final double? width;

  /// Its height; null leaves it to the parent.
  final double? height;

  /// The radius of its corners. A [shape] wins over it; when both are null, the
  /// style's.
  final double? radius;

  /// Its shape; when null, [radius] or the style's.
  final OutlinedBorder? shape;

  /// How a photo fills the space. A drawn picture always fills it.
  final BoxFit fit;

  /// What the picture shows, for a screen reader; null when it doesn't matter.
  final String? semanticLabel;

  /// Its style, over [MinimalComponentThemes.media]. `backgroundColor` is
  /// behind the picture.
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle`, `iconSize`,
  /// `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final Widget content;
    if (photo case final picture?) {
      final standIn = _Placeholder(src: src ?? _quiet, tokens: t);
      content = Image(
        image: picture,
        fit: fit,
        frameBuilder: (context, child, frame, sync) =>
            frame == null && !sync ? standIn : child,
        errorBuilder: (context, error, stack) => standIn,
      );
    } else {
      content = _Placeholder(src: src!, tokens: t);
    }
    final so = RawStyleOf([style, t.components.media], const {});
    final r = radius;
    final frame =
        shape ??
        (r == null
            ? so.outlineOr(t, RawCorner.small, t.shapes.small)
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(r)));
    final box = so.boxConstraints();
    final image = Container(
      // Under LOOSE horizontal constraints — what a Stack hands its
      // non-positioned children, and what a CrossAxisAlignment.start column
      // hands its own — an unstated width means the width the caller has,
      // which is what every full-bleed register asks for.
      width: width ?? double.infinity,
      height: height,
      constraints: box == const BoxConstraints() ? null : box,
      clipBehavior: Clip.antiAlias,
      decoration: minimalFrame(
        frame.copyWith(side: BorderSide.none),
        fill: so.backgroundColor,
        shadows: so.lift(t, null),
      ),
      // The hairline sits over the picture, so a photograph and a
      // placeholder share one edge with the page's other objects.
      foregroundDecoration: minimalFrame(
        frame,
        side: so.side ?? minimalLineSide(so.sideColor ?? t.border, t.hairline),
      ),
      child: content,
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: image);
    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(child: image),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<MinimalPlaceholderImage>(
          'src',
          src,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ImageProvider>('photo', photo, defaultValue: null),
      )
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(EnumProperty<BoxFit>('fit', fit, defaultValue: BoxFit.cover))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The drawn picture: a grey with thin lines, and an icon when it is small.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.src, required this.tokens});

  final MinimalPlaceholderImage src;
  final MinimalThemeData tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final dark = !t.isLightAppearance;
    final seed = (src.kind.index * 53 + src.index * 29) % 3;
    // The quiet fill, or one or two steps on toward the well: close to the
    // ground in both appearances, so a placeholder never shouts over the
    // content beside it.
    final fill = Color.lerp(t.muted, t.sunken, seed / 2)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        // The glyph helps a small tile read as imagery; on a hero-sized
        // fill it reads as a broken image, so large fills stay bare.
        final large =
            constraints.maxWidth >= 110 || constraints.maxHeight >= 110;
        return DecoratedBox(
          decoration: BoxDecoration(color: fill),
          child: CustomPaint(
            painter: _Hatch(t.foreground.withValues(alpha: dark ? 0.06 : 0.05)),
            // Bare, the hatch takes the box it is given (nothing along an
            // unbounded axis, as a childless Container would).
            size: Size(
              constraints.hasBoundedWidth ? constraints.maxWidth : 0,
              constraints.hasBoundedHeight ? constraints.maxHeight : 0,
            ),
            child: large
                ? null
                : Center(
                    child: MinimalIcon(
                      switch (src.kind) {
                        MinimalMediaKind.food => LucideIcons.utensils,
                        MinimalMediaKind.travel => LucideIcons.plane,
                        MinimalMediaKind.product => LucideIcons.package,
                        MinimalMediaKind.interior => LucideIcons.house,
                        MinimalMediaKind.abstract => LucideIcons.shapes,
                        MinimalMediaKind.avatar => LucideIcons.user,
                        MinimalMediaKind.athletic => LucideIcons.dumbbell,
                        MinimalMediaKind.event => LucideIcons.calendar,
                        MinimalMediaKind.nature => LucideIcons.leaf,
                      },
                      size: MinimalIconSize.i18,
                      color: t.textTertiary,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

/// Thin diagonal lines, [_pitch] apart.
class _Hatch extends CustomPainter {
  const _Hatch(this.color);

  final Color color;

  static const double _pitch = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += _pitch) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hatch oldDelegate) => color != oldDelegate.color;
}
