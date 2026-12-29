import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'text_field.dart';

/// All colours: a field of shades, a slider for the hue, one for how clear it
/// is ([showAlpha]), and a field for its number.
///
/// Put it on a `SpectrumPopover` that a [SpectrumColorSwatch] opens.
///
/// ```dart
/// SpectrumColorPicker(
///   value: colour,
///   onChanged: (next) => setState(() => colour = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumColorPicker extends StatefulWidget {
  /// A picker at [value].
  const SpectrumColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.hueLabel,
    this.alphaLabel,
    this.numberLabel,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the colour as it changes.
  final ValueChanged<Color> onChanged;

  /// Whether it can be made clear.
  final bool showAlpha;

  /// The name over the slider for the hue; none when null.
  final String? hueLabel;

  /// The name over the slider for how clear it is; none when null.
  final String? alphaLabel;

  /// The name over the field for its number; none when null.
  final String? numberLabel;

  /// Its look over [SpectrumThemeData.colorPickerStyle]: the corner of the
  /// field and the sliders.
  final SpectrumStyle? style;

  @override
  State<SpectrumColorPicker> createState() => _SpectrumColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'showAlpha'))
      ..add(StringProperty('hueLabel', hueLabel, defaultValue: null))
      ..add(StringProperty('alphaLabel', alphaLabel, defaultValue: null))
      ..add(StringProperty('numberLabel', numberLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumColorPickerState extends State<SpectrumColorPicker> {
  late final RawColorController _color = RawColorController(widget.value)
    ..addListener(_moved);
  late final TextEditingController _number = TextEditingController(
    text: _color.hex,
  );
  bool _taking = false, _typing = false;

  @override
  void didUpdateWidget(SpectrumColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value == _color.color) return;
    _taking = true;
    _color.value = HSVColor.fromColor(widget.value);
    _taking = false;
    if (!_typing) _number.text = _color.hex;
  }

  @override
  void dispose() {
    _color
      ..removeListener(_moved)
      ..dispose();
    _number.dispose();
    super.dispose();
  }

  void _moved() {
    if (_taking) return;
    if (_color.color != widget.value) widget.onChanged(_color.color);
    if (!_typing) _number.text = _color.hex;
    setState(() {});
  }

  void _typed(String words) {
    final digits = words.replaceAll(RegExp('[^0-9a-fA-F]'), '');
    if (digits.length != 6) return;
    _typing = true;
    _color.value = HSVColor.fromColor(
      Color(int.parse(digits, radix: 16)).withValues(alpha: _color.color.a),
    );
    _typing = false;
  }

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      widget.style,
      SpectrumTheme.of(context).colorPickerStyle,
    ], const {});
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.control);
    final words = RawWidgetsLocalizations.of(context);
    final names = [
      null,
      (widget.hueLabel, '${words.formatDecimal(_color.value.hue.round())}°'),
      (widget.alphaLabel, words.formatPercent(_color.value.alpha)),
    ];
    return SizedBox(
      width: part.px(192),
      child: RawColorPicker(
        controller: _color,
        showAlpha: widget.showAlpha,
        areaHeight: part.px(192),
        areaBuilder: (context, area) => _edged(
          part,
          corners,
          _Shades(hue: area.color.hue, corners: corners),
        ),
        areaThumbBuilder: (context, area) =>
            _handle(part, area.states, area.color.toColor()),
        trackBuilder: (context, channel, color) => SizedBox(
          height: part.px(24),
          child: _edged(
            part,
            corners,
            CustomPaint(
              painter: _Strip(
                channel: channel,
                color: color,
                corners: corners,
                mirrored: part.direction == TextDirection.rtl,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        thumbBuilder: (context, states) => _handle(
          part,
          states,
          _OfHue.of(context)
              ? HSVColor.fromAHSV(1, _color.value.hue, 1, 1).toColor()
              : _color.value.toColor(),
        ),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            for (final (i, piece) in parts.indexed)
              if (i == 0)
                piece
              else
                _OfHue(isHue: i == 1, child: _slider(part, piece, names[i]!)),
            SpectrumTextField(
              labelText: widget.numberLabel,
              semanticLabel: widget.numberLabel == null ? _color.hex : null,
              controller: _number,
              onChanged: _typed,
              onSubmitted: (_) => _number.text = _color.hex,
            ),
          ],
        ),
      ),
    );
  }

  // The middle of the handle goes to both ends of the strip.
  Widget _slider(SpectrumPart part, Widget slider, (String?, String) name) {
    final line = SizedBox(
      height: part.px(24),
      child: LayoutBuilder(
        builder: (context, room) => OverflowBox(
          minWidth: 0,
          maxWidth: room.maxWidth + 40,
          maxHeight: double.infinity,
          child: slider,
        ),
      ),
    );
    final (label, value) = name;
    if (label == null) return line;
    final words = part.words.copyWith(color: part.colors.subdued);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              Expanded(child: Text(label, style: words)),
              Text(value, style: words),
            ],
          ),
        ),
        line,
      ],
    );
  }
}

// Whether a slider is the one for the hue: its handle shows the hue alone.
class _OfHue extends InheritedWidget {
  const _OfHue({required this.isHue, required super.child});

  final bool isHue;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OfHue>()?.isHue ?? false;

  @override
  bool updateShouldNotify(_OfHue old) => old.isHue != isHue;
}

const Color _white = Color(0xFFFFFFFF);
const Color _rim = Color(0x6B000000);

// [child] with a thin edge over its own.
Widget _edged(SpectrumPart part, BorderRadius corners, Widget child) =>
    DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: corners,
        border: Border.all(
          color: part.colors.gray[1000].withValues(alpha: 0.1),
        ),
      ),
      child: child,
    );

// A white ring with a thin edge inside and outside, over the colour itself; it
// is twice as wide while the keyboard is on it.
Widget _handle(SpectrumPart part, Set<WidgetState> states, Color color) {
  final size = part.px(states.contains(WidgetState.focused) ? 32 : 16);
  return Center(
    child: Builder(
      builder: (context) => AnimatedContainer(
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: spectrumEase,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _rim,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: _white, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _rim),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// All shades of one hue: paler to the left, darker to the foot.
class _Shades extends StatelessWidget {
  const _Shades({required this.hue, required this.corners});

  final double hue;
  final BorderRadius corners;

  @override
  Widget build(BuildContext context) {
    // One clip round both, so that no colour shows at the edge of the dark.
    return ClipRRect(
      borderRadius: corners,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_white, HSVColor.fromAHSV(1, hue, 1, 1).toColor()],
          ),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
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

// Grey and white squares behind a colour that can be clear.
void _paintSquares(Canvas canvas, RRect box) {
  const cell = 8.0;
  canvas
    ..save()
    ..clipRRect(box)
    ..drawRect(box.outerRect, Paint()..color = _white);
  final grey = Paint()..color = const Color(0xFFE1E1E1);
  for (var x = 0; x * cell < box.width; x++) {
    for (var y = x.isEven ? 0 : 1; y * cell < box.height; y += 2) {
      canvas.drawRect(
        Rect.fromLTWH(box.left + x * cell, box.top + y * cell, cell, cell),
        grey,
      );
    }
  }
  canvas.restore();
}

class _Strip extends CustomPainter {
  const _Strip({
    required this.channel,
    required this.color,
    required this.corners,
    required this.mirrored,
  });

  final RawColorChannel channel;
  final HSVColor color;
  final BorderRadius corners;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final strip = corners.toRRect(Offset.zero & size).scaleRadii();
    var along = channel == RawColorChannel.hue
        ? [
            for (var i = 0; i <= 6; i++)
              HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
          ]
        : [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    if (channel != RawColorChannel.hue) _paintSquares(canvas, strip);
    if (mirrored) along = along.reversed.toList();
    canvas.drawRRect(
      strip,
      Paint()
        ..shader = LinearGradient(colors: along)
            .createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_Strip old) =>
      old.channel != channel ||
      old.color != color ||
      old.corners != corners ||
      old.mirrored != mirrored;
}

/// A small square of a colour; one struck through in red where there is none.
///
/// {@category Inputs}
class SpectrumColorSwatch extends StatelessWidget {
  /// A square of [color].
  const SpectrumColorSwatch({
    super.key,
    required this.color,
    this.size = 32,
    this.semanticLabel,
    this.borderRadius,
  });

  /// The colour; null for none.
  final Color? color;

  /// How wide it is: 16, 24, 32 or 40 in Spectrum. A quarter more under a
  /// finger.
  final double size;

  /// What a screen reader says.
  final String? semanticLabel;

  /// Its corners; those of a small box when null.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {});
    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      child: SizedBox.square(
        dimension: part.px(size),
        child: CustomPaint(
          painter: _Swatch(
            color,
            slash: part.colors.negative[900],
            edge: part.colors.gray[1000].withValues(alpha: 0.42),
            corners: borderRadius ?? BorderRadius.circular(part.corners.box),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _Swatch extends CustomPainter {
  const _Swatch(
    this.color, {
    required this.slash,
    required this.edge,
    required this.corners,
  });

  final Color? color;
  final Color slash, edge;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    final box = corners.toRRect(Offset.zero & size).scaleRadii();
    if (color case final own?) {
      if (own.a < 1) _paintSquares(canvas, box);
      canvas.drawRRect(box, Paint()..color = own);
    } else {
      canvas
        ..save()
        ..clipRRect(box)
        ..drawLine(
          Offset(size.width, 0),
          Offset(0, size.height),
          Paint()
            ..color = slash
            ..strokeWidth = 4,
        )
        ..restore();
    }
    canvas.drawRRect(
      box.deflate(0.5),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_Swatch old) =>
      old.color != color ||
      old.slash != slash ||
      old.edge != edge ||
      old.corners != corners;
}

/// A few colours to choose one from.
///
/// ```dart
/// SpectrumColorSwatches(
///   semanticLabel: 'Colour of the project',
///   colors: const {'Blue': Color(0xFF3B63FB), 'Red': Color(0xFFD73220)},
///   value: colour,
///   onChanged: (next) => setState(() => colour = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumColorSwatches extends StatelessWidget {
  /// The colours [colors], at [value].
  const SpectrumColorSwatches({
    super.key,
    required this.colors,
    required this.value,
    required this.onChanged,
    this.size = 32,
    this.spacing = 4,
    this.semanticLabel,
  });

  /// The colours by their names, which a screen reader says.
  final Map<String, Color> colors;

  /// The one chosen.
  final Color? value;

  /// Called with the colour chosen; null turns them off.
  final ValueChanged<Color>? onChanged;

  /// How wide each is; a quarter more under a finger.
  final double size;

  /// The room between two.
  final double spacing;

  /// What a screen reader calls them.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: RadioGroup<Color>(
      groupValue: value,
      onChanged: (next) {
        if (next != null) onChanged?.call(next);
      },
      child: RawRadioGroupTraversal<Color>(
        child: RawChipGroup(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final MapEntry(key: name, value: color) in colors.entries)
              Semantics(
                label: name,
                child: SpectrumGroupChoice<Color>(
                  value: color,
                  isChosen: color == value,
                  enabled: onChanged != null,
                  layers: const [],
                  size: SpectrumSize.m,
                  builder: (context, part) => SpectrumPressable(
                    child: SpectrumSurface(
                      face: SpectrumFace(
                        fill: part.colors.base.withValues(alpha: 0),
                        radius: 0,
                        focus: part.isFocused,
                      ),
                      child: Stack(
                        children: [
                          SpectrumColorSwatch(
                            color: color,
                            size: size,
                            borderRadius: BorderRadius.zero,
                          ),
                          if (part.isSelected)
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: part.colors.heading,
                                    width: 2,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: part.colors.gray[25],
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<ValueChanged<Color>>.has('onChanged', onChanged))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(DoubleProperty('spacing', spacing, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
