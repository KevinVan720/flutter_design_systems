import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'status.dart';

/// The result of an action, for a whole page or a card: an icon, a title, a
/// text and buttons.
///
/// ```dart
/// AntResult(
///   status: AntStatus.success,
///   title: const Text('The film is published'),
///   subtitle: const Text('Everyone with the link can watch it.'),
///   actions: [AntButton(onPressed: open, child: const Text('Open it'))],
/// )
/// ```
///
/// {@category Feedback}
class AntResult extends StatelessWidget {
  /// A result with [title].
  const AntResult({
    super.key,
    this.status = AntStatus.processing,
    this.icon,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.style,
    this.child,
  });

  /// The status, which sets the icon and its colour. [AntStatus.processing], in
  /// blue, is for information.
  final AntStatus status;

  /// The icon or picture, instead of that of the [status].
  final Widget? icon;

  /// The title.
  final Widget title;

  /// A text below the title.
  final Widget? subtitle;

  /// The buttons.
  final List<Widget> actions;

  /// Its style, over [AntThemeData.resultStyle]. The text is that of the title.
  ///
  /// Uses only `foregroundColor`, `textStyle`, `iconColor`, `iconSize` and
  /// `padding`.
  final AntStyle? style;

  /// More content at the bottom, on a grey background.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).resultStyle,
    ], const {});
    final c = part.colors;
    final m = part.metrics;
    final type = part.type;
    final phone = part.isMobile;
    final tone = antStatusTone(c, status);
    final under = subtitle;
    final more = child;
    return Semantics(
      container: true,
      child: Padding(
        padding: part.padding(
          phone
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 32)
              : EdgeInsets.symmetric(horizontal: 32, vertical: m.lg * 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: IconTheme.merge(
                data: IconThemeData(
                  color: part.iconInk(
                    phone && status == AntStatus.success
                        ? c.primary.base
                        : tone?.base ?? c.textTertiary,
                  ),
                  size:
                      part.look.iconSize ??
                      (phone ? 48 : type.heading3.fontSize! * 3),
                ),
                child: Padding(
                  padding: EdgeInsets.all(phone ? 8 : 0),
                  child:
                      icon ??
                      AntIcon(switch (status) {
                        AntStatus.success => AntIcons.checkCircleFilled,
                        AntStatus.warning => AntIcons.warningFilled,
                        AntStatus.error => AntIcons.closeCircleFilled,
                        _ => AntIcons.exclamationCircleFilled,
                      }),
                ),
              ),
            ),
            SizedBox(height: phone ? 20 : m.lg),
            Semantics(
              header: true,
              child: DefaultTextStyle(
                style: part.text(
                  phone
                      ? type.large.copyWith(fontSize: 18, height: 1.4)
                      : type.heading3.copyWith(fontWeight: FontWeight.w400),
                  part.ink(c.text),
                ),
                textAlign: TextAlign.center,
                child: title,
              ),
            ),
            if (under != null) ...[
              SizedBox(height: phone ? 8 : m.xs),
              DefaultTextStyle(
                style: (phone ? type.small.copyWith(height: 1.4) : type.base)
                    .copyWith(color: c.textTertiary),
                textAlign: TextAlign.center,
                child: under,
              ),
            ],
            if (actions.isNotEmpty) ...[
              SizedBox(height: under == null && !phone ? 24 + m.xs : 24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: actions,
              ),
            ],
            if (more != null) ...[
              SizedBox(height: m.lg),
              ColoredBox(
                color: c.fillQuaternary,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: phone ? 12 : m.base * 2.5,
                    vertical: phone ? 12 : m.lg,
                  ),
                  child: more,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntStatus>('status', status))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
