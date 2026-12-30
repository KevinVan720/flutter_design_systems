import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/key_focus.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../../styled.dart';

/// The colour of the stars.
enum Fluent2RatingColor {
  /// The text colour, the default.
  neutral,

  /// The brand colour.
  brand,

  /// Gold.
  marigold,
}

/// The size of the stars.
enum Fluent2RatingSize {
  /// 12.
  small,

  /// 16.
  medium,

  /// 20.
  large,

  /// 28.
  extraLarge,
}

double _starOf(Fluent2RatingSize size) => switch (size) {
  Fluent2RatingSize.small => 12,
  Fluent2RatingSize.medium => 16,
  Fluent2RatingSize.large => 20,
  Fluent2RatingSize.extraLarge => 28,
};

/// The colours of a rating.
class _Inks {
  const _Inks(this.selected, this.unselected, this.edge);

  final Color selected;
  final Color unselected;
  final Color? edge;

  static _Inks of(
    Fluent2ThemeData t,
    Fluent2RatingColor color, {
    required bool filled,
    required bool enabled,
  }) {
    final c = t.colors;
    if (!enabled) {
      return _Inks(
        c.neutralForegroundDisabled,
        filled ? fluent2WellDisabled(t) : c.neutralForegroundDisabled,
        null,
      );
    }
    switch (color) {
      case Fluent2RatingColor.neutral:
        // The unfilled stars are the measure's rail, as a progress bar's
        // track (Fluent's neutralBackground6; on a tinted ground its grey
        // laid over the ground, so they show there as on a card).
        return _Inks(
          c.neutralForeground1,
          filled ? fluent2Rail(t) : c.neutralForeground1,
          null,
        );
      case Fluent2RatingColor.brand:
        return _Inks(
          c.brandForeground1,
          // Fluent's brand tint (brandBackground2); on a tinted ground it is
          // the page's own colour, so the unfilled stars stand on the grey
          // rail instead.
          filled
              ? (fluent2OnTintedBackground(t)
                    ? fluent2Rail(t)
                    : c.brandBackground2)
              : c.brandForeground1,
          null,
        );
      case Fluent2RatingColor.marigold:
        final gold = t.sharedColors.paletteMarigoldBorderActive;
        // Light marigold fades into a light page: in light mode the stars take
        // marigold's deeper ink as an edge; in dark mode none.
        final edge = t.isDark
            ? null
            : t.sharedColors.paletteMarigoldForeground2;
        // Unfilled, Fluent's marigold tint (on a tinted ground the rail).
        final unfilled = fluent2OnTintedBackground(t)
            ? fluent2Rail(t)
            : t.sharedColors.paletteMarigoldBackground2;
        return _Inks(gold, filled ? unfilled : (edge ?? gold), edge);
    }
  }
}

/// A star, empty, half full or full.
class _Star extends StatelessWidget {
  const _Star({
    required this.size,
    required this.fill,
    required this.inks,
    required this.filled,
  });

  final double size;
  final double fill;
  final _Inks inks;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final edge = inks.edge;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Icon(
            filled ? Fluent2Icons.starFilled : Fluent2Icons.star,
            size: size,
            color: inks.unselected,
          ),
          if (fill > 0)
            ClipRect(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: fill >= 1 ? 1 : 0.5,
                child: Icon(
                  Fluent2Icons.starFilled,
                  size: size,
                  color: inks.selected,
                ),
              ),
            ),
          if (edge != null && fill > 0)
            Icon(Fluent2Icons.star, size: size, color: edge),
        ],
      ),
    );
  }
}

String _figure(BuildContext context, double v) =>
    RawWidgetsLocalizations.of(context)
        .formatDecimal((v * 10).roundToDouble() / 10);

/// A row of stars with which the user gives a rating. To only show one, use [Fluent2RatingDisplay].
///
/// ```dart
/// Fluent2Rating(semanticLabel: 'Rate this meeting', value: score, onChanged: (v) => setState(() => score = v))
/// ```
class Fluent2Rating extends StatelessWidget {
  /// A rating of [value] out of [max] stars.
  const Fluent2Rating({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.max = 5,
    this.allowHalf = false,
    this.color = Fluent2RatingColor.neutral,
    this.size = Fluent2RatingSize.extraLarge,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(max > 0, 'a rating out of at least one star'),
       assert(value >= 0 && value <= max, 'a rating between none and max');

  /// The rating, from 0 for none to [max].
  final double value;

  /// Called with the new rating; null disables it.
  final ValueChanged<double>? onChanged;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The number of stars.
  final int max;

  /// Whether half stars can be given.
  final bool allowHalf;

  /// The colour of the stars.
  final Fluent2RatingColor color;

  /// The size of the stars.
  final Fluent2RatingSize size;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.rating], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.rating],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final change = onChanged;
    final inks = _Inks.of(t, color, filled: false, enabled: change != null);
    final star = _starOf(size);
    final say = Fluent2Localizations.of(context);
    // The focus the stars report, for the ring round the row.
    var focused = false;
    final rating = RawRating(
      value: value,
      onChanged: change == null
          ? null
          : (v) {
              if (v != value) change(v);
            },
      itemCount: max,
      allowHalf: allowHalf,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticFormatterCallback: (v) =>
          say.ratingValue(_figure(context, v), max),
      itemBuilder: (context, item) {
        focused = item.states.contains(WidgetState.focused);
        return _Star(size: star, fill: item.fill, inks: inks, filled: false);
      },
      layoutBuilder: (context, stars) => Fluent2KeyRing(
        focused: focused,
        radius: t.radiusMedium,
        child: SizedBox(
          width: star * max,
          height: star,
          child: Row(children: stars),
        ),
      ),
    );
    // Its own width even where the row is tight, so a press past the last
    // star chooses nothing; on the start keyline by its drawn face, the
    // target growing toward the end.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawTapTargetPadding(
        minSize: Fluent2Layout.minTapTargetOf(context),
        alignment: AlignmentDirectional.centerStart,
        child: rating,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('max', max, defaultValue: 5))
      ..add(FlagProperty('allowHalf', value: allowHalf, ifTrue: 'allowHalf'))
      ..add(
        EnumProperty<Fluent2RatingColor>(
          'color',
          color,
          defaultValue: Fluent2RatingColor.neutral,
        ),
      )
      ..add(
        EnumProperty<Fluent2RatingSize>(
          'size',
          size,
          defaultValue: Fluent2RatingSize.extraLarge,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Shows a rating as stars, rounded to half a star, with the number after them. To let the user give one, use
/// [Fluent2Rating].
///
/// ```dart
/// Fluent2RatingDisplay(value: 4.5, count: 1160, color: Fluent2RatingColor.marigold)
/// ```
class Fluent2RatingDisplay extends StatelessWidget {
  /// A rating of [value] out of [max] stars.
  const Fluent2RatingDisplay({
    required this.value,
    this.count,
    this.max = 5,
    this.color = Fluent2RatingColor.neutral,
    this.size = Fluent2RatingSize.medium,
    this.compact = false,
    this.showValue = true,
    this.style,
    super.key,
  }) : assert(max > 0, 'a rating out of at least one star'),
       assert(value >= 0 && value <= max, 'a rating between none and max'),
       assert(
         count == null || count >= 0,
         'a count of ratings is never negative',
       );

  /// The rating.
  final double value;

  /// How many people have rated, shown after the number.
  final int? count;

  /// The number of stars.
  final int max;

  /// The colour of the stars.
  final Fluent2RatingColor color;

  /// The size of the stars.
  final Fluent2RatingSize size;

  /// Whether it shows only one star and the number, for a narrow place.
  final bool compact;

  /// Whether the number is shown after the stars. With [compact] it always is.
  final bool showValue;

  /// Its style, over [Fluent2ComponentThemes.rating], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.rating],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final inks = _Inks.of(t, color, filled: true, enabled: true);
    final star = _starOf(size);
    final shown = (value * 2).round() / 2;
    final (TextStyle type, double gap) = switch (size) {
      Fluent2RatingSize.small ||
      Fluent2RatingSize.medium => (t.caption1, t.spacing.xs),
      Fluent2RatingSize.large => (t.body1, t.spacing.sNudge),
      Fluent2RatingSize.extraLarge => (t.body2, t.spacing.s),
    };
    final n = count;
    final counted = n == null
        ? null
        : RawWidgetsLocalizations.of(context).formatDecimal(n);
    final words = <String>[
      if (showValue || compact) _figure(context, value),
      ?counted,
    ];
    final say = Fluent2Localizations.of(context);
    return Semantics(
      container: true,
      image: true,
      label: [
        say.ratedOutOf(_figure(context, value), max),
        if (n != null) say.ratingsCount(n, counted!),
      ].join(', '),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (compact)
              _Star(size: star, fill: 1, inks: inks, filled: true)
            else
              for (var i = 0; i < max; i++)
                _Star(
                  size: star,
                  fill: (shown - i).clamp(0.0, 1.0),
                  inks: inks,
                  filled: true,
                ),
            if (words.isNotEmpty)
              Flexible(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: gap),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (showValue || compact)
                          TextSpan(
                            text: _figure(context, value),
                            style: type.strong,
                          ),
                        if (counted != null)
                          TextSpan(
                            text: (showValue || compact)
                                ? ' · $counted'
                                : counted,
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.c(c.neutralForeground1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(IntProperty('max', max, defaultValue: 5))
      ..add(
        EnumProperty<Fluent2RatingColor>(
          'color',
          color,
          defaultValue: Fluent2RatingColor.neutral,
        ),
      )
      ..add(
        EnumProperty<Fluent2RatingSize>(
          'size',
          size,
          defaultValue: Fluent2RatingSize.medium,
        ),
      )
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(
        FlagProperty(
          'showValue',
          value: showValue,
          ifFalse: 'showValue: false',
        ),
      );
  }
}
