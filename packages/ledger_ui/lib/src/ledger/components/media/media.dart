/// A picture with a place held for it while it loads.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../parts/hatch.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A picture in a thin border, with a pattern in its place while it loads or
/// when it fails.
///
/// ```dart
/// LedgerMedia(image: const AssetImage('assets/photos/receipt.jpg'), caption: Text('Corner Market, Oct 27'), semanticLabel: 'The receipt from Corner Market')
/// ```
class LedgerMedia extends StatelessWidget {
  /// A picture of [image].
  const LedgerMedia({
    this.image,
    this.aspectRatio = 4 / 3,
    this.alignment = Alignment.center,
    this.caption,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(aspectRatio > 0);

  /// The picture; null shows the pattern.
  final ImageProvider? image;

  /// Its width divided by its height; the picture is cropped to it.
  final double aspectRatio;

  /// What stays in view when the picture is cropped.
  final Alignment alignment;

  /// The text below it; it is shown in capitals.
  final Widget? caption;

  /// The name for a screen reader; null: it skips the picture.
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.media].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('aspectRatio', aspectRatio))
      ..add(DiagnosticsProperty<Alignment>('alignment', alignment))
      ..add(ledgerSlotProperty('caption', caption, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.media], const {});
    final corners = ledgerRadius(t, so, RawCorner.small);
    final stand = _Engraving(glyph: so.iconSize);
    final picture = image;
    final framed = AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: corners,
          border: Border.fromBorderSide(
            so.side ?? BorderSide(color: so.sideColor ?? t.border),
          ),
        ),
        child: DecoratedBox(
          decoration: RawBoxDecoration(
            color: so.backgroundColor,
            borderRadius: corners,
            boxShadow: so.lift(null),
          ),
          child: ClipRRect(
            borderRadius: corners,
            child: picture == null
                ? stand
                : Image(
                    image: picture,
                    fit: BoxFit.cover,
                    alignment: alignment,
                    excludeFromSemantics: true,
                    frameBuilder: (context, child, frame, loaded) =>
                        loaded || frame != null ? child : stand,
                    errorBuilder: (context, error, stack) => stand,
                  ),
          ),
        ),
      ),
    );
    final words = caption;
    final body = words == null
        ? framed
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: LedgerSpacing.s8,
            children: [
              framed,
              ledgerText(
                words,
                upper: true,
                style: so.textStyleOver(t.meta.colored(t.textSecondary)),
              ),
            ],
          );
    final label = semanticLabel;
    final room = so.padding(Directionality.of(context));
    final placed = so.bounded(
      room == null ? body : Padding(padding: room, child: body),
    );
    return label == null
        ? ExcludeSemantics(excluding: words == null, child: placed)
        : Semantics(image: true, label: label, child: placed);
  }
}

/// The pattern in place of a picture.
class _Engraving extends StatelessWidget {
  const _Engraving({this.glyph});

  // The image glyph's size; null, 20.
  final double? glyph;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return CustomPaint(
      painter: _Hatch(paper: t.surfaceAlt, line: t.hatchColor),
      child: Center(
        child: Icon(
          LucideIcons.image,
          size: glyph ?? LedgerIconSize.i20,
          color: t.textTertiary,
        ),
      ),
    );
  }
}

class _Hatch extends CustomPainter {
  const _Hatch({required this.paper, required this.line});

  final Color paper;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = paper)
      ..drawPath(
        ledgerHatch((x, y) => true, 0, 0, size.width, size.height, 6, step: 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .6
          ..color = line,
      );
  }

  @override
  bool shouldRepaint(_Hatch old) => old.paper != paper || old.line != line;
}
