/// [BrutalBlock], a card, and [BrutalTag], a small label.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/pointer_rule.dart';

/// A square card with a border.
///
/// It has a hard shadow when it can be pressed ([onTap]) or stands out as the
/// most important one of a page ([lead]); a press moves it into its shadow.
///
/// [color] fills it, as with [BrutalColors.lead], [BrutalColors.blue],
/// [BrutalColors.pink] or [BrutalColors.violet], and the text on it is black or
/// white, whichever is easier to read. Use one large coloured card on a page.
///
/// ```dart
/// BrutalBlock(lead: true, color: context.brutalTheme.colors.lead, onTap: () {}, child: const Text('Tonight: Low Tide, Hall 4'))
/// ```
class BrutalBlock extends StatelessWidget {
  /// A card with [child].
  const BrutalBlock({
    super.key,
    required this.child,
    this.onTap,
    this.lead = false,
    this.color,
    this.padding,
    this.semanticLabel,
    this.style,
  });

  /// The content.
  final Widget child;

  /// Called on a tap; null for a card that can't be tapped.
  final VoidCallback? onTap;

  /// Whether it has the hard shadow although it can't be tapped, as the most
  /// important card of a page.
  final bool lead;

  /// The colour of the card; null uses that of the style, or
  /// [BrutalColors.surface].
  final Color? color;

  /// The space round [child]; null uses that of the style, or 16.
  final EdgeInsetsGeometry? padding;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.blockStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  /// Also uses `mouseCursor`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final raised = lead || onTap != null;
    BrutalSurfaceDecoration face(RawStyleOf layered, Set<WidgetState> states) {
      final fill = color ?? layered.backgroundColor ?? c.surface;
      return layered.form(
        BrutalSurfaceDecoration(
          fill: fill,
          border: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
          foreground:
              layered.foregroundColor ??
              (fill == c.surface ? c.foreground : c.onColor(fill)),
          shadow: raised
              ? theme.shadowColor
              : theme.shadowColor.withValues(alpha: 0),
          travel: brutalTravel(states),
          focus: states.contains(WidgetState.focused)
              ? theme.focusColorOn(c.foreground)
              : c.foreground.withValues(alpha: 0),
        ),
      );
    }

    Widget inside(RawStyleOf layered) => Padding(
      padding:
          padding ??
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.all(BrutalSpacing.regular),
      child: child,
    );
    final layers = [style, theme.blockStyle];
    if (onTap == null) {
      final layered = RawStyleOf(layers, const {});
      return BrutalSurface(
        decoration: face(layered, const {}),
        clipBehavior: Clip.antiAlias,
        child: inside(layered),
      );
    }
    return RawButton(
      mouseCursor: brutalCursor(layers),
      onPressed: onTap,
      semanticLabel: semanticLabel,
      // Named, it is read by its name alone, not its name and then its words.
      excludeSemantics: semanticLabel != null,
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        return AnimatedBrutalSurface(
          decoration: face(layered, states),
          clipBehavior: Clip.antiAlias,
          child: inside(layered),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('lead', value: lead, ifTrue: 'lead'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        FlagProperty('pressable', value: onTap != null, ifTrue: 'pressable'),
      );
  }
}

/// The colours of a [BrutalTag].
enum BrutalTagTone {
  /// Text on the surface, with a border.
  plain,

  /// Inverted: the background's colour on that of the text.
  strong,

  /// Black on the accent colour.
  signal,

  /// White on the danger colour, or black in dark mode.
  danger,
}

/// A small square label for a status, a number or a kind.
///
/// ```dart
/// const BrutalTag(Text('Sold out'), tone: BrutalTagTone.strong)
/// ```
class BrutalTag extends StatelessWidget {
  /// A tag with a [label].
  const BrutalTag(
    this.label, {
    super.key,
    this.tone = BrutalTagTone.plain,
    this.style,
  });

  /// The text, shown in capitals.
  final Widget label;

  /// The colours.
  final BrutalTagTone tone;

  /// Its style, over [BrutalThemeData.tagStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final (fill, words) = switch (tone) {
      BrutalTagTone.plain => (c.surface, c.foreground),
      BrutalTagTone.strong => (c.foreground, c.paper),
      BrutalTagTone.signal => (c.signal, c.onSignal),
      BrutalTagTone.danger => (c.danger, c.onDanger),
    };
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final face = layered.on(
      BrutalSurfaceDecoration(
        fill: fill,
        border: theme.ruleColor,
        foreground: words,
      ),
    );
    return BrutalSurface(
      decoration: face,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: BrutalSpacing.small,
              vertical: BrutalSpacing.tight,
            ),
        child: brutalSlot(
          label,
          layered.text(
            theme.textTheme.caption.copyWith(color: face.foreground),
          ),
          (w, s) => RawCapCenter(
            capHeightFactor: BrutalTheme.of(context).capHeightFactor,
            child: Text(
              theme.letters(w, locale: Localizations.maybeLocaleOf(context)),
              semanticsLabel: w,
              maxLines: 1,
              style: s,
            ),
          ),
          maxLines: 1,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(EnumProperty<BrutalTagTone>('tone', tone));
  }
}
