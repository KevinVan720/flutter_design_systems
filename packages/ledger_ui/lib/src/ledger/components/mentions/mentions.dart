/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a list at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/end_glyph.dart';
import '../../parts/option_paper.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../work-mark/work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes
/// it for this word. What is chosen is one piece of the text, on a tint with a
/// rule under it: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces,
/// with their places in the text.
///
/// ```dart
/// LedgerMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: LedgerTextArea(semanticLabel: 'Comment', controller: comment))
/// ```
class LedgerMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const LedgerMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour, made to read on its own tint; null: the accent.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// Its look, over `components.mentions` and `components.menu`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  // The list's width at the reader's normal text size.
  static const double _width = 288;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final look = ledgerLayered(style, t.components.mentions);
    Color ink(RawMention mention) => colorOf?.call(mention) ?? t.accentText;
    Color tint(RawMention mention) => colorOf == null
        ? t.accentSubtle
        : Color.lerp(t.surface, ink(mention), t.isDark ? .2 : .12)!;
    Color read(RawMention mention) =>
        RawPalette.readableTone(ink(mention), on: [tint(mention)], ratio: 4.5);
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(color: read(mention)),
      // Ruled under, as a word marked in a book is.
      pieceDecoration: (mention) => BoxDecoration(
        color: tint(mention),
        border: Border(bottom: BorderSide(color: read(mention))),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * LedgerSpacing.s16,
        ),
        child: ledgerOptionPaper(context, list, style: look),
      ),
      headerBuilder: (context, label) => Container(
        margin: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s16),
        padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s6),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.headRule)),
        ),
        child: Text(
          upperCaseFor(label, Localizations.maybeLocaleOf(context)),
          semanticsLabel: label,
          style: t.label.colored(t.textSecondary),
        ),
      ),
      loadingBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LedgerSpacing.s16,
          vertical: LedgerSpacing.s12,
        ),
        child: Row(
          spacing: LedgerSpacing.s12,
          children: [
            const LedgerWorkMark(
              state: RawWorkState.working,
              semanticLabel: '',
            ),
            Expanded(
              child: Text(
                RawWidgetsLocalizations.of(context).loadingLabel,
                style: t.bodySmall.colored(t.textSecondary),
              ),
            ),
          ],
        ),
      ),
      errorBuilder: (context, failure) {
        final words = RawWidgetsLocalizations.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The list's own node says it as it appears.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LedgerSpacing.s16,
                  vertical: LedgerSpacing.s12,
                ),
                child: Text(
                  words.searchFailedMessage,
                  style: t.bodySmall.colored(t.over),
                ),
              ),
            ),
            ExcludeFocus(
              child: RawButton(
                onPressed: failure.retry,
                semanticLabel: words.retryButtonLabel,
                builder: (context, states, _) => _Line(
                  title: words.retryButtonLabel,
                  states: {...states, if (failure.focused) WidgetState.focused},
                  so: LedgerStyleOf([look, t.components.menu], states),
                ),
              ),
            ),
          ],
        );
      },
      optionBuilder: (context, option, states) => _Line(
        title: option.title,
        subtitle: option.subtitle,
        leading: option.leading,
        opens: option.isList,
        states: states,
        so: LedgerStyleOf([look, t.components.menu], states),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

// A line of the list, as an option on the same paper: what leads it, its name
// marked for its states, what is said under it, and a chevron where it opens a
// list of its own.
class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    this.subtitle,
    this.leading,
    this.opens = false,
    required this.states,
    required this.so,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool opens;
  final Set<WidgetState> states;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final ink = so.foregroundColor ?? t.textPrimary;
    final reached =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.selected);
    return ColoredBox(
      // The line the arrow keys are on is on the menu's darker paper.
      color: reached ? t.menuSelected : t.menuSelected.withAlpha(0),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: t.density.height(
            RawTapTargets.of(context).sizeOn().height,
            least: 24,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: LedgerSpacing.s16,
            vertical: LedgerSpacing.s6,
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              size: LedgerIconSize.i18,
              color: t.textSecondary,
            ),
            child: Row(
              spacing: LedgerSpacing.s12,
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LedgerOptionLabel(
                        Text(title),
                        // A mouse that lies still on a line has not chosen it.
                        states: {...states, if (reached) WidgetState.focused}
                          ..remove(WidgetState.selected)
                          ..remove(WidgetState.hovered),
                        style: so.textStyleIn(t.rowTitle, ink),
                      ),
                      if (subtitle case final said?)
                        Text(said, style: t.meta.colored(t.textSecondary)),
                    ],
                  ),
                ),
                if (opens)
                  LedgerEndGlyph(
                    LucideIcons.chevronRight,
                    role: RawGlyph.chevronEnd,
                    size: LedgerIconSize.i16,
                    color: t.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
