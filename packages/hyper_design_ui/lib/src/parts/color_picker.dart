import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/colors.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'scroll_area.dart' show HyperFocusFrame, hyperGroundColor;

/// A colour picker: an area for the shade, a slider for the hue and, with
/// [showAlpha], one for the opacity.
///
/// ```dart
/// HyperColorPicker(
///   value: color,
///   onChanged: (next) => setState(() => color = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperColorPicker extends StatefulWidget {
  /// A picker with the colour [value].
  const HyperColorPicker({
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

  /// Its style, over [HyperThemeData.pickerStyle]: the text, and the ring of
  /// the knobs ([HyperStyle.iconColor]).
  final HyperStyle? style;

  @override
  State<HyperColorPicker> createState() => _HyperColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(
        FlagProperty('showAlpha', value: showAlpha, ifTrue: 'with clearness'),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperColorPickerState extends State<HyperColorPicker> {
  late final RawColorController _color = RawColorController(widget.value)
    ..addListener(_moved);
  bool _taking = false;

  @override
  void didUpdateWidget(HyperColorPicker old) {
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
    final part = HyperPart(context, [
      widget.style,
      HyperTheme.of(context).pickerStyle,
    ], const {});
    final c = part.colors;
    return RawColorPicker(
      controller: _color,
      showAlpha: widget.showAlpha,
      areaHeight: 180,
      areaBuilder: (context, area) => _Shades(hue: area.color.hue),
      areaThumbBuilder: (context, area) => _knob(part, area.states, area.color),
      trackBuilder: (context, channel, color) => SizedBox(
        height: 28,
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
          ...parts.expand((piece) => [piece, const SizedBox(height: 14)]),
          Row(
            children: [
              HyperSurface(
                face: HyperFace(
                  fill: _color.color,
                  radius: 8.5,
                  smooth: HyperFace.soft,
                  edge: c.rule,
                  edgeWidth: 0.5,
                ),
                child: const SizedBox.square(dimension: 32),
              ),
              const SizedBox(width: 12),
              Text(
                _color.hex,
                style: part.text(
                  part.theme.textTheme.body.copyWith(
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

  Widget _knob(HyperPart part, Set<WidgetState> states, HSVColor color) {
    const white = Color(0xFFFFFFFF);
    final held =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged);
    return Center(
      child: HyperSprung(
        value: held ? 1.12 : 1,
        motion: HyperMotion.grow,
        builder: (context, size, child) =>
            Transform.scale(scale: size, child: child),
        child: HyperFocusFrame(
          part: HyperPart(context, const [], states),
          radius: 12,
          gap: 2.5,
          // One of the two shows on every shade.
          color: part.colors.ink.withValues(alpha: 1),
          halo: hyperGroundColor(part),
          child: HyperSurface(
            feel: part.feel,
            face: HyperFace(
              fill: part.look.iconColor ?? white,
              radius: 12,
              lift: HyperLift.low,
            ),
            child: SizedBox.square(
              dimension: 24,
              child: Padding(
                padding: const EdgeInsets.all(4),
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
      borderRadius: BorderRadius.circular(16),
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
  final HyperColors colors;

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
        ..drawRect(box, Paint()..color = colors.float);
      final dark = Paint()..color = colors.chosen;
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
