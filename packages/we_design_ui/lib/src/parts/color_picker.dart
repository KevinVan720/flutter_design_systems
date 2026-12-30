import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// An area and a slider to choose any colour, with its code below them.
///
/// ```dart
/// WeColorPicker(
///   value: color,
///   onChanged: (next) => setState(() => color = next),
/// )
/// ```
///
/// {@category Inputs}
class WeColorPicker extends StatefulWidget {
  /// A picker with [value].
  const WeColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The selected colour.
  final Color value;

  /// Called with the new colour while it changes.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be set too.
  final bool showAlpha;

  /// Its style, over [WeThemeData.pickerStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, and `iconColor` for the ring
  /// of the handles.
  final WeStyle? style;

  @override
  State<WeColorPicker> createState() => _WeColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(
        FlagProperty('showAlpha', value: showAlpha, ifTrue: 'with clearness'),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeColorPickerState extends State<WeColorPicker> {
  late final RawColorController _color = RawColorController(widget.value)
    ..addListener(_moved);
  bool _taking = false;

  @override
  void didUpdateWidget(WeColorPicker old) {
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
    final part = WePart(context, [
      widget.style,
      WeTheme.of(context).pickerStyle,
    ], const {});
    final c = part.colors;
    return RawColorPicker(
      controller: _color,
      showAlpha: widget.showAlpha,
      areaHeight: 160,
      areaBuilder: (context, area) => _Shades(hue: area.color.hue),
      areaThumbBuilder: (context, area) {
        final knob = _knob(part, area.states, area.color);
        final shade = area.color.withAlpha(1).toColor();
        // On a dark shade the line of focus round it is white.
        return WeTheme(
          data: part.theme.copyWith(
            colors: c.copyWith(
              ink: shade.computeLuminance() > 0.18
                  ? const Color(0xFF000000)
                  : const Color(0xFFFFFFFF),
            ),
          ),
          child: knob,
        );
      },
      trackBuilder: (context, channel, color) => SizedBox(
        height: 12,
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
          ...parts.expand((piece) => [piece, const SizedBox(height: 12)]),
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _color.color,
                  borderRadius: BorderRadius.circular(part.corners.tag),
                  border: Border.all(color: c.line, width: weLine),
                ),
                child: const SizedBox.square(dimension: 24),
              ),
              const SizedBox(width: 12),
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

  Widget _knob(WePart part, Set<WidgetState> states, HSVColor color) {
    const white = Color(0xFFFFFFFF);
    return Center(
      child: WeSurface(
        face: WeFace(
          fill: part.look.iconColor ?? white,
          radius: 14,
          lift: 1,
          focus: states.contains(WidgetState.focused),
        ),
        child: SizedBox.square(
          dimension: 28,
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
    return RawClipRRect(
      borderRadius: BorderRadius.circular(8),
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
  final WeColors colors;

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
        ..clipRRect(RawClipRRect.outlineOf(strip))
        ..drawRect(box, Paint()..color = colors.card);
      final dark = Paint()..color = colors.line;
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
