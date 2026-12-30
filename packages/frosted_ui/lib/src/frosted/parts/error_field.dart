import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';
import 'message_under.dart';
import 'well.dart';

/// A control without a background, as a calendar, that acts as a field, with
/// [errorText] below it. [builder] is told whether it has an error, from
/// [errorText] or from a form field round it.
Widget frostedErrorField({
  required String? errorText,
  required bool enabled,
  required Widget Function(BuildContext context, bool wrong) builder,
}) => RawInputDecorator(
  errorText: errorText,
  isError: errorText != null,
  enabled: enabled,
  mergeSemantics: false,
  // The part keeps the size and place it has alone; the message eases in
  // under it, as under a field.
  builder: (context, parts) => MessageUnder(
    control: parts.control,
    message: FrostedHintSlot(
      gap: FrostedChromeMetrics.fieldLabelGap,
      eased: true,
      child: switch (parts.error) {
        final error? => FrostedErrorText(child: error),
        null => null,
      },
    ),
  ),
  child: Builder(
    builder: (context) =>
        builder(context, RawInputDecorator.isErrorOf(context)),
  ),
);

/// Puts a pale red behind [child] while [shown], for a control without glass of
/// its own.
Widget frostedTintBehind(
  BuildContext context, {
  required bool shown,
  required Widget child,
}) {
  final t = FrostedTheme.pageOf(context);
  const reach = 8.0;
  return Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: -reach,
        top: -reach,
        right: -reach,
        bottom: -reach,
        child: IgnorePointer(
          child: shown
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.colorScheme.overTint,
                    borderRadius: BorderRadius.circular(
                      t.corner(RawCorner.large, FrostedCorners.r18),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
      child,
    ],
  );
}
