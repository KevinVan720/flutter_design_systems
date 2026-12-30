import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../format.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/dashed.dart';
import '../seal/seal.dart';
import '../../theme.dart';
import '../../parts/end_glyph.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';

/// The colours of a [LedgerGlyph].
enum LedgerGlyphTone {
  /// A thin border on a light background.
  plain,

  /// A dashed border, for money moved between one's own accounts.
  move,

  /// A light green background, for money received.
  moneyIn,

  /// A dark border, for something that was stopped or declined.
  inked,

  /// Green, for the chosen one of a list.
  selected,
}

/// The size of a [LedgerGlyph].
enum LedgerGlyphSize {
  /// 40, at the start of a row.
  row(40, 18),

  /// 36, at the start of a row in a dense list.
  dense(36, 16),

  /// 36, for a choice in a list.
  pick(36, 17),

  /// 32, for a small row.
  small(32, 15),

  /// 56, and 64 from 1024 wide, for the page of one thing.
  record(56, 22, 64);

  const LedgerGlyphSize(this.phone, this.glyph, [double? desk])
    : desk = desk ?? phone;

  /// The size of the circle on a phone.
  final double phone;

  /// The size of the circle from 1024 wide.
  final double desk;

  /// The size of the icon.
  final double glyph;
}

/// An icon in a circle, at the start of a row or a page.
///
/// A screen reader skips it, so the text beside it must say what it is.
///
/// ```dart
/// LedgerGlyph(Icon(LucideIcons.wallet))
/// ```
///
/// ```dart
/// LedgerGlyph(Icon(LucideIcons.arrowRightLeft), tone: LedgerGlyphTone.move, size: LedgerGlyphSize.dense)
/// ```
class LedgerGlyph extends StatelessWidget {
  /// A circle with [icon].
  const LedgerGlyph(
    this.icon, {
    this.tone = LedgerGlyphTone.plain,
    this.size = LedgerGlyphSize.row,
    this.style,
    super.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its colours.
  final LedgerGlyphTone tone;

  /// Its size.
  final LedgerGlyphSize size;

  /// Its style, over [LedgerComponentThemes.avatar].
  ///
  /// Doesn't use `padding` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(EnumProperty<LedgerGlyphTone>('tone', tone))
      ..add(EnumProperty<LedgerGlyphSize>('size', size));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final round = LedgerLayout.isWide(context) ? size.desk : size.phone;
    final (ring, fill, ink) = switch (tone) {
      LedgerGlyphTone.plain => (t.border, t.surface, t.textPrimary),
      LedgerGlyphTone.move => (t.textFaint, null, t.textSecondary),
      LedgerGlyphTone.moneyIn => (t.accentRule, t.accentSubtle, t.accent),
      LedgerGlyphTone.inked => (t.textPrimary, t.surface, t.textPrimary),
      LedgerGlyphTone.selected => (t.accent, t.accentSubtle, t.accent),
    };
    final so = LedgerStyleOf([style, t.components.avatar], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: ink,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: ring),
        ),
      ),
    );
    final glyph = ledgerIcon(
      context,
      icon,
      size: so.iconSize ?? size.glyph,
      color: face.foregroundColor,
    );
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: so.sized(BoxConstraints.tight(Size.square(round))),
        child: tone == LedgerGlyphTone.move
            // Dashed as Chrome dashes a border: 3 on, about 2 off, fitted.
            ? CustomPaint(
                painter: LedgerDashedOutline(
                  radius: ledgerOwnRadius(
                    t,
                    so,
                    RawCorner.full,
                    BorderRadius.circular(round / 2),
                  ).resolve(Directionality.of(context)),
                  color: so.side?.color ?? so.sideColor ?? ring,
                ),
                child: Center(child: glyph),
              )
            : DecoratedBox(
                decoration: face.decoration,
                child: Center(child: glyph),
              ),
      ),
    );
  }
}

/// The colours of a [LedgerMonogram].
enum LedgerMonogramTone {
  /// A thin border on a light background.
  plain,

  /// Green, for somebody who paid.
  moneyIn,

  /// Light letters on a dark background, for the owner of the account.
  inked,
}

/// The size of a [LedgerMonogram].
enum LedgerMonogramSize {
  /// 40, at the start of a row.
  row(40, 16),

  /// 36, at the start of a row in a dense list.
  dense(36, 15),

  /// 56, for a person to choose.
  person(56, 21),

  /// 56, and 64 from 1024 wide, for the page of one person or shop.
  record(56, 22, 64, 24),

  /// 72, and 84 from 1024 wide, for the owner of the account.
  member(72, 30, 84, 32);

  const LedgerMonogramSize(
    this.phone,
    this.letters, [
    double? desk,
    double? deskLetters,
  ]) : desk = desk ?? phone,
       deskLetters = deskLetters ?? letters;

  /// The size of the circle on a phone.
  final double phone;

  /// The size of the circle from 1024 wide.
  final double desk;

  /// The size of the letters on a phone.
  final double letters;

  /// The size of the letters from 1024 wide.
  final double deskLetters;
}

/// The initials of a person or a shop in a circle.
///
/// A screen reader skips it, so the text beside it must say the name.
///
/// ```dart
/// LedgerMonogram('Blue Fern Café')
/// ```
///
/// ```dart
/// LedgerMonogram('Northwind Studio', tone: LedgerMonogramTone.moneyIn)
/// ```
///
/// ```dart
/// LedgerMonogram('Maren Holt', tone: LedgerMonogramTone.inked, size: LedgerMonogramSize.member)
/// ```
class LedgerMonogram extends StatelessWidget {
  /// The initials of [name].
  const LedgerMonogram(
    this.name, {
    this.initials,
    this.tone = LedgerMonogramTone.plain,
    this.size = LedgerMonogramSize.row,
    this.selected = false,
    this.maxTextScale = LedgerTag.textScale,
    this.style,
    super.key,
  });

  /// The name; the first letters of its first and its last word are shown.
  final String name;

  /// Other letters than those of the [name].
  final String? initials;

  /// Its colours.
  final LedgerMonogramTone tone;

  /// Its size.
  final LedgerMonogramSize size;

  /// Whether the person is chosen: it has a green ring.
  final bool selected;

  /// The most it grows with the device's text size, as a multiple; null has no limit.
  final double? maxTextScale;

  /// Its style, over [LedgerComponentThemes.avatar].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(EnumProperty<LedgerMonogramTone>('tone', tone))
      ..add(EnumProperty<LedgerMonogramSize>('size', size))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        DoubleProperty(
          'maxTextScale',
          maxTextScale,
          defaultValue: LedgerTag.textScale,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    // With a larger text the disc and its letters grow with the words, to
    // [maxTextScale] at most.
    final most = maxTextScale ?? double.infinity;
    final grow = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: most)
        .scale(1);
    final round = (wide ? size.desk : size.phone) * grow;
    final green = tone == LedgerMonogramTone.moneyIn || selected;
    final inked = tone == LedgerMonogramTone.inked && !selected;
    final record = size == LedgerMonogramSize.record;
    // `.mg-l` rings itself in the ink (in the green when money came in).
    final ring = green
        ? (record || selected ? t.accent : t.accentRule)
        : (record ? t.textPrimary : t.border);
    final so = LedgerStyleOf(
      [style, t.components.avatar],
      {if (selected) WidgetState.selected},
    );
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: green
            ? t.accent
            : inked
            ? t.textInverse
            : t.textPrimary,
        decoration: RawBoxDecoration(
          color: green
              ? t.accentSubtle
              : inked
              ? t.surfaceInverse
              : t.surface,
          shape: BoxShape.circle,
          // `.member-mg` has no border: its ring is its shadow.
          border: inked ? null : Border.all(color: ring),
          // The chosen person: 3 of the paper, then 1 of the green (CSS
          // lays its first shadow on top; Flutter paints them in order).
          // The inked disc: 3 of the slip's paper, then 1 of the ink.
          boxShadow: selected
              ? [
                  BoxShadow(color: t.accent, spreadRadius: _ringGap + 1),
                  BoxShadow(color: t.background, spreadRadius: _ringGap),
                ]
              : inked
              ? [
                  BoxShadow(
                    color: t.surfaceInverse,
                    spreadRadius: _ringGap + 1,
                  ),
                  BoxShadow(color: t.surface, spreadRadius: _ringGap),
                ]
              : null,
        ),
      ),
    );
    final letters = so.textStyleIn(
      t.monogram
          .sized(wide ? size.deskLetters : size.letters)
          .line(wide ? size.deskLetters : size.letters),
      face.foregroundColor,
    );
    return ExcludeSemantics(
      child: Container(
        constraints: so.sized(BoxConstraints.tight(Size.square(round))),
        padding: so.padding(Directionality.of(context)),
        alignment: Alignment.center,
        decoration: face.decoration,
        // Its capitals on the disc's middle, as every face's label stands,
        // growing with the disc (a screen reader hears the row's name, not
        // these).
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: most,
          child: ledgerCapCenter(
            letters,
            Text(
              initials ??
                  LedgerFormat.initials(
                    name,
                    locale: Localizations.maybeLocaleOf(context),
                  ),
              maxLines: 1,
              softWrap: false,
              style: letters,
            ),
          ),
        ),
      ),
    );
  }

  // `.person.is-on .mg`: box-shadow 0 0 0 3px paper, 0 0 0 4px green;
  // `.member-mg` the same 3 and 4 in the paper-hi and the ink.
  static const double _ringGap = 2;
}

/// A dashed frame for something that isn't there yet, such as a new goal.
///
/// ```dart
/// LedgerDashedFrame(padding: const EdgeInsets.all(18), child: Text('New goal'))
/// ```
class LedgerDashedFrame extends StatelessWidget {
  /// A dashed frame around [child].
  const LedgerDashedFrame({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.style,
    super.key,
  });

  /// What is inside.
  final Widget child;

  /// The space between the frame and [child].
  final EdgeInsetsGeometry padding;

  /// Its style, over [LedgerComponentThemes.card].
  ///
  /// Uses only `sideColor`, `side`, `shape`, `borderRadius`, `corners` and `padding`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<EdgeInsetsGeometry>('padding', padding));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // `.goal-new`, `.goal-blank`, `.glyph-before`: 1px dashed --ink-4,
    // radius --r-sheet (6).
    final so = LedgerStyleOf([style, t.components.card], const {});
    return CustomPaint(
      painter: LedgerDashedOutline(
        radius: ledgerRadius(
          t,
          so,
          RawCorner.medium,
        ).resolve(Directionality.of(context)),
        color: so.side?.color ?? so.sideColor ?? t.textFaint,
      ),
      child: Padding(
        padding: so.padding(Directionality.of(context)) ?? padding,
        child: child,
      ),
    );
  }
}

/// A day as a small calendar page, at the start of a row.
///
/// A screen reader skips it, so the text beside it must say the date.
///
/// ```dart
/// LedgerDateTab(DateTime(2026, 11, 1))
/// ```
class LedgerDateTab extends StatelessWidget {
  /// The page of [date].
  const LedgerDateTab(this.date, {this.style, super.key});

  /// The day.
  final DateTime date;

  /// Its style, over [LedgerComponentThemes.pill].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('date', date));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // The slip grows with the reader's text size, as its words do.
    final grow = MediaQuery.textScalerOf(context).scale(_day) / _day;
    final so = LedgerStyleOf([style, t.components.pill], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: t.textPrimary,
        decoration: BoxDecoration(
          color: t.surface,
          border: Border.all(color: t.border),
          borderRadius: ledgerRadius(t, so, RawCorner.small),
        ),
      ),
    );
    final month = t.meta
        .sized(_month)
        .line(_monthLine)
        .tracked(_monthTracking)
        .medium;
    return ExcludeSemantics(
      child: Container(
        constraints: so.sized(
          BoxConstraints.tight(
            Size(
              (_width * grow).roundToDouble(),
              (_height * grow).roundToDouble(),
            ),
          ),
        ),
        padding: so.padding(Directionality.of(context)),
        decoration: face.decoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              upperCaseFor(
                LedgerFormat.month(context, date, short: true),
                Localizations.maybeLocaleOf(context),
              ),
              semanticsLabel: LedgerFormat.month(context, date, short: true),
              style: so.textStyle == null
                  ? month
                  : so.textStyleIn(
                      month,
                      so.foregroundColor ?? month.color ?? face.foregroundColor,
                    ),
            ),
            Text(
              RawWidgetsLocalizations.of(context).formatDecimal(date.day),
              style: so.textStyleIn(
                t.figureSmall.sized(_day).line(_day).tracked(0),
                face.foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // `.when`: 40 by 44; `.m` 500 8.5/10 mono, .08em; `.d` the serif 20/20.
  static const double _width = 40;
  static const double _height = 44;
  static const double _month = 8.5;
  static const double _monthLine = 10;
  static const double _monthTracking = .08;
  static const double _day = 20;
}

/// The height of a [LedgerPill].
enum LedgerPillSize {
  /// 24.
  regular,

  /// 20.
  small,
}

/// A small coloured label for a status or a change, such as "+3.86%". It can't be pressed.
///
/// ```dart
/// LedgerPill(Text('+3.86%'))
/// ```
///
/// ```dart
/// LedgerPill(Text('Behind'), tone: LedgerSealTone.plain, size: LedgerPillSize.small)
/// ```
class LedgerPill extends StatelessWidget {
  /// A label that says [text].
  const LedgerPill(
    this.text, {
    this.tone = LedgerSealTone.success,
    this.size = LedgerPillSize.regular,
    this.style,
    super.key,
  });

  /// Its text.
  final Widget text;

  /// What it means, which sets its colour.
  final LedgerSealTone tone;

  /// Its height.
  final LedgerPillSize size;

  /// Its style, over [LedgerComponentThemes.pill].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('text', text))
      ..add(EnumProperty<LedgerSealTone>('tone', tone))
      ..add(EnumProperty<LedgerPillSize>('size', size));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final small = size == LedgerPillSize.small;
    final (ink, wash) = switch (tone) {
      LedgerSealTone.success => (t.accent, t.accentSubtle),
      LedgerSealTone.over => (t.over, t.dangerSubtle),
      LedgerSealTone.plain => (_plainInk(t), t.surfaceAlt),
    };
    final words = small ? t.pill.sized(_smallText).line(_smallText) : t.pill;
    // At a large text size the wash grows with its words rather than cut
    // them: its height is the least it stands.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final height = small ? _smallHeight : _height;
    final so = LedgerStyleOf([style, t.components.pill], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: ink,
        decoration: BoxDecoration(
          color: wash,
          borderRadius: ledgerRadius(t, so, RawCorner.full),
        ),
      ),
    );
    return Container(
      constraints: so.sized(
        BoxConstraints(
          minHeight: height,
          maxHeight: larger ? double.infinity : height,
        ),
      ),
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.symmetric(horizontal: small ? _smallPad : _pad),
      decoration: face.decoration,
      // Its own width under a loose one: a Container's alignment would stretch
      // it.
      child: Center(
        widthFactor: 1,
        heightFactor: larger ? 1 : null,
        child: ledgerText(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: so.textStyleIn(words, face.foregroundColor),
        ),
      ),
    );
  }

  // `.pill`: 24 tall, 0 10, 500 12/1 mono; `.goal-note .pill` 20, 0 8, 11.
  static const double _height = 24;
  static const double _pad = 10;
  static const double _smallHeight = 20;
  static const double _smallPad = 8;
  static const double _smallText = 11;
}

// A plain mark's words: the second ink, kept quiet. In light mode a preset's
// inks wear its accent's hue, and a plain mark in that ink stood within a
// glance of an unread or a paid one (ΔE 9 to 14); the hue stays and its colour
// goes to a tint, at the same tone, so it reads as it did on every paper.
Color _plainInk(LedgerThemeData t) {
  final ink = RawHct.fromColor(t.textSecondary);
  return ink.chroma > _plainChroma * 2
      ? ink.withChroma(_plainChroma).toColor()
      : t.textSecondary;
}

const double _plainChroma = 6;

/// The colour of a [LedgerTag].
enum LedgerTagTone {
  /// Grey, such as for a payment that isn't booked yet.
  plain,

  /// Green, for something new.
  unread,
}

/// A word with a border after a title, such as "New".
///
/// ```dart
/// LedgerTag(Text('Pending'))
/// ```
class LedgerTag extends StatelessWidget {
  /// A tag that says [text].
  const LedgerTag(
    this.text, {
    this.tone = LedgerTagTone.plain,
    this.maxTextScale = textScale,
    this.style,
    super.key,
  });

  /// Its text; it is shown in capitals.
  final Widget text;

  /// Its colour.
  final LedgerTagTone tone;

  /// The most it grows with the device's text size, as a multiple; null has no limit.
  final double? maxTextScale;

  /// Its style, over [LedgerComponentThemes.tag].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('text', text))
      ..add(EnumProperty<LedgerTagTone>('tone', tone))
      ..add(
        DoubleProperty('maxTextScale', maxTextScale, defaultValue: textScale),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final unread = tone == LedgerTagTone.unread;
    // At a large text size the ring grows with its word rather than cut it:
    // its 18 is the least it stands.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final so = LedgerStyleOf([style, t.components.tag], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: unread ? t.accent : _plainInk(t),
        decoration: BoxDecoration(
          borderRadius: ledgerRadius(t, so, RawCorner.full),
          border: Border.all(color: unread ? t.accentRule : t.textFaint),
        ),
      ),
    );
    return Container(
      constraints: so.sized(
        BoxConstraints(
          minHeight: _height,
          maxHeight: larger ? double.infinity : _height,
        ),
      ),
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(horizontal: _pad),
      decoration: face.decoration,
      // Its own width under a loose one: a Container's alignment would stretch
      // it.
      child: Center(
        widthFactor: 1,
        heightFactor: larger ? 1 : null,
        // A mark beside a title, its word grows to [maxTextScale] at most:
        // at the page's 200% its tracked capitals would outweigh the title
        // and run into the row's figure.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: maxTextScale ?? double.infinity,
          child: ledgerText(
            text,
            upper: true,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: so.textStyleIn(t.tag, face.foregroundColor),
          ),
        ),
      ),
    );
  }

  /// How much a tag, a monogram and an avatar grow at most with the device's text size, where nothing else is given.
  static const double textScale = 1.3;

  // `.tag`: 18 tall, 0 6, a 1 px ring.
  static const double _height = 18;
  static const double _pad = 6;
}
