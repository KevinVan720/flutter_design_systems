import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/relief.dart';
import '../../theme.dart';

/// The handles of selected text: a round one in the brand colour on touch
/// platforms, none on the desktop. The text fields use them by themselves.
///
/// ```dart
/// RawTextField(selectionControls: Fluent2TextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class Fluent2TextSelectionControls {
  /// The handles for a touch platform.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(22.0, 24.0),
    handleBuilder: (context, type, lineHeight) {
      final t = context.fluent2Theme;
      return CustomPaint(
        painter: _HandlePainter(t.accent, t.colors.neutralBackground1),
      );
    },
  );

  /// The handles for [platform]: [touch] on Android, iOS and Fuchsia, none on
  /// macOS, Windows and Linux.
  static TextSelectionControls forPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android ||
        TargetPlatform.fuchsia ||
        TargetPlatform.iOS => touch,
        _ => RawTextSelectionControls.platform(platform),
      };
}

class _HandlePainter extends CustomPainter {
  const _HandlePainter(this.fill, this.ring);

  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const radius = 6.0;
    final head = Offset(x, size.height - radius - 3);
    canvas
      ..drawRect(Rect.fromLTRB(x - 1, 0, x + 1, head.dy), Paint()..color = fill)
      ..drawCircle(head, radius + 2, Paint()..color = ring)
      ..drawCircle(head, radius, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.ring != ring;
}

/// The magnifier over text while a selection handle is dragged on Android and
/// iOS. The text fields use it by themselves.
///
/// ```dart
/// RawTextField(magnifierConfiguration: Fluent2TextMagnifier.configuration)
/// ```
class Fluent2TextMagnifier extends StatelessWidget {
  /// A magnifier for [magnifierInfo].
  const Fluent2TextMagnifier({
    super.key,
    required this.magnifierInfo,
    this.controller,
  });

  /// For a field's `magnifierConfiguration`: the magnifier on Android and iOS,
  /// none elsewhere.
  static const TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(magnifierBuilder: _build);

  static Widget? _build(
    BuildContext context,
    MagnifierController controller,
    ValueNotifier<MagnifierInfo> magnifierInfo,
  ) => switch (RawPlatformScope.of(context)) {
    TargetPlatform.android || TargetPlatform.iOS => Fluent2TextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
    ),
    _ => null,
  };

  /// Where the finger is.
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  /// Shows and hides the magnifier.
  final MagnifierController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radiusMedium),
          side: BorderSide(color: fluent2FloatingLine(t, t.shadows.shadow16)),
        ),
        shadows: t.shadows.shadow16,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ValueNotifier<MagnifierInfo>>(
          'magnifierInfo',
          magnifierInfo,
        ),
      )
      ..add(
        DiagnosticsProperty<MagnifierController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}
