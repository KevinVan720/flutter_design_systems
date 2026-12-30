import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../components/pressable/pressable.dart' show FrostedFocusRing;
import '../glyphs.dart';
import '../theme.dart';
import 'dim.dart';
import 'face.dart';
import 'styled.dart';
import 'words.dart';

// The field parts every text control stands on: its label, its help or
// error line and its well. Plumbing of the components.

/// The label of a field. A screen reader reads it with the control instead.
class FrostedFieldLabel extends StatelessWidget {
  /// A label with [text].
  const FrostedFieldLabel(this.text, {super.key});

  /// The label.
  final Widget text;

  @override
  Widget build(BuildContext context) => Semantics(
    excludeSemantics: true,
    child: frostedText(
      context,
      text,
      FrostedTheme.pageOf(context).textTheme.labelSmall.line(15.6),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('text', text));
  }
}

/// The help text or the error message below a field.
class FrostedFieldHint extends StatelessWidget {
  /// A help text, or an error message with [error].
  const FrostedFieldHint(this.text, {this.error = false, super.key});

  /// The text.
  final Widget text;

  /// Whether it is an error message, which is red with an icon and is announced.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    if (error) {
      return Semantics(
        liveRegion: true,
        child: FrostedErrorText(
          child: frostedText(context, text, const TextStyle()),
        ),
      );
    }
    return frostedText(context, text, t.textTheme.bodySmall.line(15.6));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(DiagnosticsProperty<bool>('error', error));
  }
}

/// An error message in red, with an icon. For Frosted's own components.
class FrostedErrorText extends StatelessWidget {
  /// Shows [child] as an error message.
  const FrostedErrorText({required this.child, super.key});

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final style = t.textTheme.bodySmall.line(15.6).c(t.colorScheme.over);
    final scaler = MediaQuery.textScalerOf(context);
    final line = scaler.scale(style.fontSize!) * style.height!;
    return DefaultTextStyle.merge(
      style: style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedSpacing.s4,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: line,
              child: Center(
                child: FrostedGlyph(
                  RawGlyph.error,
                  size: scaler.scale(13),
                  color: t.colorScheme.over,
                ),
              ),
            ),
          ),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// The space for the help text or the error message below a field. It opens and closes smoothly, or at once under
/// Reduce Motion or without [eased]. For Frosted's own components.
class FrostedHintSlot extends StatelessWidget {
  /// Shows [child] at a distance of [gap].
  const FrostedHintSlot({
    required this.child,
    this.gap = 0,
    this.eased = true,
    super.key,
  });

  /// The text; null for none.
  final Widget? child;

  /// The space above the text, which goes away with it.
  final double gap;

  /// Whether it opens and closes smoothly.
  final bool eased;

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    final line = child;
    final Widget current = line == null
        ? const SizedBox.shrink(key: ValueKey<Type>(FrostedHintSlot))
        : Padding(
            key: line.key ?? ValueKey<Type>(line.runtimeType),
            padding: EdgeInsets.only(top: gap),
            child: line,
          );
    if (!eased) return current;
    return AnimatedSwitcher(
      duration: motion.base,
      switchInCurve: motion.curve,
      switchOutCurve: motion.curve,
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: AlignmentDirectional.topStart,
        child: FadeTransition(opacity: animation, child: child),
      ),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: current,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('gap', gap, defaultValue: 0.0))
      ..add(FlagProperty('eased', value: eased, ifFalse: 'cuts'));
  }
}

/// The colour of the label of a field, which becomes red with an error. For Frosted's own components.
class FrostedLabelText extends StatelessWidget {
  /// The label [child], in red with [error].
  const FrostedLabelText({required this.error, required this.child, super.key});

  /// Whether the field has an error.
  final bool error;

  /// The label.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final motion = FrostedMotion.of(context);
    final style = t.textTheme.labelSmall.line(15.6);
    final rest = style.color ?? t.colorScheme.textSecondary;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: error ? 1 : 0),
      duration: motion.fast,
      curve: motion.curve,
      builder: (context, wrong, child) => DefaultTextStyle.merge(
        style: style.c(Color.lerp(rest, t.colorScheme.over, wrong)!),
        child: child!,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('error', value: error, ifTrue: 'error'));
  }
}

/// A field with its label above and its error or its help text below, from the [parts] of [RawInputDecorator], which
/// already tells a screen reader about them. Without [hint] the texts below aren't shown, as while a list covers them.
/// For Frosted's own components.
Widget frostedFieldColumn(
  BuildContext context,
  RawInputDecoratorDetails parts, {
  bool hint = true,
  Widget Function(Widget hint)? hintBuilder,
}) {
  // The label and the help stand straight on the page: the page's ink
  // (FrostedPageForeground).
  final t = FrostedTheme.pageOf(context);
  final words = parts.error ?? parts.helper;
  // A field that takes no input is drawn off once, as one thing: its label,
  // its well and its words under it together (FrostedDim), so nothing in it
  // is dimmed twice and no word of it stands at full ink.
  return FrostedDim(
    off: !parts.enabled,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedChromeMetrics.fieldLabelGap,
          children: [
            // A wrong field's label takes its message's danger ink.
            if (parts.label case final label?)
              FrostedLabelText(error: parts.error != null, child: label),
            parts.control,
          ],
        ),
        // The help or the error eases in under the field; a list open over
        // it hides it at once.
        FrostedHintSlot(
          gap: FrostedChromeMetrics.fieldLabelGap,
          eased: hint,
          child: words == null || !hint
              ? null
              : KeyedSubtree(
                  key: ValueKey<bool>(parts.error != null),
                  child: (hintBuilder ?? (w) => w)(
                    parts.error != null
                        ? FrostedErrorText(child: words)
                        : DefaultTextStyle.merge(
                            style: t.textTheme.bodySmall.line(15.6),
                            child: words,
                          ),
                  ),
                ),
        ),
      ],
    ),
  );
}

/// The background of a text field, a little darker than what is round it. With the focus its glass becomes clearer
/// ([FrostedFocusRing]), and with an error it is red.
class FrostedWell extends StatelessWidget {
  /// The background of a field round [child].
  const FrostedWell({
    required this.child,
    this.radius,
    this.layers,
    this.focused = false,
    this.error = false,
    this.enabled = true,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  /// The corner radius; null uses the default.
  final double? radius;

  /// The styles of the field; null uses that of the text field theme.
  final FrostedStyleLayers? layers;

  /// Whether the field has the focus.
  final bool focused;

  /// Whether the field has an error, which makes it red.
  final bool error;

  /// Whether the field can be used.
  final bool enabled;

  /// The padding.
  final EdgeInsets padding;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final s =
        (layers ??
                FrostedStyleLayers(
                  null,
                  t.components.textField,
                  const <WidgetState>{},
                  t,
                ))
            .at({
              if (focused) WidgetState.focused,
              if (error) WidgetState.error,
              if (!enabled) WidgetState.disabled,
            });
    const knob = FrostedCorners.small;
    final corner = radius ?? t.corner(RawCorner.medium, FrostedCorners.r12);
    final cut =
        s.given(knob, own: corner) ??
        (radius != null || knob is RoundedRectangleBorder ? null : knob);
    final side = s.side;
    // .inp { background: rgba(255,255,255,.82);
    //   box-shadow: inset 0 0 0 1px rgba(21,21,45,.08) }
    // A field is recessed glass: a step darker than what holds it, shaded along
    // its top inside edge. In light mode the well wears one even lit rim all
    // round, never a dark line; in dark mode its edge is the dark glass's rim.
    // Wrong, the glass takes the danger's tint and the rim stays the glass's.
    // Holding focus, its frost clears as every part's does (FrostedFocusRing:
    // more of the colour behind, its rim a little brighter).
    final day = !t.isDark;
    final well = FrostedGlass(
      material: s.fill == null ? FrostedMaterial.well : FrostedMaterial.paint,
      radius: BorderRadius.circular(
        FrostedStyleLayers.radiusOf(cut, 0, corner),
      ),
      shape: cut,
      color: s.fill,
      overlayColor: s.overlay ?? (error ? t.colorScheme.overTint : null),
      edge: side?.color,
      edges: side == null
          ? const EdgeInsets.all(FrostedChromeMetrics.outline)
          : EdgeInsets.all(side.width),
      ring: side != null
          ? null
          : s.edge ?? (day ? FrostedChromeMetrics.litEdge : t.controlEdge),
      padding: s.padding?.resolve(Directionality.of(context)) ?? padding,
      child: child,
    );
    // Holding focus, the frost clears: no colour and no line; under a
    // resting pointer, a little.
    final lit = _WellRing(
      focused: focused,
      enabled: enabled,
      radius: FrostedStyleLayers.radiusOf(cut, 0, corner),
      shape: cut,
      child: well,
    );
    return FrostedDim(off: !enabled, child: s.sized(lit));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<FrostedStyleLayers>('layers', layers))
      ..add(DiagnosticsProperty<bool>('focused', focused))
      ..add(DiagnosticsProperty<bool>('error', error))
      ..add(DiagnosticsProperty<bool>('enabled', enabled))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding));
  }
}

/// Makes the background of a field clearer with the focus, and a little under the pointer.
class _WellRing extends StatefulWidget {
  const _WellRing({
    required this.focused,
    required this.enabled,
    required this.radius,
    required this.shape,
    required this.child,
  });

  final bool focused;
  final bool enabled;
  final double radius;
  final OutlinedBorder? shape;
  final Widget child;

  @override
  State<_WellRing> createState() => _WellRingState();
}

class _WellRingState extends State<_WellRing> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: FrostedFocusRing(
      // A press round the well (a select's, a drop zone's) holds the keys
      // for it: the well clears as its own.
      shown: widget.focused || FrostedClearing.litOf(context) >= 1,
      hovered: _hovered && widget.enabled,
      radius: widget.radius,
      shape: widget.shape,
      child: widget.child,
    ),
  );
}
