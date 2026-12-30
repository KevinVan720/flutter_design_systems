import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../theme.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A notification in a row, green and tagged while it is [unread].
///
/// ```dart
/// LedgerNoteRow(icon: Icon(LucideIcons.receipt), title: Text('Rent is due in 4 days'), body: Text('\$1,150.00 to Linden Court Apartments on Nov 1.'), when: Text('9:00 AM'), unread: true, onTap: () {})
/// ```
class LedgerNoteRow extends StatelessWidget {
  /// A notification with [title] and [body].
  const LedgerNoteRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.when,
    this.unread = false,
    this.unreadTag,
    this.unreadLabel = 'unread',
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its icon.
  final Widget icon;

  /// What happened.
  final Widget title;

  /// More about it, below the title.
  final Widget body;

  /// When it happened, such as a time or a date.
  final Widget when;

  /// Whether it is unread.
  final bool unread;

  /// The tag of an unread one; null takes [LedgerLocalizations.unread].
  final Widget? unreadTag;

  /// What a screen reader adds to an unread one. The default is translated; a
  /// text of your own you translate yourself.
  final String unreadLabel;

  /// Called when pressed.
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.notice].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('body', body))
      ..add(ledgerSlotProperty('when', when))
      ..add(FlagProperty('unread', value: unread, ifTrue: 'unread'))
      ..add(ledgerSlotProperty('unreadTag', unreadTag, defaultValue: null))
      ..add(StringProperty('unreadLabel', unreadLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.notice],
      {if (unread) WidgetState.selected},
    );
    final name = Text.rich(
      TextSpan(
        children: [
          ledgerSpanOf(title),
          if (unread)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: LedgerSpacing.s8,
                ),
                child: LedgerTag(
                  unreadTag ?? Text(LedgerLocalizations.of(context).unread),
                  tone: LedgerTagTone.unread,
                ),
              ),
            ),
        ],
      ),
      style: so.textStyleOver(unread ? t.rowTitle.semibold : t.rowTitle),
    );
    final time = ledgerText(
      when,
      upper: true,
      softWrap: false,
      style: t.meta
          .line(20)
          .copyWith(
            fontWeight: unread ? FontWeight.w500 : FontWeight.w400,
            color: so.sideColor ?? (unread ? t.accent : t.textTertiary),
          ),
    );
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: LedgerSpacing.s14,
      children: [
        LedgerGlyph(
          icon,
          tone: unread ? LedgerGlyphTone.moneyIn : LedgerGlyphTone.plain,
          style: so.iconSize == null
              ? null
              : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LedgerLeaderLine(start: name, end: time),
              const SizedBox(height: LedgerSpacing.s4),
              ledgerText(body, style: so.textStyleOver(t.bodySmall)),
            ],
          ),
        ),
      ],
    );
    return LedgerPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: onTap,
      role: LedgerPressRole.link,
      semanticLabel: unread
          ? '${ledgerTextOf(title) ?? ''}, ${unreadLabel == 'unread' ? LedgerLocalizations.of(context).unreadState : unreadLabel}'
          : ledgerTextOf(title),
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        padding:
            so.padding(Directionality.of(context)) ??
            (unread
                ? const EdgeInsets.symmetric(
                    vertical: LedgerSpacing.s14,
                    horizontal: LedgerSpacing.s12,
                  )
                : const EdgeInsets.symmetric(vertical: LedgerSpacing.s14)),
        decoration: unread || so.backgroundColor != null || so.side != null
            ? RawBoxDecoration(
                color: so.backgroundColor,
                borderRadius: ledgerRadius(t, so, RawCorner.small),
                gradient: so.backgroundColor != null || !unread
                    ? null
                    : LinearGradient(
                        colors: [
                          t.accentSubtle.withValues(alpha: .85),
                          t.accentSubtle.withValues(alpha: .25),
                        ],
                      ),
                border: so.side == null
                    ? null
                    : Border.fromBorderSide(so.side!),
                boxShadow: so.lift(null),
              )
            : null,
        child: row,
      ),
    );
  }
}

/// One thing that an action does, for a [LedgerEffects].
///
/// ```dart
/// LedgerEffect(icon: Icon(LucideIcons.ban), title: Text('Declined'), text: Text('New purchases and cash withdrawals.'), blocking: true)
/// ```
class LedgerEffect extends StatelessWidget {
  /// The effect [title], explained by [text].
  const LedgerEffect({
    required this.icon,
    required this.title,
    required this.text,
    this.blocking = false,
    this.style,
    super.key,
  });

  /// Its icon.
  final Widget icon;

  /// What happens.
  final Widget title;

  /// More about it, below the title.
  final Widget text;

  /// Whether it stops something: its icon has a dark border.
  final bool blocking;

  /// Its style, over [LedgerComponentThemes.notice].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('text', text))
      ..add(FlagProperty('blocking', value: blocking, ifTrue: 'blocking'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.notice],
      {if (blocking) WidgetState.error},
    );
    final words = so.textStyleOver(
      t.body.sized(14).line(20).colored(t.textSecondary),
    );
    return MergeSemantics(
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: LedgerSpacing.s12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LedgerSpacing.s14,
          children: [
            LedgerGlyph(
              icon,
              tone: blocking ? LedgerGlyphTone.inked : LedgerGlyphTone.plain,
              size: LedgerGlyphSize.dense,
              style: so.iconSize == null
                  ? null
                  : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ledgerText(
                    title,
                    style: words.semibold.colored(
                      so.foregroundColor ?? t.textPrimary,
                    ),
                  ),
                  ledgerText(text, style: words),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What an action does, as a list, such as in a dialog that asks about it.
///
/// ```dart
/// LedgerEffects(children: [LedgerEffect(icon: Icon(LucideIcons.ban), title: Text('Declined'), text: Text('New purchases and cash withdrawals.'), blocking: true), LedgerEffect(icon: Icon(LucideIcons.check), title: Text('Still goes through'), text: Text('Autopay on Nov 12, refunds and payments.'))])
/// ```
class LedgerEffects extends StatelessWidget {
  /// The effects in [children].
  const LedgerEffects({
    required this.children,
    this.ruled = false,
    this.style,
    super.key,
  });

  /// The effects.
  final List<LedgerEffect> children;

  /// Whether there is a line above the first one.
  final bool ruled;

  /// Its style, over [LedgerComponentThemes.notice].
  ///
  /// Uses only `sideColor`, `side` and `padding`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerEffect>('children', children))
      ..add(FlagProperty('ruled', value: ruled, ifTrue: 'ruled'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.notice], const {});
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.hairline);
    return Padding(
      // `.effects`: margin-top 6px.
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(top: LedgerSpacing.s6),
      child: Container(
        decoration: ruled ? BoxDecoration(border: Border(top: rule)) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++)
              // `.effect`: border-bottom 1px solid var(--rule-2), under its
              // room (a Container insets by the rule, as CSS's border does);
              // `.effect:last-child`: none.
              Container(
                decoration: BoxDecoration(
                  border: i == children.length - 1
                      ? null
                      : Border(bottom: rule),
                ),
                child: children[i],
              ),
          ],
        ),
      ),
    );
  }
}
