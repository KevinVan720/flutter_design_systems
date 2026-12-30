import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The picture in an [AntEmpty].
///
/// {@category Feedback}
enum AntEmptyImage {
  /// A large picture for a whole page. On a phone it is the simple one.
  standard,

  /// A small one, for a list or a card.
  simple,
}

/// A placeholder where there is nothing yet: a picture, a text and a button.
///
/// ```dart
/// AntEmpty(
///   description: const Text('No projects yet'),
///   child: AntButton(
///     type: AntButtonType.primary,
///     onPressed: createProject,
///     child: const Text('Create one'),
///   ),
/// )
/// ```
///
/// {@category Feedback}
class AntEmpty extends StatelessWidget {
  /// A placeholder with [description].
  const AntEmpty({
    super.key,
    this.description,
    this.image = AntEmptyImage.standard,
    this.picture,
    this.style,
    this.child,
  });

  /// The text below the picture; "No results" in the app's language when null.
  final Widget? description;

  /// Which picture is shown.
  final AntEmptyImage image;

  /// A picture of your own, instead of [image].
  final Widget? picture;

  /// Its style, over [AntThemeData.emptyStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `padding`.
  final AntStyle? style;

  /// A widget below the text, such as a button.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).emptyStyle,
    ], const {});
    final c = part.colors;
    final m = part.metrics;
    // A phone has one picture, the simple one.
    final simple = image == AntEmptyImage.simple || part.isMobile;
    final high = part.isMobile
        ? 41.0
        : simple
        ? m.controlHeightLarge
        : m.controlHeightLarge * 2.5;
    final foot = child;
    return Padding(
      padding: part.padding(
        EdgeInsets.symmetric(
          horizontal: part.isMobile ? 0 : m.xs,
          vertical: part.isMobile
              ? 24
              : simple
              ? 32
              : 0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: high,
              child:
                  picture ??
                  AspectRatio(
                    aspectRatio: simple ? 64 / 41 : 184 / 152,
                    child: CustomPaint(
                      painter: simple
                          ? _OpenBox(c, shadow: !part.isMobile)
                          : _Drawer(c),
                    ),
                  ),
            ),
          ),
          SizedBox(height: part.isMobile ? 8 : m.xs),
          DefaultTextStyle(
            style: part.text(
              part.isMobile
                  ? part.type.base.copyWith(fontSize: 14, height: antOwnLine)
                  : part.type.base,
              part.ink(
                part.isMobile && !c.isStrong
                    ? c.textQuaternary
                    : c.textTertiary,
              ),
            ),
            textAlign: TextAlign.center,
            child:
                description ??
                Text(RawWidgetsLocalizations.of(context).noResultsLabel),
          ),
          if (foot != null) ...[SizedBox(height: m.base), foot],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntEmptyImage>('image', image))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

final Map<String, Path> _shapes = {};
Path _shape(String d) => _shapes[d] ??= antSvgPath(d);

// The pictures' colours: a grey as it looks on the card.
extension on AntColors {
  Color onCard(Color grey) => Color.alphaBlend(grey, container);
}

class _OpenBox extends CustomPainter {
  const _OpenBox(this.c, {required this.shadow});

  final AntColors c;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = c.onCard(c.fill);
    final body = _shape(
      'M41.6 16c0-1.7 1-3 2.2-3H55v18.1c0 2.2-1.3 3.9-3 3.9H12c-1.7 0-3-1.7-3'
      '-3.9V13h11.2c1.2 0 2.2 1.3 2.2 3s1 2.9 2.2 2.9h14.8c1.2 0 2.2-1.4 2.2-3',
    );
    canvas
      ..scale(size.width / 64)
      ..translate(0, 1);
    if (shadow) {
      canvas.drawOval(
        const Rect.fromLTWH(0, 26, 64, 14),
        Paint()..color = c.onCard(c.fillTertiary),
      );
    }
    canvas
      ..drawPath(
        _shape('M55 12.8 44.9 1.3Q44 0 42.9 0H21.1q-1.2 0-2 1.3L9 12.8V22h46z'),
        line,
      )
      ..drawPath(body, Paint()..color = c.onCard(c.fillQuaternary))
      ..drawPath(body, line);
  }

  @override
  bool shouldRepaint(_OpenBox old) => old.c != c || old.shadow != shadow;
}

class _Drawer extends CustomPainter {
  const _Drawer(this.c);

  final AntColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final detail = Paint()..color = c.onCard(c.fill);
    final sign = Paint()..color = c.container;
    canvas
      ..scale(size.width / 184)
      ..save()
      ..translate(24, 31.7)
      ..drawOval(
        const Rect.fromLTWH(0, 94.2, 135.6, 25.4),
        Paint()..color = c.onCard(c.fillSecondary).withValues(alpha: 0.8),
      )
      ..drawPath(
        _shape(
          'M122 69.7 98.1 40.2a6 6 0 0 0-4.6-2.2H42.1a6 6 0 0 0-4.6 2.2l-24 '
          '29.5V85H122z',
        ),
        Paint()..color = c.onCard(c.textQuaternary),
      )
      ..drawPath(
        _shape(
          'M33.8 0h68a4 4 0 0 1 4 4v93.3a4 4 0 0 1-4 4h-68a4 4 0 0 1-4-4V4a4 4 '
          '0 0 1 4-4z',
        ),
        Paint()..color = c.onCard(c.fillTertiary),
      )
      ..drawPath(
        _shape(
          'M42.7 10h50.2a2 2 0 0 1 2 2v25a2 2 0 0 1-2 2H42.7a2 2 0 0 1-2-2V12a2 '
          '2 0 0 1 2-2m.2 39.8h49.8a2.3 2.3 0 1 1 0 4.5H42.9a2.3 2.3 0 0 1 '
          '0-4.5m0 11.7h49.8a2.3 2.3 0 1 1 0 4.6H42.9a2.3 2.3 0 0 1 0-4.6m79 '
          '43.5a7 7 0 0 1-6.8 5.4H20.5a7 7 0 0 1-6.7-5.4l-.2-1.8V69.7h26.3c2.9 '
          '0 5.2 2.4 5.2 5.4s2.4 5.4 5.3 5.4h34.8c2.9 0 5.3-2.4 '
          '5.3-5.4s2.3-5.4 5.2-5.4H122v33.5q0 1-.2 1.8',
        ),
        detail,
      )
      ..restore()
      ..drawPath(
        _shape(
          'm149.1 33.3-6.8 2.6a1 1 0 0 1-1.3-1.2l2-6.2q-4.1-4.5-4.2-10.4c0-10 '
          '10.1-18.1 22.6-18.1S184 8.1 184 18.1s-10.1 18-22.6 18q-6.8 '
          '0-12.3-2.8',
        ),
        detail,
      )
      ..translate(149.7, 15.4)
      ..drawCircle(const Offset(20.7, 3.2), 2.8, sign)
      ..drawPath(_shape('M5.7 5.6H0L2.9.7zM9.3.7h5v5h-5z'), sign);
  }

  @override
  bool shouldRepaint(_Drawer old) => old.c != c;
}
