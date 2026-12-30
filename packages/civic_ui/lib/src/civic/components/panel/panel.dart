import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/fit_words.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A large message at the end of a form that says it was sent, with something
/// to keep, such as a number.
///
/// ```dart
/// CivicConfirmationPanel(
///   title: Text('Application sent'),
///   child: Column(children: [
///     const Text('Your reference number'),
///     Text('BRM-4821-K', style: context.civicText.code),
///   ]),
/// )
/// ```
class CivicConfirmationPanel extends StatelessWidget {
  /// A message with [title].
  const CivicConfirmationPanel({
    super.key,
    required this.title,
    this.child,
    this.style,
  });

  /// What was done, as the heading of the page.
  final Widget title;

  /// What people need to keep, such as a reference number.
  final Widget? child;

  /// Its style, over [CivicThemeData.panelStyle].
  ///
  /// Doesn't use `edge` and `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final body = child;
    final so = RawStyleOf([style, t.panelStyle], const {});
    // In dark mode the block keeps a deep green under white words, as in light
    // mode, rather than the light green dark mode's success words take: a
    // result, not the brightest thing on the screen.
    final night = t.isDark && so.backgroundColor == null;
    final fill =
        so.backgroundColor ??
        (night
            ? HSLColor.fromColor(t.success).withLightness(0.24).toColor()
            : t.success);
    final words =
        so.foregroundColor ?? (night ? const Color(0xFFFFFFFF) : t.onSuccess);
    // An app's outline and side as given; Civic's square block without.
    final outline = civicGivenOutline(t, so);
    return Semantics(
      container: true,
      child: civicSized(
        so,
        civicCast(
          so.shadows,
          outline ?? const RoundedRectangleBorder(),
          civicFilled(
            fill,
            outline,
            Padding(
              padding:
                  so.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(CivicSpacing.s32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: CivicSpacing.s16,
                children: [
                  Semantics(
                    header: true,
                    child: civicFitSlot(
                      title,
                      textAlign: TextAlign.center,
                      style: text.headingXL
                          .merge(so.textStyle)
                          .copyWith(color: words),
                    ),
                  ),
                  if (body != null)
                    DefaultTextStyle(
                      textAlign: TextAlign.center,
                      style: text.headingS.copyWith(
                        color: words,
                        fontWeight: FontWeight.w400,
                      ),
                      child: body,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// An important message at the top of a page, such as an outage or a deadline.
///
/// [tone] sets its colour. Say in [title] what kind of message it is, since not
/// everybody sees the colour.
///
/// ```dart
/// CivicNotificationBanner(
///   title: Text('Important'),
///   child: const Text('Permits for Zone C are paused until 1 December.'),
/// )
/// ```
class CivicNotificationBanner extends StatelessWidget {
  /// A message with [title] and [child].
  const CivicNotificationBanner({
    super.key,
    required this.title,
    required this.child,
    this.tone = CivicTone.info,
    this.announce,
    this.style,
  });

  /// The title, such as "Important" or "Success".
  final Widget title;

  /// The message.
  final Widget child;

  /// The kind of message, which sets the colour. [CivicTone.neutral] looks like
  /// [CivicTone.info].
  final CivicTone tone;

  /// Whether a screen reader says it when it appears; when null, only for a
  /// success or an error.
  final bool? announce;

  /// Its style, over [CivicThemeData.bannerStyle].
  ///
  /// Doesn't use `edge` and `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.bannerStyle], const {});
    // A warning's band is the warning tone's deep words in light mode and that
    // amber made deep in dark mode, white words on both: a caution, apart from
    // the focus plate's yellow.
    final amber = t.tones[CivicTone.warning]?.$2 ?? const Color(0xFF5C4300);
    final warning = t.isDark
        ? HSLColor.fromColor(amber).withLightness(0.26).toColor()
        : amber;
    final (fill, words) = switch (tone) {
      CivicTone.success => (t.success, t.onSuccess),
      CivicTone.warning => (warning, const Color(0xFFFFFFFF)),
      CivicTone.error => (t.danger, t.onDanger),
      CivicTone.info || CivicTone.neutral => (t.action, t.onAction),
    };
    final band = so.backgroundColor ?? fill;
    final onBand = so.foregroundColor ?? words;
    // An app's outline as given: the frame takes it, and the well inside
    // follows it, concentric.
    final outline = civicGivenOutline(t, so);
    final direction = Directionality.of(context);
    final heading = Semantics(
      header: true,
      child: civicText(title, text.label.copyWith(color: onBand)),
    );
    final message = ColoredBox(
      color: t.background,
      child: Padding(
        padding:
            so.padding(direction) ?? const EdgeInsets.all(CivicSpacing.s16),
        child: DefaultTextStyle(
          style: text.headingS.merge(so.textStyle),
          child: child,
        ),
      ),
    );
    const room = EdgeInsets.fromLTRB(
      CivicSpacing.s16,
      0,
      CivicSpacing.s16,
      CivicSpacing.s4,
    );
    final side = so.side;
    return Semantics(
      container: true,
      liveRegion:
          announce ?? (tone == CivicTone.success || tone == CivicTone.error),
      child: civicSized(
        so,
        side != null && outline != null
            ? _sided(
                outline,
                side,
                band,
                t.background,
                so.shadows,
                direction,
                room,
                heading,
                message,
              )
            : DecoratedBox(
                decoration: switch (outline) {
                  final shape? => RawShapeDecoration(
                    color: band,
                    shape: shape,
                    shadows: so.shadows,
                  ),
                  // Square, as the error summary and the panel are.
                  null => RawBoxDecoration(
                    color: band,
                    border: Border.all(color: band, width: CivicMetrics.bar),
                    boxShadow: so.shadows,
                  ),
                },
                // The band's colour frames the message all round.
                child: Padding(
                  padding: const EdgeInsets.all(CivicMetrics.bar),
                  child: _within(
                    outline,
                    direction,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(padding: room, child: heading),
                        message,
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(EnumProperty<CivicTone>('tone', tone, defaultValue: CivicTone.info))
      ..add(DiagnosticsProperty<bool>('announce', announce, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// A banner whose style gives a side: the side replaces the band's frame, as a
// Material part's side replaces its own outline: one ring, the side's width
// and colour, round the message's well; the band keeps its tone behind the
// title, and the words stand where Civic's frame leaves them.
Widget _sided(
  OutlinedBorder outline,
  BorderSide side,
  Color band,
  Color well,
  List<BoxShadow>? shadows,
  TextDirection direction,
  EdgeInsets room,
  Widget words,
  Widget message,
) {
  final w = side.width;
  final gap = math.max(0.0, CivicMetrics.bar - w);
  final plain = outline.copyWith(side: BorderSide.none);
  return DecoratedBox(
    decoration: RawShapeDecoration(color: well, shape: plain, shadows: shadows),
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: outline),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: plain, textDirection: direction),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ColoredBox(
              color: band,
              child: Padding(
                padding:
                    room + EdgeInsets.fromLTRB(w + gap, w + gap, w + gap, 0),
                child: words,
              ),
            ),
            Padding(padding: EdgeInsets.fromLTRB(w, 0, w, w), child: message),
          ],
        ),
      ),
    ),
  );
}

// [child] inside a frame of [outline], [CivicMetrics.bar] in: clipped to the
// outline drawn that far in, so its corners stand concentric; as it is in
// Civic's square frame.
Widget _within(
  OutlinedBorder? outline,
  TextDirection direction,
  Widget child,
) => outline == null
    ? child
    : ClipPath(
        clipper: ShapeBorderClipper(
          shape: civicInset(outline, CivicMetrics.bar, direction),
          textDirection: direction,
        ),
        child: child,
      );
