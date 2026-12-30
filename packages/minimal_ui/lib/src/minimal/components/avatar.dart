import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/row_trailing.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'card.dart';
import 'img.dart';

/// A person as a round picture, or as their initials when there is none.
///
/// ```dart
/// MinimalAvatar('Hanna Berg', size: 24)
/// ```
class MinimalAvatar extends StatelessWidget {
  /// The avatar of [name].
  const MinimalAvatar(
    this.name, {
    super.key,
    this.size = 28,
    this.image,
    this.photo,
    this.style,
  });

  /// The person's name: gives the initials, and is the name for a screen
  /// reader.
  final String name;

  /// Its width and height. Up to 40 it grows with the reader's text size.
  final double size;

  /// A drawn picture in place of the initials. A [photo] is shown instead of
  /// it.
  final MinimalPlaceholderImage? image;

  /// A photo. Until it is loaded, or when it can't be, the initials show.
  final ImageProvider? photo;

  /// Its style, over [MinimalComponentThemes.avatar]. `foregroundColor` is for
  /// the initials.
  ///
  /// Doesn't use `padding`, `iconSize`, `depth`, `shadows`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// The initials of [name]: the first letters of its first two words, in the
  /// capitals of [locale].
  static String initialsOf(String name, {Locale? locale}) => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((w) => w.isEmpty ? '' : upperCaseFor(w[0], locale))
      .join();

  /// The colours of the initials of [name]: always the same grey for the same
  /// name.
  static ({Color fill, Color ink}) colorsOf(String name, MinimalThemeData t) {
    var hash = 0;
    for (final code in name.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    // Stir the low bits, which a polynomial hash leaves alike for names of
    // one shape, so a few steps spread; every product stays under 2^53, so
    // the web computes the same face as the VM.
    hash ^= hash >> 13;
    hash = (hash * 0x5bd1) & 0x7fffffff;
    hash ^= hash >> 15;
    final step = hash % _steps;
    final dark = !t.isLightAppearance;
    final grey = dark ? 0.16 + step * 0.035 : 0.95 - step * 0.03;
    // The muted fill's tint (each channel's lean from its mean) carried to
    // the stepped grey: a warm preset's faces are warm greys.
    final base = t.muted;
    final mean = (base.r + base.g + base.b) / 3;
    double channel(double c) => (grey + c - mean).clamp(0.0, 1.0);
    return (
      fill: Color.from(
        alpha: 1,
        red: channel(base.r),
        green: channel(base.g),
        blue: channel(base.b),
      ),
      ink: t.foreground,
    );
  }

  /// How many greys there are.
  static const int _steps = 6;

  /// The font size of the initials in an avatar of [size].
  static double initialsSizeOf(double size) =>
      math.max(size * 0.38, _initialsFloor);
  static const double _initialsFloor = 10;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.avatar], const {});
    final plate = _plate(t, so);
    final picture = image;
    // A disc in a row's register (up to 40) grows with the reader's text, as
    // the name beside it does; a larger one is a portrait and keeps its size.
    // A style's `minimumSize`, `fixedSize` and `maximumSize` hold it.
    final box = so.boxSize(Size.square(_sideOf(context, size)));
    Widget clip(Widget child) => plate == null
        ? ClipOval(child: child)
        : minimalClip(plate, child: child);
    final Widget face;
    if (photo case final shot?) {
      final initials = _initials(context, t, so, box);
      face = clip(
        Image(
          image: shot,
          width: box.width,
          height: box.height,
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, sync) =>
              frame == null && !sync ? initials : child,
          errorBuilder: (context, error, stack) => initials,
        ),
      );
    } else if (picture != null) {
      face = clip(
        MinimalMedia(picture, width: box.width, height: box.height, radius: 0),
      );
    } else {
      face = _initials(context, t, so, box);
    }
    // In a row it only repeats (the title's own name), it says nothing: the
    // row's title already does.
    if (MinimalRowLeading.repeatsTitle(context, name)) {
      return ExcludeSemantics(child: face);
    }
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(child: face),
    );
  }

  /// The largest avatar that grows with the reader's text size.
  static const double _rowMax = 40;

  static double _sideOf(BuildContext context, double size) =>
      size > _rowMax ? size : MediaQuery.textScalerOf(context).scale(size);

  /// The shape from the style; null for the usual circle.
  static OutlinedBorder? _plate(MinimalThemeData t, RawStyleOf so) =>
      so.shape ??
      so.radiusOutline(t) ??
      (so.corners == null
          ? null
          : minimalCornersOutline(t, so.corners, RawCorner.full));

  Widget _initials(
    BuildContext context,
    MinimalThemeData t,
    RawStyleOf so,
    Size box,
  ) {
    final colors = colorsOf(name, t);
    final fill = so.backgroundColor ?? colors.fill;
    final ink = so.foregroundColor ?? colors.ink;
    // A faint ring in the face's own ink, so a quiet fill still reads as a
    // disc on the page ground.
    final ring = so.borderSide(colors.ink.withValues(alpha: 0.18), t.hairline);
    final plate = _plate(t, so);
    return Container(
      width: box.width,
      height: box.height,
      alignment: Alignment.center,
      decoration: plate == null
          ? BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: ring == BorderSide.none
                  ? null
                  : Border.fromBorderSide(ring),
            )
          : minimalFrame(plate, fill: fill, side: ring),
      child: Text(
        initialsOf(name, locale: Localizations.maybeLocaleOf(context)),
        maxLines: 1,
        // The initials are sized to the disc, which has already grown with
        // the reader's text: scaling them again would overfill it.
        textScaler: TextScaler.noScaling,
        style: so.text(
          t.caption.semibold.copyWith(
            fontSize: initialsSizeOf(box.shortestSide),
            height: 1,
          ),
          ink,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size, defaultValue: 28))
      ..add(
        DiagnosticsProperty<MinimalPlaceholderImage>(
          'image',
          image,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ImageProvider>('photo', photo, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Avatars that overlap, such as the members of a project. Those past [max] are
/// a number, such as "+3".
///
/// ```dart
/// MinimalAvatarGroup(['Hanna Berg', 'Oskar Lind', 'Ines Duarte'], max: 3)
/// ```
class MinimalAvatarGroup extends StatelessWidget {
  /// The avatars of [names].
  const MinimalAvatarGroup(
    this.names, {
    super.key,
    this.size,
    this.max = 4,
    this.style,
  });

  /// The names of the people.
  final List<String> names;

  /// The width and height of an avatar with its ring; null uses the style's
  /// size, or 24.
  final double? size;

  /// Its style, over [MinimalComponentThemes.avatarGroup]. `side` is the ring
  /// around each avatar; `backgroundColor`, `foregroundColor` and `textStyle`
  /// are for the number.
  ///
  /// Doesn't use `padding`, `iconSize`, `depth`, `shadows`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// How many avatars are shown.
  final int max;

  /// How much of an avatar the next one covers at most.
  static const double _overlapRatio = 0.2;

  /// The width of the ring around each avatar.
  static const double _ring = 1.5;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.avatarGroup], const {});
    final ground =
        so.side?.color ??
        so.sideColor ??
        MinimalCard.backgroundOf(context) ??
        t.background;
    final ring = so.side?.width ?? _ring;
    final asked = this.size ?? so.boxSize(const Size.square(24)).shortestSide;
    // As large as its faces, which grow with the reader's text.
    final side = MinimalAvatar._sideOf(context, asked - ring * 2);
    final size = side + ring * 2;
    final OutlinedBorder? disc = so.shaped
        ? so.outline(t, RawCorner.full)
        : null;
    final shown = names.take(max).toList();
    final overflow = names.length - shown.length;
    final count = shown.length + (overflow > 0 ? 1 : 0);
    // The overlap stops where the next face's ring would reach the covered
    // face's initials.
    final letters = t.caption.semibold.copyWith(
      fontSize: MinimalAvatar.initialsSizeOf(side),
      height: 1,
    );
    final face0 = RawStyleOf([t.components.avatar], const {});
    final step = avatarGroupStep(
      context,
      step: size * (1 - _overlapRatio),
      size: side,
      ring: ring,
      initials: [
        for (final (i, name) in shown.indexed)
          if (i < count - 1)
            (
              MinimalAvatar.initialsOf(
                name,
                locale: Localizations.maybeLocaleOf(context),
              ),
              face0.text(letters, t.foreground),
            ),
      ],
    );
    final spoken = MinimalLocalizations.of(context)
        .namesAndMore(shown, overflow);
    // A face's rim in the ground: the ring round it is the only cut.
    final rim = minimalLineSide(ground, t.hairline);
    final face = MinimalStyle(side: WidgetStatePropertyAll(rim));
    return Semantics(
      image: true,
      label: spoken,
      child: ExcludeSemantics(
        child: SizedBox(
          height: size,
          width: count == 0 ? 0 : size + (count - 1) * step,
          child: Stack(
            // Overlapping chrome must never rect-clip: a tight parent would
            // slice the last circle at a hard edge.
            clipBehavior: Clip.none,
            children: [
              for (final (i, name) in shown.indexed)
                PositionedDirectional(
                  start: i * step,
                  child: _ringed(
                    ground,
                    ring,
                    disc,
                    MinimalAvatar(name, size: asked - ring * 2, style: face),
                  ),
                ),
              if (overflow > 0)
                PositionedDirectional(
                  start: shown.length * step,
                  child: _ringed(
                    ground,
                    ring,
                    disc,
                    Container(
                      width: side,
                      height: side,
                      alignment: Alignment.center,
                      // The muted disc in the border's hairline, as a
                      // neutral count is: the bare muted fill all but
                      // vanished on the ground.
                      decoration: disc != null
                          ? minimalFrame(
                              disc,
                              fill: so.backgroundColor ?? t.muted,
                              side: minimalLineSide(t.border, t.hairline),
                            )
                          : BoxDecoration(
                              color: so.backgroundColor ?? t.muted,
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(
                                minimalLineSide(t.border, t.hairline),
                              ),
                            ),
                      // In the ink, as a face's initials are: the quiet
                      // ink on the pale disc only just clears AA and, this
                      // small, all but disappears.
                      child: Text(
                        '+${RawWidgetsLocalizations.of(context).formatDecimal(overflow)}',
                        // "+2" in either direction.
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: so.text(
                          t.mono.medium.copyWith(
                            fontSize: size * 0.36,
                            height: 1,
                          ),
                          so.foregroundColor ?? t.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ringed(
    Color ground,
    double ring,
    OutlinedBorder? disc,
    Widget child,
  ) => Container(
    padding: EdgeInsets.all(ring),
    decoration: disc == null
        ? BoxDecoration(color: ground, shape: BoxShape.circle)
        : minimalFrame(disc, fill: ground),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('names', names))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(IntProperty('max', max, defaultValue: 4))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
