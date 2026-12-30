import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../parts/dashed.dart';
import '../../parts/end_glyph.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../receipt/receipt.dart';
import '../seal/seal.dart';
import '../structure/structure.dart';
import '../../parts/content.dart';

import '../../style.dart';
import '../../parts/styled.dart';

/// The serif font at [px].
TextStyle _serif(LedgerThemeData t, double px, double line, double em) =>
    t.title.sized(px).line(line).tracked(em);

/// A card with a short message, a stamp beside it and a note below.
///
/// ```dart
/// LedgerMemo(text: Text('Dining out is\n'), over: Text('\$36.40 over'), textAfter: Text('\nbudget.'), seal: const LedgerSeal(kicker: Text('Dining'), value: Text('Over'), foot: Text('+\$36.40'), tone: LedgerSealTone.over), leading: const LedgerMonogram('Blue Fern Café', size: LedgerMonogramSize.dense), note: Text('13 visits to Blue Fern Café\ncame to '), noteAmount: Text('\$84.25'), noteAfter: Text('.'), onTap: () {})
/// ```
class LedgerMemo extends StatelessWidget {
  /// A card that says [text], with [seal] and [note].
  const LedgerMemo({
    required this.text,
    required this.seal,
    required this.note,
    this.over,
    this.textAfter,
    this.leading,
    this.noteAmount,
    this.noteAfter,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The message.
  final Widget text;

  /// What follows [text] in red, such as how much is over a budget.
  final Widget? over;

  /// What follows [over].
  final Widget? textAfter;

  /// The stamp; its size is set by the card.
  final LedgerSeal seal;

  /// What is before the note, usually a [LedgerMonogram].
  final Widget? leading;

  /// The note below the message.
  final Widget note;

  /// An amount after the note.
  final Widget? noteAmount;

  /// What follows [noteAmount].
  final Widget? noteAfter;

  /// Called when the note is pressed; null makes it only text.
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.slip].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('text', text))
      ..add(ledgerSlotProperty('over', over, defaultValue: null))
      ..add(ledgerSlotProperty('textAfter', textAfter, defaultValue: null))
      ..add(DiagnosticsProperty<LedgerSeal>('seal', seal))
      ..add(ledgerSlotProperty('note', note))
      ..add(ledgerSlotProperty('noteAmount', noteAmount, defaultValue: null))
      ..add(ledgerSlotProperty('noteAfter', noteAfter, defaultValue: null))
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
    final so = LedgerStyleOf([style, t.components.slip], const {});
    // `.memo-text`: 400 28px/30px var(--serif), letter-spacing -.005em;
    // `.memo-text .over`: italic, var(--red).
    final words = so.textStyleOver(_serif(t, 28, 30, -.005));
    // `.memo-foot`: 13px/18px, var(--ink-2); `b.ink.mono`: 600, var(--ink),
    // the mono at 12, untracked.
    final foot = t.bodySmall.colored(t.textSecondary);
    final amount = t.amount
        .sized(12)
        .tracked(0)
        .line(18)
        .semibold
        .colored(t.textPrimary);
    final footRow = Container(
      // `.memo-foot`: margin-top 16px (the gap above), padding-top 14px,
      // border-top 1px solid var(--rule-2), gap 12px, align-items center.
      padding: const EdgeInsets.only(top: LedgerSpacing.s14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.hairline)),
      ),
      child: Row(
        spacing: LedgerSpacing.s12,
        children: [
          ?leading,
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  ledgerSpanOf(note),
                  if (noteAmount case final figure?)
                    TextSpan(style: amount, children: [ledgerSpanOf(figure)]),
                  if (noteAfter case final after?) ledgerSpanOf(after),
                ],
              ),
              style: foot,
            ),
          ),
          // `.memo-foot .go`: var(--ink-3), its glyph 16.
          ExcludeSemantics(
            child: LedgerEndGlyph(
              LucideIcons.chevronRight,
              role: RawGlyph.chevronEnd,
              size: 16,
              color: t.textTertiary,
            ),
          ),
        ],
      ),
    );
    final verdict = Text.rich(
      TextSpan(
        children: [
          ledgerSpanOf(text),
          if (over case final past?)
            TextSpan(
              style: words.italic.colored(t.over),
              children: [ledgerSpanOf(past)],
            ),
          if (textAfter case final after?) ledgerSpanOf(after),
        ],
      ),
      style: words,
    );
    // `.memo .seal`: 92 by 92.
    final stamp = LedgerSeal(
      kicker: seal.kicker,
      value: seal.value,
      foot: seal.foot,
      tone: seal.tone,
      size: LedgerSealSize.memo,
    );
    // At a large text size the seal is pressed under the verdict, at its
    // end, rather than squeeze the words down a narrow column beside it.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    return LedgerSlip(
      style: style,
      // `.memo`: padding 20px.
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.all(LedgerSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // `.memo-top`: flex, align-items center, space-between, gap 12px.
          if (larger)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LedgerSpacing.s12,
              children: [
                verdict,
                Align(alignment: AlignmentDirectional.centerEnd, child: stamp),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: LedgerSpacing.s12,
              children: [
                Flexible(child: verdict),
                stamp,
              ],
            ),
          const SizedBox(height: LedgerSpacing.s16),
          if (onTap == null)
            MergeSemantics(child: footRow)
          else
            MergeSemantics(
              child: LedgerPressable(
                focusNode: focusNode,
                autofocus: autofocus,
                onTap: onTap,
                role: LedgerPressRole.link,
                child: footRow,
              ),
            ),
        ],
      ),
    );
  }
}

/// A card with a note of one's own and its buttons, such as below a goal.
///
/// ```dart
/// LedgerMemoSlip(label: Text('On track'), note: Text('Flights in March, the rest by May.'), actions: [LedgerButton(Text('Add money'), icon: Icon(LucideIcons.plus), onPressed: () {})])
/// ```
class LedgerMemoSlip extends StatelessWidget {
  /// A card with [label], [note] and [actions].
  const LedgerMemoSlip({
    required this.label,
    required this.note,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// The small text above the note.
  final Widget label;

  /// The note.
  final Widget note;

  /// Its buttons, usually [LedgerButton]s.
  final List<Widget> actions;

  /// Its style, over [LedgerComponentThemes.slip].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ledgerSlotProperty('note', note));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    return LedgerSlip(
      style: style,
      // `.goal-memo`: padding 18px 20px 20px.
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.fromLTRB(
            LedgerSpacing.s20,
            18,
            LedgerSpacing.s20,
            LedgerSpacing.s20,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // `.goal-memo .label`: var(--ink-2).
          ledgerText(
            label,
            upper: true,
            style: t.label.colored(t.textSecondary),
          ),
          // `.memo-note`: margin-top 8px, 400 22px/27px var(--serif),
          // letter-spacing -.003em.
          const SizedBox(height: LedgerSpacing.s8),
          ledgerText(note, style: so.textStyleOver(_serif(t, 22, 27, -.003))),
          if (actions.isNotEmpty) ...[
            // `.memo-acts`: flex-wrap, gap 10px, margin-top 16px.
            const SizedBox(height: LedgerSpacing.s16),
            Wrap(
              spacing: LedgerSpacing.s10,
              runSpacing: LedgerSpacing.s10,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// The first sentence of a dialog, in large text.
///
/// ```dart
/// LedgerDialogLead(Text('Freezing stops the card, not the account.\nUnfreeze it any time.'))
/// ```
class LedgerDialogLead extends StatelessWidget {
  /// A sentence that says [text].
  const LedgerDialogLead(this.text, {this.style, super.key});

  /// What it says; each line is a paragraph.
  final Widget text;

  /// Its style, over [LedgerComponentThemes.slip].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ledgerSlotProperty('text', text));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    return Padding(
      // `.dialog-lead`: padding 12px 0 4px; 400 22px/27px var(--serif),
      // letter-spacing -.003em, var(--ink).
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(
            top: LedgerSpacing.s12,
            bottom: LedgerSpacing.s4,
          ),
      child: ledgerText(
        text,
        style: so.textStyleOver(_serif(t, 22, 27, -.003)),
      ),
    );
  }
}

/// The title of a page that says something is done, such as a payment that was
/// sent.
///
/// ```dart
/// LedgerDoneHead(meta: Text('Transfer sent · 9:41 AM'), title: Text('\$500.00 is on its way to'), emphasis: Text('Savings'))
/// ```
class LedgerDoneHead extends StatelessWidget {
  /// A title with [meta] above it.
  const LedgerDoneHead({
    required this.meta,
    required this.title,
    this.emphasis,
    this.style,
    super.key,
  });

  /// The small green text above the title, such as what happened and when.
  final Widget meta;

  /// The title.
  final Widget title;

  /// The end of the title, in green.
  final Widget? emphasis;

  /// Its style, over [LedgerComponentThemes.slip].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('meta', meta))
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('emphasis', emphasis, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    final wide = LedgerLayout.isWide(context);
    // `.done-t`: 400 32px/36px var(--serif), letter-spacing -.005em (44px/
    // 48px from 1024).
    final type = wide
        ? so.textStyleOver(_serif(t, 44, 48, -.005))
        : so.textStyleOver(_serif(t, 32, 36, -.005));
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // `.done-head .meta`: var(--green).
        ledgerText(meta, upper: true, style: t.meta.colored(t.accent)),
        // `.done-t`: margin-top 8px.
        const SizedBox(height: LedgerSpacing.s8),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              children: [
                ledgerSpanOf(title),
                if (emphasis case final words?)
                  TextSpan(
                    // `&nbsp;<em>`: italic, var(--green).
                    text: ' ',
                    style: type.italic.colored(t.accent),
                    children: [ledgerSpanOf(words)],
                  ),
              ],
            ),
            style: type,
          ),
        ),
      ],
    );
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: so.padding(Directionality.of(context)),
      child: head,
    );
  }
}

/// A row that adds up what isn't in the list, such as everything before this
/// month.
///
/// ```dart
/// LedgerBeforeRow(title: Text('Saved before Jun 1'), value: const LedgerAmount(790, tone: LedgerTone.moneyIn, showSign: true), subtitle: Text('3 contributions'))
/// ```
class LedgerBeforeRow extends StatelessWidget {
  /// A row with [title] and [value].
  const LedgerBeforeRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.icon = const Icon(LucideIcons.archive),
    this.style,
    super.key,
  });

  /// What it adds up.
  final Widget title;

  /// The sum, usually a [LedgerAmount].
  final Widget value;

  /// The text below the title, such as how many there are.
  final Widget? subtitle;

  /// Its icon.
  final Widget icon;

  /// Its style, over [LedgerComponentThemes.slip].
  ///
  /// Doesn't use `backgroundColor`, `overlayColor`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('subtitle', subtitle, defaultValue: null))
      ..add(ledgerSlotProperty('icon', icon));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    final subLine = ledgerSubLine(context, start: subtitle);
    final radius = ledgerRadius(
      t,
      so,
      RawCorner.small,
    ).resolve(Directionality.of(context));
    final mark = so.sized(BoxConstraints.tight(const Size(40, 44)));
    return MergeSemantics(
      child: Padding(
        // `.row`: padding 14px 0, its parts 14px apart.
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: LedgerSpacing.s14),
        child: Row(
          spacing: LedgerSpacing.s14,
          children: [
            // `.glyph-before`: 40 by 44, 1px dashed var(--ink-4), radius
            // var(--r-sheet), var(--ink-3); its glyph 16.
            ExcludeSemantics(
              child: CustomPaint(
                painter: LedgerDashedOutline(
                  radius: radius,
                  color: so.side?.color ?? so.sideColor ?? t.textFaint,
                ),
                child: ConstrainedBox(
                  constraints: mark,
                  child: Center(
                    child: ledgerIcon(
                      context,
                      icon,
                      size: so.iconSize ?? 16,
                      color: t.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LedgerLeaderLine(
                    // `.row-before .title`: 500, var(--ink-2).
                    start: ledgerText(
                      title,
                      style: so.textStyleIn(
                        t.rowTitle.medium,
                        so.foregroundColor ?? t.textSecondary,
                      ),
                    ),
                    end: value,
                  ),
                  if (subLine != null) ...[
                    const SizedBox(height: LedgerSpacing.s4),
                    subLine,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
