import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'cross.dart';
import 'status.dart';

/// Something the reader should know, in the page and there for as long as it is
/// so. For something that just happened show a message.
///
/// ```dart
/// AntAlert(
///   status: AntStatus.warning,
///   title: const Text('Your trial ends on Friday'),
///   description: const Text('Choose a plan to keep the reports.'),
///   action: AntButton(
///     size: AntSize.small,
///     onPressed: openPlans,
///     child: const Text('See the plans'),
///   ),
/// )
/// ```
///
/// {@category Feedback}
class AntAlert extends StatelessWidget {
  /// A box that says [title].
  const AntAlert({
    super.key,
    required this.title,
    this.description,
    this.status = AntStatus.processing,
    this.showIcon = true,
    this.icon,
    this.banner = false,
    this.action,
    this.onClose,
    this.style,
  });

  /// What it says.
  final Widget title;

  /// More about it, under the [title].
  final Widget? description;

  /// What its colour and its sign say; [AntStatus.processing] is only
  /// something to know, blue.
  final AntStatus status;

  /// Whether a sign stands before it.
  final bool showIcon;

  /// A sign of its own, in place of the status's.
  final Widget? icon;

  /// Whether it goes from edge to edge at the top of a page, without a line and
  /// without corners.
  final bool banner;

  /// What stands at its end: a small button.
  final Widget? action;

  /// Called by a cross at its end; no cross when null.
  final VoidCallback? onClose;

  /// Its look over [AntThemeData.alertStyle]: the box, its line, the words, the
  /// sign, the corner and the padding.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).alertStyle,
    ], const {});
    return Semantics(
      container: true,
      liveRegion: status == AntStatus.error,
      child: part.isMobile ? _phone(part) : _wide(part),
    );
  }

  Widget get _sign =>
      icon ??
      AntIcon(switch (status) {
        AntStatus.success => AntIcons.checkCircleFilled,
        AntStatus.warning => AntIcons.exclamationCircleFilled,
        AntStatus.error => AntIcons.closeCircleFilled,
        _ => AntIcons.infoCircleFilled,
      });

  Widget _wide(AntPart part) {
    final c = part.colors;
    final m = part.metrics;
    final type = part.type;
    final tone = antStatusTone(c, status);
    final more = description;
    final ink = part.ink(c.text);
    final line = type.base.fontSize! * type.base.height!;
    // The sign and the cross stand on the first line.
    Widget first(Widget child, double line) => SizedBox(
      height: MediaQuery.textScalerOf(part.context).scale(line),
      child: Center(widthFactor: 1, child: child),
    );
    final strong = type.large.copyWith(height: type.base.height);
    final head = more == null ? line : strong.fontSize! * strong.height!;
    final edge = banner ? 0.0 : 1.0;
    return part.surface(
      AntFace(
        fill: tone?.bg ?? c.fillQuaternary,
        line: banner ? null : tone?.border ?? c.border,
        radius: banner ? 0 : part.corners.lg,
      ),
      child: Padding(
        padding: part.padding(
          more == null
              ? EdgeInsets.symmetric(
                  horizontal: 12 + edge,
                  vertical: m.xs + edge,
                )
              : EdgeInsets.symmetric(
                  horizontal: m.lg + edge,
                  vertical: (m.lg == 24 ? 20 : m.lg) + edge,
                ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showIcon) ...[
              first(
                IconTheme.merge(
                  data: IconThemeData(
                    color: part.iconInk(tone?.base ?? c.textTertiary),
                    size:
                        part.look.iconSize ??
                        (more == null
                            ? type.base.fontSize
                            : type.heading3.fontSize),
                  ),
                  child: _sign,
                ),
                head,
              ),
              SizedBox(width: more == null ? m.xs : m.sm),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: m.xs,
                children: [
                  DefaultTextStyle(
                    style: part.text(more == null ? type.base : strong, ink),
                    child: title,
                  ),
                  if (more != null)
                    DefaultTextStyle(
                      style: part.text(type.base, ink),
                      child: more,
                    ),
                ],
              ),
            ),
            if (action case final action?) ...[SizedBox(width: m.xs), action],
            if (onClose case final close?) ...[
              SizedBox(width: m.xs),
              first(AntCross(onPressed: close), head),
            ],
          ],
        ),
      ),
    );
  }

  // A phone's notice: a bar in stronger colours.
  Widget _phone(AntPart part) {
    final c = part.colors;
    final tone = antStatusTone(c, status);
    final (fill, line, own) = c.isStrong
        ? (tone?.bg ?? c.fillTertiary, tone?.base ?? c.border, c.text)
        : switch (status) {
            AntStatus.neutral => (c.textTertiary, c.textTertiary, c.onSolid),
            AntStatus.processing => (
              const Color(0xFFD0E4FF),
              const Color(0xFFBCD8FF),
              c.primary.base,
            ),
            AntStatus.success => (
              const Color(0xFFD1FFF0),
              const Color(0xFFA8F0D8),
              c.success.base,
            ),
            AntStatus.warning => (
              const Color(0xFFFFF9ED),
              const Color(0xFFFFF3E9),
              const Color(0xFFFF6430),
            ),
            AntStatus.error => (
              c.error.base,
              const Color(0xFFD9281E),
              const Color(0xFFFFFFFF),
            ),
          };
    final ink = part.ink(own);
    final edge = part.look.sideColor ?? line;
    final words = part.text(part.type.base.copyWith(height: 22 / 15), ink);
    final more = description;
    return ClipRRect(
      borderRadius:
          part.look.borderRadius?.resolve(part.direction) ?? BorderRadius.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: part.look.backgroundColor ?? fill,
          border: Border.symmetric(horizontal: BorderSide(color: edge)),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          ),
          child: Row(
            children: [
              if (showIcon) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    color: part.iconInk(ink),
                    size: part.look.iconSize ?? 18,
                  ),
                  child: _sign,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: DefaultTextStyle(
                  style: words,
                  child: more == null
                      ? title
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DefaultTextStyle.merge(
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                              child: title,
                            ),
                            more,
                          ],
                        ),
                ),
              ),
              if (action case final action?) ...[
                const SizedBox(width: 12),
                action,
              ],
              if (onClose case final close?) ...[
                const SizedBox(width: 12),
                AntCross(size: 18, color: ink, onPressed: close),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntStatus>('status', status))
      ..add(FlagProperty('banner', value: banner, ifTrue: 'banner'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
