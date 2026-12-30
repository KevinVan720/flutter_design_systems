/// A message on the page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';
import '../../parts/content.dart';

import '../../parts/end_glyph.dart';

/// What a [LedgerBanner] is about, which sets its colour and its icon.
enum LedgerBannerTone {
  /// News.
  note,

  /// Something that went well.
  done,

  /// Something to look at.
  mind,

  /// Something that went wrong.
  wrong,
}

/// A message that stays on the page, such as a declined card.
///
/// A screen reader reads it as it appears if [tone] is [LedgerBannerTone.mind]
/// or [LedgerBannerTone.wrong].
///
/// ```dart
/// LedgerBanner(title: Text('Your October statement is ready'), tone: LedgerBannerTone.note, actionLabel: Text('Open'), onAction: () {})
/// ```
class LedgerBanner extends StatelessWidget {
  // The glyph's middle set on the first line's cap height: its box dropped a
  // point below the line's top.
  static const double _glyphDrop = 1;

  /// A banner with [title].
  const LedgerBanner({
    required this.title,
    this.text,
    this.tone = LedgerBannerTone.note,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.style,
    super.key,
  }) : assert((actionLabel == null) == (onAction == null));

  /// What happened.
  final Widget title;

  /// More about it, below the title.
  final Widget? text;

  /// What it is about, which sets its colour and its icon.
  final LedgerBannerTone tone;

  /// The label of its button. Give [onAction] with it.
  final Widget? actionLabel;

  /// Called when its button is pressed. Give [actionLabel] with it.
  final VoidCallback? onAction;

  /// Called by the close button; null shows none.
  final VoidCallback? onDismiss;

  /// Its style, over [LedgerComponentThemes.banner]. `foregroundColor` and
  /// `textStyle` are the title's; [tone] keeps its colour. With
  /// [LedgerBannerTone.wrong] it has the state `error`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('text', text, defaultValue: null))
      ..add(EnumProperty<LedgerBannerTone>('tone', tone))
      ..add(ledgerSlotProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final (stroke, role, glyph) = switch (tone) {
      LedgerBannerTone.note => (t.textPrimary, RawGlyph.info, LucideIcons.info),
      LedgerBannerTone.done => (
        t.moneyIn,
        RawGlyph.success,
        LucideIcons.circleCheck,
      ),
      LedgerBannerTone.mind => (
        t.warning,
        RawGlyph.warning,
        LucideIcons.triangleAlert,
      ),
      LedgerBannerTone.wrong => (
        t.danger,
        RawGlyph.error,
        LucideIcons.circleAlert,
      ),
    };
    final urgent =
        tone == LedgerBannerTone.wrong || tone == LedgerBannerTone.mind;
    final close = onDismiss;
    final so = LedgerStyleOf(
      [style, t.components.banner],
      {if (tone == LedgerBannerTone.wrong) WidgetState.error},
    );
    final ground = so.paper(
      BoxDecoration(
        color: t.surface,
        borderRadius: ledgerRadius(t, so, RawCorner.medium),
        border: Border.all(color: t.border),
      ),
    );
    return Semantics(
      container: true,
      liveRegion: urgent,
      child: so.bounded(
        DecoratedBox(
          decoration: ground,
          child: ClipRRect(
            borderRadius:
                ground.borderRadius ?? ledgerStep(t, RawCorner.medium),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: _stroke,
                    child: ColoredBox(color: stroke),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          so.padding(Directionality.of(context)) ??
                          const EdgeInsetsDirectional.fromSTEB(
                            LedgerSpacing.s12,
                            LedgerSpacing.s12,
                            LedgerSpacing.s4,
                            LedgerSpacing.s12,
                          ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: LedgerSpacing.s10,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: _glyphDrop),
                            child: LedgerRoleGlyph(
                              role,
                              glyph,
                              size: so.iconSize ?? LedgerIconSize.i18,
                              color: stroke,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: LedgerSpacing.s2,
                              children: [
                                ledgerText(
                                  title,
                                  style: so.textStyleIn(
                                    t.rowTitle,
                                    so.foregroundColor ?? t.textPrimary,
                                  ),
                                ),
                                if (text case final line?)
                                  ledgerText(
                                    line,
                                    style: t.bodySmall.colored(t.textSecondary),
                                  ),
                                if (actionLabel case final act?)
                                  LedgerButton.text(
                                    act,
                                    size: LedgerButtonSize.small,
                                    onPressed: onAction,
                                  ),
                              ],
                            ),
                          ),
                          if (close != null)
                            LedgerIconButton(
                              const LedgerRoleGlyph(
                                RawGlyph.close,
                                LucideIcons.x,
                              ),
                              semanticLabel: RawWidgetsLocalizations.of(context)
                                  .closeButtonLabel,
                              size: LedgerIconButtonSize.small,
                              tapAlignment: AlignmentDirectional.topEnd,
                              onPressed: close,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _stroke = 3;
}
