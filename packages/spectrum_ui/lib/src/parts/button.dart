import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart';

/// What a [SpectrumButton] is for.
///
/// {@category Actions}
enum SpectrumButtonVariant {
  /// The usual button, black on a light page and white on a dark one.
  primary,

  /// One beside a more important one, grey.
  secondary,

  /// The page's one main action, in the accent.
  accent,

  /// One that destroys something, red.
  negative,

  /// One that opens a paid plan, in three colours.
  premium,

  /// One that starts work done by an artificial intelligence, in three
  /// colours.
  genai,
}

/// Whether a [SpectrumButton] is filled.
///
/// {@category Actions}
enum SpectrumFillStyle {
  /// Filled.
  fill,

  /// With an edge alone, for a button that stands back.
  outline,
}

/// A button that decides something: words in a pill, which sinks a little under
/// a press.
///
/// Its [variant] says what it is for. One in the accent is enough on a page. A
/// tool that works on what is on the page is a `SpectrumActionButton`.
///
/// While it is [pending] a press does nothing; after a second a ring takes the
/// place of the words, and the button keeps its width and its focus.
///
/// ```dart
/// SpectrumButton(
///   variant: SpectrumButtonVariant.accent,
///   onPressed: publish,
///   child: const Text('Publish'),
/// )
/// ```
///
/// {@category Actions}
class SpectrumButton extends StatelessWidget {
  /// A button with words, and an [icon] before them if it has one.
  const SpectrumButton({
    super.key,
    required this.onPressed,
    required Widget this.child,
    this.onLongPress,
    this.icon,
    this.variant = SpectrumButtonVariant.primary,
    this.fillStyle,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// A round button that holds one icon.
  const SpectrumButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required String this.semanticLabel,
    this.onLongPress,
    this.variant = SpectrumButtonVariant.primary,
    this.fillStyle,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : child = null;

  /// Called on a press; null turns the button off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The words; null for one that holds an icon alone.
  final Widget? child;

  /// An icon before them.
  final Widget? icon;

  /// What it is for.
  final SpectrumButtonVariant variant;

  /// Whether it is filled or has an edge alone; when null, as
  /// [SpectrumThemeData.outlinedButtons] says of its [variant]. One for a paid
  /// plan or for an artificial intelligence is always filled.
  final SpectrumFillStyle? fillStyle;

  /// How large it is.
  final SpectrumSize size;

  /// Its colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// Whether its work goes on.
  final bool pending;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.buttonStyle]: the face, its edge, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).buttonStyle];
    final press = onPressed;
    return RawButton(
      onPressed: press == null ? null : (pending ? () {} : press),
      onLongPress: pending ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: pending
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) => SpectrumPressable(
        child: SpectrumPending(
          pending: pending,
          builder: (context, waits) => _pill(
            SpectrumPart(context, layers, {
              ...SpectrumOpener.statesOf(context, states),
              if (waits) WidgetState.disabled,
            }, size: size),
            waits: waits,
          ),
        ),
      ),
    );
  }

  bool get _isColourful =>
      variant == SpectrumButtonVariant.premium ||
      variant == SpectrumButtonVariant.genai;

  bool _isOutlined(SpectrumThemeData theme) =>
      !_isColourful &&
      switch (fillStyle) {
        null => theme.outlinedButtons.contains(variant),
        final own => own == SpectrumFillStyle.outline,
      };

  SpectrumFace _face(SpectrumPart part) {
    final outlined = _isOutlined(part.theme);
    return SpectrumFace(
      fill: _fill(part, outlined: outlined),
      gradient: _isColourful && !part.isDisabled ? _gradient(part) : null,
      line: outlined ? _edge(part) : null,
      lineWidth: 2,
      radius: part.corners.button,
    );
  }

  Widget _pill(SpectrumPart part, {required bool waits}) {
    final outlined = _isOutlined(part.theme);
    final ink = _ink(part, outlined: outlined);
    final only = child == null;
    final pill = part.surface(
      _face(part),
      child: spectrumLabel(
        part,
        icon: icon,
        words: child,
        style: part.text(spectrumWeight(part.words, 700), part.ink(ink)),
        iconColor: part.iconInk(ink),
        // The edge of an outlined one comes on top.
        inset: only ? 0 : part.height / 2 + (outlined ? 2 : 0),
        ring: waits
            ? SpectrumProgressCircle(
                size: SpectrumSize.s,
                dimension: part.px(switch (size) {
                  SpectrumSize.xs || SpectrumSize.s => 14,
                  SpectrumSize.m => 18,
                  SpectrumSize.l => 20,
                  SpectrumSize.xl => 24,
                }),
                staticColor: staticColor,
              )
            : null,
      ),
    );
    return SpectrumRing.of(staticColor, pill);
  }

  Color _fill(SpectrumPart part, {required bool outlined}) {
    final c = part.colors;
    final own = staticColor;
    if (outlined) {
      final over = own?[100] ?? c.gray[100];
      return part.isActive ? over : over.withValues(alpha: 0);
    }
    if (part.isDisabled || _isColourful) return own?[100] ?? c.disabledFill;
    if (own != null) {
      return variant == SpectrumButtonVariant.secondary
          ? own[part.isActive ? 200 : 100]
          : own[part.isActive ? 900 : 800];
    }
    (Color, Color) strong(SpectrumRamp ramp) => c.strongFill(ramp);
    final (rest, active) = switch (variant) {
      SpectrumButtonVariant.accent => strong(c.accent),
      SpectrumButtonVariant.negative => strong(c.negative),
      SpectrumButtonVariant.secondary => (c.gray[100], c.gray[200]),
      _ => (c.body, c.heading),
    };
    return part.isActive ? active : rest;
  }

  Color _ink(SpectrumPart part, {required bool outlined}) {
    final c = part.colors;
    final own = staticColor;
    if (part.isDisabled) return own?[400] ?? c.disabled;
    if (_isColourful) return const Color(0xFFFFFFFF);
    if (own != null) {
      return outlined || variant == SpectrumButtonVariant.secondary
          ? own[1000]
          : own.opposite;
    }
    if (outlined || variant == SpectrumButtonVariant.secondary) {
      return part.inkOwn;
    }
    return variant == SpectrumButtonVariant.primary
        ? c.gray[25]
        : const Color(0xFFFFFFFF);
  }

  Color _edge(SpectrumPart part) {
    final c = part.colors;
    final own = staticColor;
    if (part.isDisabled) return own?[300] ?? c.gray[300];
    final quiet = variant == SpectrumButtonVariant.secondary;
    if (own != null) {
      return quiet
          ? own[part.isActive ? 400 : 300]
          : own[part.isActive ? 900 : 800];
    }
    return quiet
        ? part.step(c.gray, 300)
        : part.isActive
        ? c.heading
        : c.body;
  }

  // The same three colours on a light and on a dark page.
  Gradient _gradient(SpectrumPart part) {
    const hues = SpectrumPalette.light;
    final step = part.isActive ? 1000 : 900;
    final (names, stops) = variant == SpectrumButtonVariant.premium
        ? (
            const [SpectrumHue.fuchsia, SpectrumHue.indigo, SpectrumHue.blue],
            const [0.0, 0.66, 1.0],
          )
        : (
            const [SpectrumHue.red, SpectrumHue.magenta, SpectrumHue.indigo],
            const [0.0, 0.33, 1.0],
          );
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [for (final hue in names) hues[hue][step]],
      stops: stops,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumButtonVariant>('variant', variant))
      ..add(
        EnumProperty<SpectrumFillStyle>(
          'fillStyle',
          fillStyle,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<SpectrumSize>('size', size, defaultValue: SpectrumSize.m),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('pending', value: pending, ifTrue: 'pending'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face and the ink of a [SpectrumButton] at [part]'s states, and whether it
/// has an edge alone, for a button of several pieces. Not exported.
({SpectrumFace face, Color ink, bool isOutlined}) spectrumButtonFace(
  SpectrumPart part, {
  required SpectrumButtonVariant variant,
  required SpectrumFillStyle? fillStyle,
  SpectrumStaticColor? staticColor,
}) {
  final button = SpectrumButton(
    onPressed: null,
    variant: variant,
    fillStyle: fillStyle,
    staticColor: staticColor,
    child: const SizedBox(),
  );
  final outlined = button._isOutlined(part.theme);
  return (
    face: button._face(part),
    ink: button._ink(part, outlined: outlined),
    isOutlined: outlined,
  );
}

/// Tells its [builder] that work has gone on for a second: a shorter wait shows
/// no ring. Not exported.
class SpectrumPending extends StatefulWidget {
  /// Counts from the moment it is [pending].
  const SpectrumPending({
    super.key,
    required this.pending,
    required this.builder,
  });

  /// Whether the work goes on.
  final bool pending;

  /// Builds the control; `waits` once the ring is due.
  final Widget Function(BuildContext context, bool waits) builder;

  @override
  State<SpectrumPending> createState() => _SpectrumPendingState();
}

class _SpectrumPendingState extends State<SpectrumPending> {
  Timer? _timer;
  bool _waits = false;

  @override
  void initState() {
    super.initState();
    _aim();
  }

  @override
  void didUpdateWidget(SpectrumPending old) {
    super.didUpdateWidget(old);
    if (old.pending != widget.pending) _aim();
  }

  void _aim() {
    _timer?.cancel();
    _timer = widget.pending
        ? Timer(const Duration(seconds: 1), () => setState(() => _waits = true))
        : null;
    _waits = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _waits);
}

/// The [icon] and the [words] of a control on its face: the icon as high as a
/// line of the words and beside the first one, the words in the middle of the
/// control's height, which is its size's or [high]. A [ring] covers them. Not
/// exported.
Widget spectrumLabel(
  SpectrumPart part, {
  required Widget? icon,
  required Widget? words,
  required TextStyle style,
  required Color iconColor,
  required double inset,
  int? maxLines,
  Widget? ring,
  Widget? after,
  double? high,
}) {
  final least = part.look.minimumSize;
  final size = part.look.iconSize ?? part.line;
  final sign = icon == null
      ? null
      : IconTheme.merge(
          data: IconThemeData(color: iconColor, size: size),
          child: icon,
        );
  final Widget content;
  if (words == null) {
    content = sign ?? const SizedBox.shrink();
  } else {
    final label = SpectrumWords(
      style: style,
      icon: iconColor,
      iconSize: size,
      maxLines: maxLines,
      child: words,
    );
    content = sign == null && after == null
        ? label
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sign != null) ...[sign, SizedBox(width: part.gap)],
              Flexible(child: label),
              ?after,
            ],
          );
  }
  final own = high ?? part.height;
  final height = least?.height ?? own;
  final over = (own - part.line) / 2;
  // An icon alone has the same room on all sides.
  final before = words == null
      ? over
      : sign == null
      ? inset
      : inset - part.iconInset;
  return ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: least?.width ?? height,
      minHeight: height,
    ),
    child: Padding(
      padding: part.padding(
        EdgeInsetsDirectional.fromSTEB(
          before,
          over,
          words == null ? over : inset,
          over,
        ),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: ring == null
            ? content
            : Stack(
                alignment: Alignment.center,
                children: [
                  // The words keep their room, and the control its width.
                  Opacity(opacity: 0, child: content),
                  Positioned.fill(
                    child: OverflowBox(
                      minWidth: 0,
                      minHeight: 0,
                      maxWidth: double.infinity,
                      maxHeight: double.infinity,
                      child: ring,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}
