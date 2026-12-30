import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A colour picker: an area for the shade, a slider for the hue and, with
/// [showAlpha], one for the opacity.
///
/// ```dart
/// NothingColorPicker(
///   value: color,
///   onChanged: (next) => setState(() => color = next),
/// )
/// ```
///
/// {@category Inputs}
class NothingColorPicker extends StatefulWidget {
  /// A picker with the colour [value].
  const NothingColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The chosen colour.
  final Color value;

  /// Called with the new colour while it changes.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be chosen.
  final bool showAlpha;

  /// Its style, over [NothingThemeData.pickerStyle]: the text, and the ring of
  /// the knobs ([NothingStyle.iconColor]).
  final NothingStyle? style;

  @override
  State<NothingColorPicker> createState() => _NothingColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(
        FlagProperty('showAlpha', value: showAlpha, ifTrue: 'with clearness'),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _NothingColorPickerState extends State<NothingColorPicker> {
  late final RawColorController _color = RawColorController(widget.value)
    ..addListener(_moved);
  bool _taking = false;

  @override
  void didUpdateWidget(NothingColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value == _color.color) return;
    _taking = true;
    _color.value = HSVColor.fromColor(widget.value);
    _taking = false;
  }

  @override
  void dispose() {
    _color
      ..removeListener(_moved)
      ..dispose();
    super.dispose();
  }

  void _moved() {
    if (_taking) return;
    if (_color.color != widget.value) widget.onChanged(_color.color);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      widget.style,
      NothingTheme.of(context).pickerStyle,
    ], const {});
    final c = part.colors;
    return RawColorPicker(
      controller: _color,
      showAlpha: widget.showAlpha,
      areaHeight: 160,
      areaBuilder: (context, area) => _Shades(hue: area.color.hue),
      areaThumbBuilder: (context, area) => _knob(part, area.states, area.color),
      trackBuilder: (context, channel, color) => SizedBox(
        height: 14,
        child: LayoutBuilder(
          builder: (context, box) => OverflowBox(
            // The knob's middle keeps to the track; the strip goes on to the
            // edges of the field of shades.
            maxWidth: box.maxWidth + 2 * _StripPainter.over,
            minWidth: box.maxWidth + 2 * _StripPainter.over,
            child: CustomPaint(
              painter: _StripPainter(
                channel: channel,
                color: color,
                mirrored: part.direction == TextDirection.rtl,
                colors: c,
              ),
            ),
          ),
        ),
      ),
      thumbBuilder: (context, states) => _knob(part, states, _color.value),
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...parts.expand((piece) => [piece, const SizedBox(height: 10)]),
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _color.color,
                  borderRadius: BorderRadius.circular(
                    math.min(9, part.corners.control),
                  ),
                  border: Border.all(color: c.line),
                ),
                child: const SizedBox.square(dimension: 28),
              ),
              const SizedBox(width: 10),
              Text(
                _color.hex,
                style: part.text(
                  part.type.body.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  part.ink(c.ink),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _knob(NothingPart part, Set<WidgetState> states, HSVColor color) {
    const white = Color(0xFFFFFFFF);
    final focused = states.contains(WidgetState.focused);
    final held =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged) ||
        focused;
    return Center(
      child: AnimatedScale(
        scale: held ? 1.15 : 1,
        duration: RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 120)
            : Duration.zero,
        child: NothingSurface(
          face: NothingFace(
            fill: part.look.iconColor ?? white,
            radius: 12,
            lift: 4,
            // It stands on any colour: a dark line with a white one round it.
            shadows: focused
                ? const [
                    BoxShadow(color: white, spreadRadius: 4),
                    BoxShadow(color: Color(0xFF1B1B1B), spreadRadius: 2),
                  ]
                : null,
          ),
          child: SizedBox.square(
            dimension: 24,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withAlpha(1).toColor(),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// All shades of one hue: paler to the left, darker to the foot.
class _Shades extends StatelessWidget {
  const _Shades({required this.hue});

  final double hue;

  @override
  Widget build(BuildContext context) {
    // One clip round both, so that no colour shows at the edge of the dark.
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        math.min(13, NothingTheme.of(context).corners.control),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RawLinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
            ],
          ),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xFF000000)],
            ),
          ),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  const _StripPainter({
    required this.channel,
    required this.color,
    required this.mirrored,
    required this.colors,
  });

  // How far the strip goes on past each end of its track: half the room of a
  // knob.
  static const double over = 20;

  final RawColorChannel channel;
  final HSVColor color;
  final bool mirrored;
  final NothingColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final strip = RRect.fromRectAndRadius(
      box,
      Radius.circular(size.height / 2),
    );
    List<Color> along;
    if (channel == RawColorChannel.hue) {
      along = [
        for (var i = 0; i <= 6; i++)
          HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
      ];
    } else {
      // Squares behind it, so that a clear end is seen to be clear.
      final cell = size.height / 2;
      canvas
        ..save()
        ..clipRRect(strip)
        ..drawRect(box, Paint()..color = colors.panel);
      final dark = Paint()..color = colors.disc;
      for (var x = 0; x * cell < size.width; x++) {
        for (var y = x.isEven ? 0 : 1; y < 2; y += 2) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), dark);
        }
      }
      canvas.restore();
      along = [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    }
    if (mirrored) along = along.reversed.toList();
    canvas.drawRRect(
      strip,
      Paint()
        ..shader = RawLinearGradient(
          colors: along,
        ).createShader(Rect.fromLTRB(over, 0, size.width - over, size.height)),
    );
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.channel != channel ||
      old.color != color ||
      old.mirrored != mirrored ||
      old.colors != colors;
}
