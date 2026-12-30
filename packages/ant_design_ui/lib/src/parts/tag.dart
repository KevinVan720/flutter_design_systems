import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/wave.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'status.dart';

/// How an [AntTag] is coloured.
///
/// {@category Data}
enum AntTagVariant {
  /// A pale ground.
  filled,

  /// A pale ground with a line.
  outlined,

  /// The full colour with white words.
  solid,
}

/// A small word on a coloured ground: a label, a state.
///
/// Its colour is one of the twelve ([hue]) or says how something stands
/// ([status]); it is grey with neither.
///
/// ```dart
/// AntTag(hue: AntHue.purple, child: const Text('Design'))
/// ```
///
/// {@category Data}
class AntTag extends StatelessWidget {
  /// A tag that says [child].
  const AntTag({
    super.key,
    this.icon,
    this.hue,
    this.status = AntStatus.neutral,
    this.variant = AntTagVariant.filled,
    this.onClose,
    this.closeLabel,
    this.style,
    required this.child,
  });

  /// An icon before the word.
  final Widget? icon;

  /// Its colour.
  final AntHue? hue;

  /// What it says about something, where it has no [hue].
  final AntStatus status;

  /// How it is coloured.
  final AntTagVariant variant;

  /// Takes it away: a cross at its end when given.
  final VoidCallback? onClose;

  /// What a screen reader calls the cross; the reader's word for removing it
  /// when null.
  final String? closeLabel;

  /// Its look over [AntThemeData.tagStyle]: the ground, the line, the word, the
  /// corner and the padding.
  final AntStyle? style;

  /// The word.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).tagStyle,
    ], const {});
    final c = part.colors;
    final clear = c.border.withValues(alpha: 0);
    final Color fill, line, ink;
    // A phone's are in the full colour, or a line without a ground.
    if (part.isMobile) {
      final own = hue == null
          ? antStatusTone(c, status)?.base ?? c.textSecondary
          : c.hue(hue!)[6];
      (fill, line, ink) = variant == AntTagVariant.outlined
          ? (own.withValues(alpha: 0), own, own)
          : (own, own, c.onSolid);
    } else if (hue case final hue?) {
      final p = c.hue(hue);
      (fill, line, ink) = switch (variant) {
        AntTagVariant.solid => (p[6], clear, c.onSolid),
        AntTagVariant.outlined => (p[1], p[3], p[7]),
        AntTagVariant.filled => (p[1], clear, p[7]),
      };
    } else if (antStatusTone(c, status) case final tone?) {
      (fill, line, ink) = switch (variant) {
        AntTagVariant.solid => (tone.base, clear, c.onSolid),
        AntTagVariant.outlined => (tone.bg, tone.border, tone.base),
        AntTagVariant.filled => (tone.bg, clear, tone.base),
      };
    } else {
      final ground = Color.alphaBlend(c.fillTertiary, c.container);
      (fill, line, ink) = switch (variant) {
        AntTagVariant.solid => (c.solid, clear, c.onNeutral),
        AntTagVariant.outlined => (ground, c.border, c.text),
        AntTagVariant.filled => (ground, clear, c.text),
      };
    }
    final words = part.isMobile
        ? part.type.small.copyWith(
            fontSize: part.type.small.fontSize! * 11 / 13,
            height: 1,
          )
        : part.type.small;
    final close = onClose;
    final seen = part.ink(ink);
    final room = part.padding(
      part.isMobile
          ? const EdgeInsets.symmetric(horizontal: 5, vertical: 3)
          : const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
    );
    final tag = part.surface(
      AntFace(
        fill: fill,
        line: line,
        radius: part.isMobile ? part.corners.xs : part.corners.sm,
      ),
      child: Padding(
        padding: room,
        child: DefaultTextStyle(
          style: part.text(words, seen),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: IconTheme.merge(
            data: IconThemeData(
              color: part.iconInk(ink),
              size: part.look.iconSize ?? words.fontSize,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon case final icon?) ...[
                  icon,
                  SizedBox(width: part.isMobile ? 4 : 7),
                ],
                Flexible(child: child),
                if (close != null) ...[
                  const SizedBox(width: 3),
                  _Cross(
                    label:
                        closeLabel ??
                        RawWidgetsLocalizations.of(context).closeButtonLabel,
                    ink: hue == null && status == AntStatus.neutral
                        ? c.textTertiary
                        : seen,
                    over: hue == null && status == AntStatus.neutral
                        ? c.text
                        : seen,
                    onPressed: close,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (close == null) return tag;
    final after = room.resolve(part.direction);
    return _CrossReach(
      least: RawTapTargets.of(context).sizeOn(),
      middle:
          (part.direction == TextDirection.ltr ? after.right : after.left) +
          (part.type.small.fontSize! - 2) / 2,
      atRight: part.direction == TextDirection.ltr,
      child: tag,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntHue>('hue', hue, defaultValue: null))
      ..add(EnumProperty<AntStatus>('status', status))
      ..add(EnumProperty<AntTagVariant>('variant', variant))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// Gives the cross at a tag's end the end of the tag, and a little round it.
class _CrossReach extends SingleChildRenderObjectWidget {
  const _CrossReach({
    required this.least,
    required this.middle,
    required this.atRight,
    required Widget super.child,
  });

  final Size least;
  // How far from the tag's end the middle of the cross is.
  final double middle;
  final bool atRight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCrossReach()..aim(this);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderCrossReach).aim(this);
}

class _RenderCrossReach extends RenderProxyBox {
  late _CrossReach _of;

  // It changes nothing that is drawn or laid out.
  void aim(_CrossReach of) => _of = of;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final cross = Offset(
      _of.atRight ? size.width - _of.middle : _of.middle,
      size.height / 2,
    );
    final reach = Rect.fromCenter(
      center: cross,
      width: _of.least.width,
      height: math.max(size.height, _of.least.height),
    );
    return reach.contains(position)
        ? antHit(result, child!, cross)
        : super.hitTest(result, position: position);
  }
}

class _Cross extends StatelessWidget {
  const _Cross({
    required this.label,
    required this.ink,
    required this.over,
    required this.onPressed,
  });

  final String label;
  final Color ink, over;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AntReach(
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        final part = AntPart(context, const [], states);
        final small = part.type.small.fontSize!;
        return AntPressable(
          minSize: Size.zero,
          child: part.surface(
            AntFace(radius: part.corners.xs, focusGap: 0),
            child: AntIcon(
              AntIcons.closeOutlined,
              size: small - 2,
              color: part.isHovered || part.isPressed ? over : ink,
            ),
          ),
        );
      },
    ),
  );
}

/// A tag that is on or off: grey words that turn white on blue. Several are a
/// quick filter.
///
/// ```dart
/// AntCheckableTag(
///   checked: mine,
///   onChanged: (value) => setState(() => mine = value),
///   child: const Text('Mine'),
/// )
/// ```
///
/// {@category Data}
class AntCheckableTag extends StatelessWidget {
  /// A tag that says [child].
  const AntCheckableTag({
    super.key,
    required this.checked,
    required this.onChanged,
    this.icon,
    this.focusNode,
    this.semanticLabel,
    this.statesController,
    this.style,
    required this.child,
  });

  /// Whether it is on.
  final bool checked;

  /// Called with whether it is on; null turns it off for good.
  final ValueChanged<bool>? onChanged;

  /// An icon before the word.
  final Widget? icon;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// What a screen reader says in place of the word.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AntThemeData.tagStyle].
  final AntStyle? style;

  /// The word.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).tagStyle];
    final change = onChanged;
    return AntWave(
      builder: (context, wave) => RawButton(
        onPressed: change == null
            ? null
            : () {
                wave.play();
                change(!checked);
              },
        selected: checked,
        semanticSelected: checked,
        focusNode: focusNode,
        semanticLabel: semanticLabel,
        excludeSemantics: semanticLabel != null,
        statesController: statesController,
        mouseCursor: AntPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = AntPart(context, layers, states);
          final c = part.colors;
          final Color fill, ink;
          if (part.isDisabled && !part.isMobile) {
            fill = c.fillTertiary.withValues(alpha: checked ? null : 0);
            ink = c.textQuaternary;
          } else if (part.isPressed && !part.isMobile) {
            (fill, ink) = (c.primary.active, c.onSolid);
          } else if (checked) {
            (fill, ink) = (
              part.isMobile
                  ? c.primary.bg
                  : part.isHovered
                  ? c.primary.hover
                  : c.primary.base,
              part.isMobile ? c.primary.base : c.onSolid,
            );
          } else {
            fill = part.isMobile
                ? c.fillTertiary
                : c.fillSecondary.withValues(alpha: part.isHovered ? null : 0);
            ink = part.isHovered ? c.primary.base : c.text;
          }
          final phone = part.isMobile;
          final words = phone ? part.type.base : part.type.small;
          final face = AntFace(
            fill: fill,
            radius: phone ? part.corners.xs : part.corners.sm,
          );
          return AntPressable(
            child: antPale(
              part,
              wave.round(
                color: c.primary.base,
                corners: part.cornersOf(face),
                child: CustomPaint(
                  foregroundPainter: phone && checked
                      ? _Corner(
                          c.primary.base,
                          rtl: part.direction == TextDirection.rtl,
                        )
                      : null,
                  child: part.surface(
                    face,
                    child: Padding(
                      padding: part.padding(
                        phone
                            ? const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              )
                            : const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 1,
                              ),
                      ),
                      child: AntWords(
                        style: part.text(words, part.ink(ink)),
                        icon: part.iconInk(ink),
                        iconSize: part.look.iconSize,
                        maxLines: 1,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            ?icon,
                            Flexible(child: child),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('checked', value: checked, ifTrue: 'on'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The blue corner with a tick of a phone's chosen piece.
class _Corner extends CustomPainter {
  const _Corner(this.color, {required this.rtl});

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final w = size.width, h = size.height;
    canvas
      ..drawPath(
        Path()
          ..moveTo(w - 20, h)
          ..lineTo(w, h - 16)
          ..lineTo(w, h)
          ..close(),
        Paint()..color = color,
      )
      ..drawPath(
        Path()
          ..moveTo(w - 9.2, h - 4.6)
          ..lineTo(w - 6.6, h - 2.4)
          ..lineTo(w - 2.6, h - 7),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFFFFFFFF),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Corner old) => old.color != color || old.rtl != rtl;
}
