/// A colour picker.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'input.dart';
import 'pressable.dart';

const double _track = 12;
const double _thumb = 16;

/// The gap between the area, the sliders and the fields.
const double _gap = MinimalSpacing.s16;

/// The height of a slider with half a gap above and below.
const double _band = _track + _gap;

/// A colour picker: an area for the shade, a slider for the hue, a field for
/// the hex code and your own [swatches].
///
/// ```dart
/// MinimalColorPicker(value: colour, onChanged: setColour, swatches: const [Color(0xFF2563EB), Color(0xFF16A34A)])
/// ```
class MinimalColorPicker extends StatefulWidget {
  /// A picker at [value].
  const MinimalColorPicker({
    super.key,
    required this.value,
    this.onChanged,
    this.showAlpha = false,
    this.swatches = const [],
    this.areaHeight,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the colour as it changes; null disables it.
  final ValueChanged<Color>? onChanged;

  /// Whether it has a slider for the opacity.
  final bool showAlpha;

  /// Colours to choose with one press, below the hex field.
  final List<Color> swatches;

  /// The height of the area; null uses the style's size, or 160.
  final double? areaHeight;

  /// Its style, over [MinimalComponentThemes.colorPicker]. The size and the
  /// shape are the area's.
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `iconSize`.
  final MinimalStyle? style;

  @override
  State<MinimalColorPicker> createState() => _MinimalColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(ObjectFlagProperty<ValueChanged<Color>>.has('onChanged', onChanged))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'showAlpha'))
      ..add(IterableProperty<Color>('swatches', swatches))
      ..add(DoubleProperty('areaHeight', areaHeight, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalColorPickerState extends State<MinimalColorPicker> {
  late final RawColorController _colour = RawColorController(widget.value)
    ..addListener(_changed);
  late final TextEditingController _hex = TextEditingController(
    text: _colour.hex,
  );
  final FocusNode _hexFocus = FocusNode(debugLabel: 'MinimalColorPicker hex');

  bool _syncing = false;

  void _changed() {
    if (_syncing) {
      // The caller's new value, during its build: the field's text
      // follows after the frame, and this build already reads the colour.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hexFocus.hasFocus) _hex.text = _colour.hex;
      });
      return;
    }
    if (!_hexFocus.hasFocus) _hex.text = _colour.hex;
    final c = _colour.color;
    if (c != widget.value) widget.onChanged?.call(c);
    setState(() {});
  }

  @override
  void didUpdateWidget(MinimalColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _colour.color) {
      _syncing = true;
      _colour.color = widget.value;
      _syncing = false;
    }
  }

  @override
  void dispose() {
    _colour.dispose();
    _hex.dispose();
    _hexFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final enabled = widget.onChanged != null;
    final styles = [widget.style, t.components.colorPicker];
    final so = RawStyleOf(styles, minimalStates(enabled: enabled));
    final frame = so.outlineOr(t, RawCorner.small, t.shapes.small);

    // ui_core's area and sliders have no disabled state of their own: off,
    // they dim as Minimal's disabled parts do and take no pointer, keys or
    // screen reader actions.
    Widget off(Widget part) => enabled
        ? part
        : Opacity(
            opacity: t.disabledOpacity,
            child: IgnorePointer(child: ExcludeFocus(child: part)),
          );

    Widget handle(Set<WidgetState> states, {Color? fill}) {
      final ring = t.focusWidth;
      return SizedBox.square(
        dimension: _thumb + 4 + 2 * ring,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (states.ring)
              Container(
                width: _thumb + 4 + 2 * ring,
                height: _thumb + 4 + 2 * ring,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: t.ring, width: ring),
                ),
              ),
            Container(
              width: _thumb,
              height: _thumb,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill ?? const Color(0x00000000),
                // A ring of the ground inside an ink hairline: it reads on
                // any colour without a shadow (nothing on the page casts
                // one).
                border: Border.all(color: t.background, width: 2),
              ),
              foregroundDecoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  minimalLineSide(
                    t.foreground,
                    t.hairline,
                  ).copyWith(strokeAlign: BorderSide.strokeAlignOutside),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final picker = RawColorPicker(
      controller: _colour,
      showAlpha: widget.showAlpha,
      areaHeight: widget.areaHeight ?? so.boxSize(const Size(0, 160)).height,
      areaBuilder: (context, area) => Container(
        decoration: switch (so.lift(t, null)) {
          final lift? => minimalFrame(frame, shadows: lift),
          null => null,
        },
        foregroundDecoration: minimalFrame(
          frame,
          side: so.borderSide(t.border, t.hairline),
        ),
        child: minimalClip(
          frame,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: area.color.withSaturation(1).withValue(1).toColor(),
            ),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                ),
              ),
              child: DecoratedBox(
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
          ),
        ),
      ),
      areaThumbBuilder: (context, area) =>
          handle(area.states, fill: area.color.withAlpha(1).toColor()),
      trackBuilder: (context, channel, colour) => CustomPaint(
        size: const Size(double.infinity, _track),
        painter: _ChannelTrack(
          channel: channel,
          colour: colour,
          slot: minimalTrackOutline(t, const RawStyleOf([], {})),
          rim: t.border,
          checkerA: t.card,
          checkerB: t.muted,
          // The thumbs' travel stops half a thumb from the column's edges
          // (_bleed); the strip runs on to the edges, so at either end the
          // thumb covers the strip's rounded end.
          overhang: _thumb / 2,
        ),
      ),
      thumbBuilder: (context, states) => handle(states),
      // The area runs the column; each slider bleeds past it so its strip
      // does too, its ends in line with the area's and the hex field's. Half
      // a gap under the area and a strip's own half gap make one gap.
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed)
            if (i == 0) ...[
              part,
              const SizedBox.square(dimension: _gap / 2),
            ] else
              _bleed(part as RawColorSlider),
        ],
      ),
    );

    // The swatch stands as tall as the hex field beside it, and its rim is
    // the stronger hairline, so a colour near the ground's keeps an edge.
    final side = t.density.height(MinimalChromeMetrics.control);
    final swatch = Container(
      width: side,
      height: side,
      decoration: minimalFrame(
        frame,
        fill: _colour.color,
        side: so.borderSide(t.borderStrong, t.hairline),
      ),
    );

    // A control that fills its column: from a tablet up it stops at
    // MinimalLayout.controlMax, on its start.
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        off(picker),
        // The last strip's band ends half a gap under its track.
        const SizedBox.square(dimension: _gap / 2),
        Row(
          children: [
            ExcludeSemantics(child: off(swatch)),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            Expanded(
              child: MinimalTextField(
                controller: _hex,
                focusNode: _hexFocus,
                enabled: enabled,
                mono: true,
                hintText: '#RRGGBB',
                fieldBuilder: (field) =>
                    Semantics(label: words.hexColour, child: field),
                onChanged: (text) {
                  if (text.replaceAll('#', '').length >= 6) {
                    _colour.setHex(text);
                  }
                },
                onSubmitted: (text) {
                  if (!_colour.setHex(text)) _hex.text = _colour.hex;
                },
                onFocusChange: (focused) {
                  if (!focused) _hex.text = _colour.hex;
                },
              ),
            ),
          ],
        ),
        if (widget.swatches.isNotEmpty) ...[
          const SizedBox.square(dimension: _gap),
          Wrap(
            spacing: MinimalSpacing.s8,
            runSpacing: MinimalSpacing.s8,
            children: [
              for (final c in widget.swatches)
                MinimalPressable(
                  onPressed: () => _colour.color = c,
                  enabled: enabled,
                  shape: t.shapes.mark,
                  style: RawStyleOf(
                    styles,
                    minimalStates(
                      enabled: enabled,
                      selected: c == _colour.color,
                    ),
                  ).pressStyle,
                  selected: c == _colour.color,
                  semanticLabel: _hexOf(c),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: minimalFrame(
                      t.shapes.mark,
                      fill: c,
                      side: BorderSide(
                        color: c == _colour.color
                            ? t.foreground
                            : t.borderStrong,
                        width: c == _colour.color ? 2 : t.hairline,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
    final room = so.paddingIn(context);
    return MinimalLayout.capControl(
      context,
      room == null ? column : Padding(padding: room, child: column),
    );
  }

  static String _hexOf(Color c) {
    String two(double x) =>
        (x * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
    return '#${two(c.r)}${two(c.g)}${two(c.b)}';
  }
}

/// [slider], a little wider than the column, so that its thumb reaches both
/// ends of the track.
Widget _bleed(RawColorSlider slider) {
  final target = slider.thumbSize;
  final reach = target.width / 2 - _thumb / 2;
  final over = (target.height - _band) / 2;
  return SizedBox(
    height: _band,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -reach,
          right: -reach,
          top: -over,
          bottom: -over,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: slider,
          ),
        ),
      ],
    ),
  );
}

/// Paints the track of a slider: the hues, or the colour over squares for the
/// opacity. It reaches [overhang] past the thumb's travel.
class _ChannelTrack extends CustomPainter {
  const _ChannelTrack({
    required this.channel,
    required this.colour,
    required this.slot,
    required this.rim,
    required this.checkerA,
    required this.checkerB,
    required this.overhang,
  });

  final RawColorChannel channel;
  final HSVColor colour;
  final OutlinedBorder slot;
  final Color rim;
  final Color checkerA;
  final Color checkerB;
  final double overhang;

  @override
  void paint(Canvas canvas, Size size) {
    final inner = Offset.zero & size;
    final whole = Rect.fromLTRB(
      -overhang,
      0,
      size.width + overhang,
      size.height,
    );
    final path = slot.getOuterPath(whole, textDirection: TextDirection.ltr);
    canvas.save();
    canvas.clipPath(path);
    if (channel == RawColorChannel.alpha) {
      const cell = 4.0;
      canvas.drawRect(whole, Paint()..color = checkerA);
      final dark = Paint()..color = checkerB;
      for (var x = whole.left; x < whole.right; x += cell) {
        for (var y = 0.0; y < size.height; y += cell) {
          if (((x - whole.left) ~/ cell + y ~/ cell).isEven) {
            canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), dark);
          }
        }
      }
    }
    final colours = switch (channel) {
      RawColorChannel.hue => [
        for (var h = 0; h <= 360; h += 60)
          HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
      ],
      RawColorChannel.alpha => [
        colour.withAlpha(0).toColor(),
        colour.withAlpha(1).toColor(),
      ],
      RawColorChannel.saturation => [
        colour.withSaturation(0).withAlpha(1).toColor(),
        colour.withSaturation(1).withAlpha(1).toColor(),
      ],
      RawColorChannel.brightness => [
        colour.withValue(0).withAlpha(1).toColor(),
        colour.withValue(1).withAlpha(1).toColor(),
      ],
    };
    canvas.drawRect(
      whole,
      Paint()..shader = LinearGradient(colors: colours).createShader(inner),
    );
    canvas.restore();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = rim,
    );
  }

  @override
  bool shouldRepaint(_ChannelTrack old) =>
      old.channel != channel ||
      old.colour != colour ||
      old.slot != slot ||
      old.rim != rim ||
      old.checkerA != checkerA ||
      old.checkerB != checkerB ||
      old.overhang != overhang;
}
