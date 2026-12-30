import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/hatch.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// Ledger's logo.
///
/// ```dart
/// LedgerBrandMark()
/// ```
class LedgerBrandMark extends StatelessWidget {
  /// The logo, [size] wide.
  const LedgerBrandMark({
    this.size = LedgerChromeMetrics.brandMark,
    this.color,
    super.key,
  }) : assert(size > 0);

  /// Its width and height.
  final double size;

  /// Its colour; null takes the accent colour.
  final Color? color;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _BrandMarkPainter(color ?? context.ledgerTheme.accent),
    ),
  );
}

class _BrandMarkPainter extends CustomPainter {
  _BrandMarkPainter(this.color);

  final Color color;

  /// Its pattern.
  static final Path _hatch = ledgerHatch(
    (x, y) =>
        (x - 12) * (x - 12) + (y - 12) * (y - 12) <= 8.6 * 8.6 && y >= 12.9,
    2,
    12,
    22,
    22,
    2.3,
    step: 0.05,
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = 1.3;
    canvas.drawCircle(const Offset(12, 12), 10.6, stroke);
    canvas.drawLine(const Offset(1.4, 12), const Offset(22.6, 12), stroke);
    canvas.drawPath(_hatch, stroke..strokeWidth = 0.8);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) => old.color != color;
}

/// The size of a [LedgerWordmark].
enum LedgerWordmarkSize {
  /// As in the app bar of a phone.
  regular,

  /// As in the sidebar.
  large,
}

/// Ledger's logo with the app's name beside it.
///
/// ```dart
/// LedgerWordmark(Text('Wren'))
/// ```
///
/// ```dart
/// LedgerWordmark(Text('Wren'), size: LedgerWordmarkSize.large)
/// ```
class LedgerWordmark extends StatelessWidget {
  /// The logo with [name].
  const LedgerWordmark(
    this.name, {
    this.onTap,
    this.size = LedgerWordmarkSize.regular,
    this.style,
    super.key,
  });

  /// The app's name.
  final Widget name;

  /// Called when pressed, usually to go to the first page; null makes it only a
  /// picture.
  final VoidCallback? onTap;

  /// Its size.
  final LedgerWordmarkSize size;

  /// The app's name from the [Title] above [context]; null if there is none.
  static String? nameOf(BuildContext context) {
    final title = context.findAncestorWidgetOfExactType<Title>()?.title;
    return title == null || title.isEmpty ? null : title;
  }

  /// Its style, over [LedgerComponentThemes.topBar].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('name', name))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(EnumProperty<LedgerWordmarkSize>('size', size));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.topBar], const {});
    final type = so.textStyleOver(
      size == LedgerWordmarkSize.large
          ? t.wordmark.sized(LedgerChromeMetrics.wordmarkWide)
          : t.wordmark,
    );
    final room = so.padding(Directionality.of(context));
    // A logo: the name keeps its size with a large text, as the mark beside
    // it does, and stands in its bar (it is spoken whole).
    final mark = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: LedgerChromeMetrics.brandGap,
      children: [
        const LedgerBrandMark(),
        ledgerText(
          name,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: type,
        ),
      ],
    );
    // Laid out at the tap floor round the mark, so its height answers a
    // finger too.
    return RawTapTargetPadding(
      minSize: so.tapTargetSize,
      child: LedgerPressable(
        onTap: onTap,
        semanticLabel: LedgerLocalizations.of(context)
            .homeLabel(ledgerTextOf(name) ?? ''),
        role: LedgerPressRole.link,
        child: so.bounded(
          room == null ? mark : Padding(padding: room, child: mark),
        ),
      ),
    );
  }
}
