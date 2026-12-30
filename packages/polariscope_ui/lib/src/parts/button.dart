import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart' show radiusOf, roundEnd, wordsOn;
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { standard, primary, text }

/// A button moulded in clear plastic: a press shows as interference rings
/// round the finger, which relax as it lifts.
///
/// [PolariscopeButton.primary] prints the screen's main action in ink on the
/// plastic; [PolariscopeButton.text] is plastic with no moulding stress,
/// seen only when touched.
///
/// ```dart
/// PolariscopeButton(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Actions}
class PolariscopeButton extends StatelessWidget {
  /// A plastic key: most of a screen's actions.
  const PolariscopeButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.standard;

  /// A key with its face printed in the key ink: the screen's main action.
  /// With [isDestructiveAction], printed in the danger ink.
  const PolariscopeButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// Words on plastic with no moulding stress: the least of a screen's
  /// actions.
  const PolariscopeButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Whether it is drawn round, out to its own edge, where [PolariscopeButton.text]
  /// keeps clear room round its words.
  @internal
  bool get isDrawnRound => _kind != _Kind.text;

  /// What a press does; null disables the button.
  final VoidCallback? onPressed;

  /// What a long press does.
  final VoidCallback? onLongPress;

  /// The label, usually a [Text].
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// A smaller key, 32 high, for dense rows.
  final bool small;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// This button's style, over the theme's for its kind
  /// ([PolariscopeThemeData.buttonStyle],
  /// [PolariscopeThemeData.primaryButtonStyle],
  /// [PolariscopeThemeData.textButtonStyle]): the ink its face is printed in
  /// (`backgroundColor`), its words (`foregroundColor`, `textStyle`), its
  /// icon (`iconColor`, `iconSize`), `borderRadius`, `padding`,
  /// `minimumSize`, `mouseCursor`, and its own light
  /// ([PolariscopeBands.asStyle], [PolariscopeEffects.asStyle]). Out of use
  /// it is annealed plastic in any style.
  ///
  /// ```dart
  /// PolariscopeButton(
  ///   style: const PolariscopeStyle(
  ///     backgroundColor: WidgetStatePropertyAll(Color(0xFF1F6F5C)),
  ///   ),
  ///   onPressed: start,
  ///   child: const Text('Start'),
  /// )
  /// ```
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final layers = [
      style,
      switch (_kind) {
        _Kind.standard => theme.buttonStyle,
        _Kind.primary => theme.primaryButtonStyle,
        _Kind.text => theme.textButtonStyle,
      },
    ];
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: cursorOf(layers),
      builder: (context, states, _) => RawTapTargetPadding(
        child: _ButtonBody(
          kind: _kind,
          states: states,
          look: RawStyleOf(layers, states),
          icon: icon,
          destructive: isDestructiveAction,
          small: small,
          child: child,
        ),
      ),
    );
  }
}

class _ButtonBody extends StatelessWidget {
  const _ButtonBody({
    required this.kind,
    required this.states,
    required this.look,
    required this.icon,
    required this.destructive,
    required this.small,
    required this.child,
  });

  final _Kind kind;
  final Set<WidgetState> states;
  final RawStyleOf look;
  final Widget? icon;
  final bool destructive;
  final bool small;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final disabled = disabledIn(states);
    final dir = Directionality.of(context);
    final radius = radiusOf(
      look,
      kind == _Kind.text || small ? theme.shapes.small : theme.shapes.control,
      dir,
    );
    final ownInk = disabled ? null : look.backgroundColor;
    final printed =
        ownInk ??
        (kind == _Kind.primary && !disabled
            ? (destructive ? c.danger : c.key)
            : null);
    final ink = disabled
        ? c.annealedInk
        : look.foregroundColor ??
              (ownInk != null
                  ? wordsOn(ownInk)
                  : printed != null
                  ? (destructive ? c.onDanger : c.onKey)
                  : destructive
                  ? c.danger
                  : c.ink);
    final glyph = disabled ? ink : look.iconColor ?? ink;
    final ground = disabled ? c.annealed : groundOf(context);
    final label = theme.textTheme.label
        .copyWith(
          color: ink,
          fontSize: small ? 14 : null,
          fontVariations: const [FontVariation.weight(580)],
        )
        .merge(look.textStyle);
    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          IconTheme.merge(
            data: IconThemeData(
              color: glyph,
              size: look.iconSize ?? (small ? 18 : 20),
            ),
            child: icon!,
          ),
          const Gap(8),
        ],
        Flexible(child: relieved(child, label, maxLines: 1)),
      ],
    );
    final least = look.minimumSize;
    content = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: least?.height ?? theme.density.height(small ? 32 : 40),
        minWidth: least?.width ?? (small ? 32 : 40),
      ),
      child: Padding(
        padding:
            look.padding(dir) ??
            theme.density.padding(
              EdgeInsets.symmetric(
                horizontal: kind == _Kind.text || small ? 12 : 18,
                vertical: 6,
              ),
            ),
        child: Center(widthFactor: 1, heightFactor: 1, child: content),
      ),
    );
    if (printed != null) {
      content = Relief(ground: printed, printed: true, child: content);
    }
    return Moulding(
      kind: PolariscopeButton,
      effects: look.effects,
      mould: Mould(
        ground: ground,
        radius: radius,
        residual: kind == _Kind.text ? 0 : 1,
        annealed: disabled,
        // A text key is clear at rest: drawn under a load (a resting mouse's
        // too) or the focus tint.
        clear: kind == _Kind.text && !disabled && printed == null,
        print: printed == null
            ? null
            : MouldPrint(
                color: printed,
                words: ownInk == null && look.foregroundColor == null
                    ? null
                    : ink,
                keepsHue: destructive || ownInk != null,
              ),
        bands: look.bands,
      ),
      pressed: pressedIn(states),
      focused: focusedIn(states),
      enabled: !disabled,
      child: content,
    );
  }
}

/// A round plastic key holding an icon.
///
/// With [selected], it is a toggle: its face is printed while on.
///
/// {@category Actions}
class PolariscopeIconButton extends StatelessWidget {
  /// A key showing [icon], heard as [semanticLabel].
  const PolariscopeIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
    this.small = false,
    this.flat = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// What a press does; null disables it.
  final VoidCallback? onPressed;

  /// For a toggle: whether it is on. Null: not a toggle.
  final bool? selected;

  /// 32 across rather than 40.
  final bool small;

  /// No moulding stress at rest (in a toolbar, a toast).
  final bool flat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// This key's style, over [PolariscopeThemeData.iconButtonStyle]: the ink
  /// its face is printed in (`backgroundColor`), its icon (`iconColor`,
  /// else `foregroundColor`, and `iconSize`), `borderRadius`, its side
  /// (`minimumSize`'s height), `mouseCursor`, and its own light
  /// ([PolariscopeBands.asStyle], [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) =>
      _build(context, [style, PolariscopeTheme.of(context).iconButtonStyle]);

  Widget _build(BuildContext context, List<RawStyle?> layers) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    semanticSelected: selected,
    selected: selected ?? false,
    mouseCursor: cursorOf(layers),
    builder: (context, states, _) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final disabled = disabledIn(states);
      final on = selected ?? false;
      final look = RawStyleOf(layers, {
        ...states,
        if (on) WidgetState.selected,
      });
      final size =
          look.minimumSize?.height ??
          theme.density.height(small ? 32 : 40, least: 24);
      final ownInk = disabled ? null : look.backgroundColor;
      // A flat key stands clear on the part under it: on a printed one (a
      // chosen row's menu key) its glyph takes the print's ink, as the row's
      // words do, at rest, under a load and pressed.
      final onPrint = flat && Relief.printedOf(context);
      final ink = disabled
          ? c.annealedInk
          : look.iconColor ??
                look.foregroundColor ??
                (ownInk != null
                    ? wordsOn(ownInk)
                    : (on || onPrint ? c.onKey : c.ink));
      Widget glyph = Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: ink,
            size: look.iconSize ?? (small ? 18 : 20),
            applyTextScaling: false,
          ),
          // A letter for a glyph (a toolbar's B) keeps a halo of the
          // plastic, as words do, readable over a press's rings.
          child: icon is Text
              ? relieved(
                  icon,
                  DefaultTextStyle.of(context).style.copyWith(color: ink),
                )
              : icon,
        ),
      );
      final print = ownInk ?? (on && !disabled ? c.key : null);
      final printed = print != null;
      if (printed) glyph = Relief(ground: print, printed: true, child: glyph);
      final key = SizedBox.square(
        dimension: size,
        child: Moulding(
          kind: PolariscopeIconButton,
          effects: look.effects,
          mould: Mould(
            // A flat key turned off stays as bare as it was on: only its
            // ink anneals (a calendar's first month, a toolbar's undo).
            ground: disabled && !flat ? c.annealed : groundOf(context),
            radius: radiusOf(
              look,
              roundEnd(PolariscopeTheme.of(context), size / 2),
              Directionality.of(context),
            ),
            residual: flat ? 0 : 1,
            // Annealed plastic shows its edge; a flat key has none to show.
            annealed: disabled && !flat,
            // A flat key is clear at rest: drawn under a load or the focus
            // tint. Printed, its ink shows always.
            clear: flat && !printed,
            print: printed
                ? MouldPrint(
                    color: print,
                    words: ownInk == null ? null : ink,
                    keepsHue: ownInk != null,
                  )
                : null,
            bands: look.bands,
          ),
          pressed: pressedIn(states),
          focused: focusedIn(states),
          enabled: !disabled,
          child: glyph,
        ),
      );
      return RawTapTargetPadding(child: key);
    },
  );
}
