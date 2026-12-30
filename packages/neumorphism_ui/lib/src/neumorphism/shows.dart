// People on small moulded round caps, with names carried through image failures.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawLinearGradient, paintSoftShadow;

import 'controls.dart';
import 'frames.dart';
import 'component_themes.dart';
import 'shapes.dart';
import 'helpers/geometry.dart' show neumorphicStrokePaint;
import 'helpers/part_layout.dart';
import 'localizations.dart';
import 'theme.dart';
import 'helpers/moulded.dart';

String _initials(String value) => value.characters.take(3).toString();

// The width two letters are given in [words] at the reader's text size: the same for every pair, so faces of one size
// are one size whatever their letters.
double _lettersWidth(BuildContext context, TextStyle words) =>
    1.75 * MediaQuery.textScalerOf(context).scale(words.fontSize ?? 12);

// A face's diameter: its [size], and with larger text as much more as the letters need.
double _diameter(BuildContext context, TextStyle words, double size) =>
    math.max(size, _lettersWidth(context, words) + math.min(16, size - 21));

// Letters wider than most, or three of them, are drawn a little smaller where the face has no room for them. A
// [radius] keeps their corners inside a round of that size.
Widget _letters(String letters, TextStyle words, {double? radius}) => Center(
  child: Builder(
    builder: (context) {
      final text = FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          letters,
          maxLines: 1,
          style: words,
          // A count is a number with its sign: it reads "+3" in either direction.
          textDirection: letters.startsWith('+') ? TextDirection.ltr : null,
        ),
      );
      if (radius == null) return text;
      // Half as tall as a capital.
      final half =
          MediaQuery.textScalerOf(context).scale(words.fontSize ?? 12) * .35;
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 2 * math.sqrt(math.max(0, radius * radius - half * half)),
        ),
        child: text,
      );
    },
  ),
);

/// An avatar: the picture of a person in a circle, or their initials if there is none.
///
/// ```dart
/// NeumorphicAvatar('NW', name: 'Nia Walker', image: NetworkImage(url))
/// ```
class NeumorphicAvatar extends StatelessWidget {
  /// An avatar with [initials].
  const NeumorphicAvatar(
    this.initials, {
    super.key,
    this.image,
    this.size = 40,
    this.selected = false,
    this.name,
    this.style,
  }) : assert(size > 0);

  /// The style; it overrides [NeumorphicThemeData.avatarStyle].
  final NeumorphicStyle? style;

  /// The initials, shown without an image or if it can't be loaded.
  final String initials;

  /// The picture; null shows the initials.
  final ImageProvider? image;

  /// The width and height. They grow with the user's text size, so that the initials fit.
  final double size;

  /// Whether it is selected.
  final bool selected;

  /// The name for a screen reader; null reads the initials.
  final String? name;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final letters = _initials(initials);
    final states = {if (selected) WidgetState.selected};
    final look = neumorphicStyleOf([style, t.avatarStyle], states);
    final words = t.textTheme.micro
        .copyWith(fontWeight: FontWeight.w700, color: t.colors.text)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final width = _lettersWidth(context, words);
    var diameter = [
      _diameter(context, words, size),
      look.minimumSize?.width ?? 0,
      look.minimumSize?.height ?? 0,
    ].reduce(math.max);
    var shape = look.shape;
    final padding =
        look.padding(Directionality.of(context)) ??
        EdgeInsets.all(selected ? 4 : 3);
    if (shape is NeumorphicCircleBorder) {
      diameter = math.max(
        diameter,
        (width + math.max(padding.horizontal, padding.vertical)) * math.sqrt2,
      );
    } else if (shape != null) {
      final inset = shape.dimensions.resolve(Directionality.of(context));
      diameter = math.max(
        diameter,
        math.max(
          width + padding.horizontal + inset.horizontal,
          width + padding.vertical + inset.vertical,
        ),
      );
    }
    // An app's size wins where its style gives one, and its most caps the face.
    final given = neumorphicSizeOf(look, Size.square(diameter));
    diameter = math.max(given.width, given.height);
    if (shape is NeumorphicBorder) shape = shape.fit(Size.square(diameter));
    final fallback = _letters(letters, words);
    final portrait = image == null
        ? fallback
        : ClipPath(
            clipper: ShapeBorderClipper(
              shape: shape ?? NeumorphicCircleBorder(diameter: diameter),
            ),
            child: Image(
              image: image!,
              fit: BoxFit.cover,
              width: diameter,
              height: diameter,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              frameBuilder: (context, picture, frame, synchronous) =>
                  frame == null ? fallback : picture,
              errorBuilder: (context, error, stack) => fallback,
            ),
          );
    return Semantics(
      image: true,
      label: name ?? initials,
      selected: selected,
      child: ExcludeSemantics(
        child: neumorphicOwnSize(
          width: diameter,
          height: diameter,
          child: NeumorphicSurface(
            style: style,
            themeStyle: t.avatarStyle,
            shape: shape,
            states: states,
            padding: padding,
            cast: selected
                ? NeumorphicSurfaceLevel.groove
                : NeumorphicSurfaceLevel.part,
            round: true,
            outlined: true,
            child: portrait,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initials', initials))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: false),
      )
      ..add(StringProperty('name', name, defaultValue: null));
  }
}

/// A person in a [NeumorphicAvatarGroup].
@immutable
class NeumorphicFace {
  /// A person with [initials].
  const NeumorphicFace(this.initials, {this.name, this.image});

  /// The initials, shown without an image or if it can't be loaded.
  final String initials;

  /// The name for a screen reader; null reads the initials.
  final String? name;

  /// The picture; null shows the initials.
  final ImageProvider? image;
}

/// The avatars of several people in one group, with the number of those that aren't shown. With [onPressed] the whole
/// group can be pressed.
///
/// ```dart
/// NeumorphicAvatarGroup(const [NeumorphicFace('NW', name: 'Nia Walker'), NeumorphicFace('AK', name: 'Amir Khan')])
/// ```
class NeumorphicAvatarGroup extends StatelessWidget {
  /// A group with the people in [faces].
  const NeumorphicAvatarGroup(
    this.faces, {
    super.key,
    this.focusNode,
    this.autofocus = false,
    this.most = 4,
    this.total,
    this.size = 36,
    this.semanticLabel,
    this.onPressed,
    this.style,
  }) : assert(most >= 0),
       assert(size > 0);

  /// The style; it overrides [NeumorphicThemeData.avatarStyle]. The group keeps its own outline, so `shape` does
  /// nothing.
  final NeumorphicStyle? style;

  /// The people, in order.
  final List<NeumorphicFace> faces;

  /// The most avatars that it shows.
  final int most;

  /// How many people there are, if that is more than in [faces].
  final int? total;

  /// The width and height of an avatar. They grow with the user's text size, so that the initials fit.
  final double size;

  /// The name for a screen reader; null reads the names of the people.
  final String? semanticLabel;

  /// Called when it is pressed, such as to show all people; null for a group that can't be pressed.
  final VoidCallback? onPressed;

  /// The distance between two avatars, as a share of their width.
  static const double step = .85;

  /// The space between a picture and the edge of its circle.
  static const double inset = 3;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final all = math.max(faces.length, total ?? 0);
    if (all == 0) return const SizedBox.shrink();
    final words = NeumorphicLocalizations.of(context);
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([style, t.avatarStyle], const {});
    final shown = faces.take(most).toList();
    final rest = all - shown.length;
    final count = '+${words.formatNumber(rest, maximumFractionDigits: 0)}';
    final letters = t.textTheme.micro
        .copyWith(fontWeight: FontWeight.w700, color: t.colors.text)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final diameter = [
      _diameter(context, letters, size),
      look.minimumSize?.width ?? 0,
      look.minimumSize?.height ?? 0,
    ].reduce(math.max);
    final length = shown.length + (rest > 0 ? 1 : 0);
    final cluster = _ClusterBorder(
      count: length,
      diameter: diameter,
      step: diameter * step,
      fillet: diameter / 5,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final names = [
      for (final f in faces) f.name ?? f.initials,
      if (all > faces.length)
        '+${words.formatNumber(all - faces.length, maximumFractionDigits: 0)}',
    ].join(', ');
    // Each picture on its own lobe: a circle in from the rim, clear of the neck to the next lobe.
    final picture = length < 2
        ? diameter / 2 - inset
        : math.min(diameter / 2 - inset, cluster.step / 2 - inset / 2);
    // Initials have no edge to keep off the rim: they take the lobe up to a pixel from its neck.
    final lobe = length < 2 ? picture : math.max(picture, cluster.step / 2 - 1);
    Widget bump(int i, String initials, ImageProvider? image) {
      final own = image == null ? lobe : picture;
      final fallback = _letters(initials, letters, radius: own);
      return Positioned(
        left: cluster.centre(i, rtl) - own,
        top: diameter / 2 - own,
        width: 2 * own,
        height: 2 * own,
        child: ClipOval(
          child: image == null
              ? fallback
              : Image(
                  image: image,
                  fit: BoxFit.cover,
                  width: 2 * own,
                  height: 2 * own,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                  frameBuilder: (context, picture, frame, synchronous) =>
                      frame == null ? fallback : picture,
                  errorBuilder: (context, error, stack) => fallback,
                ),
        ),
      );
    }

    Widget group = neumorphicOwnSize(
      width: cluster.width,
      height: diameter,
      child: NeumorphicSurface(
        style: style,
        themeStyle: t.avatarStyle,
        shape: cluster,
        cast: NeumorphicSurfaceLevel.part,
        outlined: true,
        child: CustomPaint(
          painter: _Creases(
            cluster,
            t.colors,
            rtl: rtl,
            flat: NeumorphicFlatScope.of(context),
            edge: t.highContrast,
          ),
          child: Stack(
            children: [
              for (var i = 0; i < shown.length; i++)
                bump(i, _initials(shown[i].initials), shown[i].image),
              if (rest > 0) bump(shown.length, count, null),
            ],
          ),
        ),
      ),
    );
    group = ExcludeSemantics(child: group);
    if (onPressed != null) {
      return NeumorphicTap(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: semanticLabel ?? names,
        shape: cluster,
        child: group,
      );
    }
    return Semantics(
      container: true,
      label: semanticLabel ?? names,
      child: group,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicFace>('faces', faces))
      ..add(IntProperty('most', most, defaultValue: 4))
      ..add(IntProperty('total', total, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 36))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// The outline of a group: circles in a row that run into each other.
class _ClusterBorder extends OutlinedBorder {
  const _ClusterBorder({
    super.side,
    required this.count,
    required this.diameter,
    required this.step,
    required this.fillet,
  });
  final int count;
  final double diameter, step, fillet;

  double get width => diameter + step * (count - 1);

  /// The centre of circle [i], the first at the start.
  double centre(int i, bool rtl) {
    final x = diameter / 2 + step * i;
    return rtl ? width - x : x;
  }

  /// How far the centres of the small curves between two circles are from the middle line.
  double get _lift {
    final reach = diameter / 2 + fillet;
    return math.sqrt(math.max(0, reach * reach - step * step / 4));
  }

  /// The angle at which such a curve meets its circles.
  double get meet => math.atan2(_lift, step / 2);

  /// Half the height of the group between two circles.
  double get neck => _lift - fillet;

  Path _outline(Rect rect, double into) {
    final r = diameter / 2 - into, f = fillet + into;
    final y = rect.center.dy;
    Rect bump(int i) => Rect.fromCircle(
      center: Offset(rect.left + diameter / 2 + step * i, y),
      radius: r,
    );
    if (count < 2) return Path()..addOval(bump(0));
    Rect neck(int i, double side) => Rect.fromCircle(
      center: Offset(
        rect.left + diameter / 2 + step * (i + .5),
        y + side * _lift,
      ),
      radius: f,
    );
    final a = meet;
    final path = Path()..arcTo(bump(0), a, 2 * math.pi - 2 * a, true);
    for (var i = 0; i < count - 1; i++) {
      path.arcTo(neck(i, -1), math.pi - a, 2 * a - math.pi, false);
      final last = i + 2 == count;
      path.arcTo(
        bump(i + 1),
        a - math.pi,
        last ? 2 * math.pi - 2 * a : math.pi - 2 * a,
        false,
      );
    }
    for (var i = count - 2; i >= 0; i--) {
      path.arcTo(neck(i, 1), -a, 2 * a - math.pi, false);
      if (i > 0) path.arcTo(bump(i), a, math.pi - 2 * a, false);
    }
    return path..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _outline(rect, 0);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _outline(rect, side.strokeInset);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_outline(rect, side.width / 2), side.toPaint());
  }

  @override
  _ClusterBorder copyWith({BorderSide? side}) => _ClusterBorder(
    side: side ?? this.side,
    count: count,
    diameter: diameter,
    step: step,
    fillet: fillet,
  );

  @override
  _ClusterBorder scale(double t) => _ClusterBorder(
    side: side.scale(t),
    count: count,
    diameter: diameter * t,
    step: step * t,
    fillet: fillet * t,
  );

  @override
  bool operator ==(Object other) =>
      other is _ClusterBorder &&
      other.side == side &&
      other.count == count &&
      other.diameter == diameter &&
      other.step == step &&
      other.fillet == fillet;

  @override
  int get hashCode => Object.hash(side, count, diameter, step, fillet);
}

/// Draws a thin line between two circles of a group.
class _Creases extends CustomPainter {
  _Creases(
    this.cluster,
    this.c, {
    required this.rtl,
    required this.flat,
    required this.edge,
  });
  final _ClusterBorder cluster;
  final NeumorphicColors c;
  final bool rtl, flat, edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (cluster.count < 2 || (flat && !edge)) return;
    final y = size.height / 2;
    // The neck's half height: from the axis to where the fillet comes closest.
    final reach = math.max(0.0, cluster.neck);
    final crease = Rect.fromLTWH(0, 0, 1.5, 2 * reach);
    final shade = edge
        ? null
        : RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              c.shadowInset.withValues(alpha: 0),
              c.shadowInset.withValues(alpha: c.shadowInset.a * .45),
              c.shadowInset.withValues(alpha: c.shadowInset.a * .45),
              c.shadowInset.withValues(alpha: 0),
            ],
            stops: const [0, .3, .7, 1],
          ).createShader(crease);
    for (var i = 0; i < cluster.count - 1; i++) {
      final x = (cluster.centre(i, rtl) + cluster.centre(i + 1, rtl)) / 2;
      if (shade == null) {
        canvas.drawLine(
          Offset(x, y - reach),
          Offset(x, y + reach),
          neumorphicStrokePaint(c.edge, neumorphicEdgeWidth, round: false),
        );
        continue;
      }
      canvas
        ..save()
        ..translate(x - crease.width / 2, y - reach);
      paintSoftShadow(
        canvas,
        RRect.fromRectAndRadius(crease, Radius.zero),
        color: const Color(0xFF000000),
        sigma: 1,
        shader: shade,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Creases old) =>
      old.cluster != cluster ||
      old.c != c ||
      old.rtl != rtl ||
      old.flat != flat ||
      old.edge != edge;
}
