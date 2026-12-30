/// The buttons: [BrutalButton], [BrutalIconButton], [BrutalSplitButton] and
/// [BrutalFloatingButton].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show BrutalSpinner;
import 'localizations.dart';
import 'menu.dart';
import 'options.dart';
import 'shared/state_rule.dart';
import 'shared/keyed_row.dart';
import 'shared/named_button.dart';
import 'shared/pointer_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/words_room.dart';

enum _ButtonKind { framed, filled, text }

/// A button with a border and a hard shadow. A press moves it into its shadow.
///
/// The unnamed constructor is an ordinary button, [BrutalButton.filled] the
/// main action of a page, and [BrutalButton.text] a less important one, without
/// a border or a shadow. Null [onPressed] disables it.
///
/// It is as wide as its content, or as wide as its parent makes it.
/// [BrutalButton.styleFrom] makes a style from single values.
///
/// ```dart
/// BrutalButton.filled(onPressed: checkout, icon: const Icon(LucideIcons.ticket), child: const Text('Buy tickets'))
/// ```
class BrutalButton extends StatelessWidget {
  /// An ordinary button, with a border and a shadow.
  const BrutalButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.busy = false,
  }) : _kind = _ButtonKind.framed;

  /// The main action of a page, in the accent colour.
  const BrutalButton.filled({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.busy = false,
  }) : _kind = _ButtonKind.filled;

  /// A less important action: only a label with a line under it, which a press
  /// makes thicker. It has no padding of its own, so its label starts where the
  /// text above it does.
  const BrutalButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.busy = false,
  }) : _kind = _ButtonKind.text;

  /// A style from single values, as `ButtonStyle.styleFrom` makes one.
  ///
  /// The colours are the same in every state but disabled, because a press
  /// moves the button and doesn't tint it. [disabledFill] and
  /// [disabledForeground] are the colours of the disabled button; null uses the
  /// others at 38%. [shadow] is the hard shadow of this button
  /// ([brutalShadowSlot]).
  ///
  /// Every other value counts in every state, and one that is null comes from
  /// the theme.
  ///
  /// ```dart
  /// BrutalButton.filled(style: BrutalButton.styleFrom(fill: const Color(0xFF0A7D4F), foreground: const Color(0xFFFFFFFF), shadow: const BrutalShadow(offset: Offset(6, 6))), onPressed: save, child: const Text('Save'))
  /// ```
  static BrutalStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? edge,
    Color? disabledFill,
    Color? disabledForeground,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    BrutalShadow? shadow,
    List<BoxShadow>? shadows,
    double? depth,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    Size? tapTargetSize,
    RawMotion? motion,
  }) {
    final style = RawStyle.from(
      backgroundColor: fill,
      foregroundColor: foreground,
      iconColor: iconColor,
      sideColor: edge,
      disabledBackgroundColor: disabledFill,
      disabledForegroundColor: disabledForeground,
      tones: const BrutalStateTones(),
      side: side,
      shape: shape,
      borderRadius: borderRadius,
      padding: padding,
      minimumSize: minimumSize,
      maximumSize: maximumSize,
      fixedSize: fixedSize,
      alignment: alignment,
      textStyle: textStyle,
      iconSize: iconSize,
      enabledMouseCursor: enabledMouseCursor,
      disabledMouseCursor: disabledMouseCursor,
      depth: depth,
      shadows: shadows,
      tapTargetSize: tapTargetSize,
      motion: motion,
    );
    if (shadow == null) return style;
    return style.copyWith(
      slots: {
        ...style.slots,
        brutalShadowSlot: WidgetStatePropertyAll<BrutalShadow>(shadow),
      },
    );
  }

  /// Called when it is pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Called after a long press.
  final VoidCallback? onLongPress;

  /// The label: a [Text] or any widget.
  ///
  /// A [Text] takes a second line when the button is too narrow, and a third
  /// with large text, and is cut off with an ellipsis after that.
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something; it is then in the danger colour.
  final bool isDestructiveAction;

  /// Its style, over that of its kind: [BrutalThemeData.framedButtonStyle],
  /// [BrutalThemeData.filledButtonStyle] or [BrutalThemeData.textButtonStyle].
  /// With [isDestructiveAction], [BrutalThemeData.destructiveButtonStyle] is
  /// between the two.
  ///
  /// Uses all its properties but `overlayColor`, and [brutalShadowSlot] for its
  /// hard shadow.
  final BrutalStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether its action is running: a spinner is in the place of the label, and
  /// a press does nothing.
  final bool busy;

  final _ButtonKind _kind;

  BrutalSurfaceDecoration _face(
    BrutalThemeData theme,
    Set<WidgetState> states,
  ) => _buttonFace(
    theme,
    states,
    kind: _kind,
    destructive: isDestructiveAction,
    style: style,
  );

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawButton(
      mouseCursor: brutalCursor(
        _buttonLayers(theme, _kind, isDestructiveAction, style),
      ),
      onPressed: busy && onPressed != null ? _stay : onPressed,
      onLongPress: busy ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticValue: busy ? BrutalLocalizations.of(context).busyLabel : null,
      builder: (context, states, _) {
        final layered = RawStyleOf(
          _buttonLayers(theme, _kind, isDestructiveAction, style),
          states,
        );
        final face = _face(theme, states);
        final text = _kind == _ButtonKind.text;
        // Held down, a text button turns over: its rule rises behind its
        // words, which take the other ink.
        final held =
            text &&
            states.contains(WidgetState.pressed) &&
            !states.contains(WidgetState.disabled);
        final padding =
            layered.padding(Directionality.of(context)) ??
            (text
                ? EdgeInsets.zero
                : EdgeInsets.symmetric(
                    horizontal: 20 + theme.density.paddingDelta,
                  ));
        final least = layered.minimumSize ?? Size(0, theme.controlHeight);
        final minimum = Size(
          least.width,
          brutalGrownHeight(context, least.height),
        );
        // The face's words: the label's own colour is ink, which on
        // signal in dark mode would be light words on orange.
        final type = theme.textTheme.label
            .copyWith(
              color: held
                  ? theme.colors.onColor(face.foreground)
                  : face.foreground,
            )
            .merge(layered.textStyle);
        final box = brutalBox(layered, minimum);
        final room = _LabelRoom(
          context,
          type.merge(switch (child) {
            final Text label => label.style,
            _ => null,
          }),
        );
        final words = DefaultTextStyle.merge(
          style: type,
          maxLines: room.lines,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          child: BrutalWordsRoom(
            // Two lines stand clear of the rule. One line keeps the height it
            // had: this is the room it leaves in it.
            room:
                child is! Text ||
                    text ||
                    layered.padding(Directionality.of(context)) != null
                ? 0
                : room.spare(minimum.height - 2 * theme.borderWidth),
            line: room.line,
            lines: switch (child) {
              Text(:final maxLines?) => maxLines,
              _ => room.lines,
            },
            child: child is Text
                ? RawCapCenter(
                    capHeightFactor: BrutalTheme.of(context).capHeightFactor,
                    child: child,
                  )
                : child,
          ),
        );
        final row = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              IconTheme.merge(
                // The glyph grows with the words beside it.
                data: IconThemeData(
                  size: MediaQuery.textScalerOf(context)
                      .scale(layered.iconSize ?? 20),
                ),
                child: icon!,
              ),
              const SizedBox(width: BrutalSpacing.small),
            ],
            Flexible(
              child: text
                  ? _Underlined(
                      color: face.foreground,
                      width: theme.borderWidth,
                      press: brutalTravel(states),
                      child: words,
                    )
                  : words,
            ),
          ],
        );
        final Widget content = busy
            ? Stack(
                alignment: Alignment.center,
                children: [
                  // The words hold its size and still name it.
                  Opacity(opacity: 0, alwaysIncludeSemantics: true, child: row),
                  BrutalSpinner(size: 20, color: face.foreground),
                ],
              )
            : row;
        final align = layered.alignment ?? Alignment.center;
        return brutalTapTarget(
          context,
          layered,
          child: ConstrainedBox(
            constraints: box,
            child: text
                ? BrutalSurface(
                    decoration: face.copyWith(travel: 0),
                    child: Padding(
                      padding: padding,
                      child: Align(
                        alignment: align,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: content,
                      ),
                    ),
                  )
                : AnimatedBrutalSurface(
                    decoration: face,
                    child: Padding(
                      padding: padding,
                      child: Align(
                        alignment: align,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: content,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<_ButtonKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// How many lines the label of a button may have: two, or three with large
/// text.
class _LabelRoom {
  _LabelRoom(BuildContext context, TextStyle type) {
    final scaler = MediaQuery.textScalerOf(context);
    line = scaler.scale(type.fontSize ?? 16) * (type.height ?? 1.25);
    lines = scaler.scale(16) > 20 ? 3 : 2;
  }

  /// The height of a line.
  late final double line;

  /// The number of lines.
  late final int lines;

  /// The space that one line leaves above and below it in a button of this
  /// [height], at most 6.
  double spare(double height) => ((height - line) / 2).clamp(0, 6);
}

/// The styles of a button, the most important first: its own, that for a
/// destructive action, and that of its kind.
List<BrutalStyle?> _buttonLayers(
  BrutalThemeData theme,
  _ButtonKind kind,
  bool destructive,
  BrutalStyle? style,
) => [
  style,
  if (destructive) theme.destructiveButtonStyle,
  switch (kind) {
    _ButtonKind.framed => theme.framedButtonStyle,
    _ButtonKind.filled => theme.filledButtonStyle,
    _ButtonKind.text => theme.textButtonStyle,
  },
];

/// The surface of a button in these [states], for a [BrutalButton] and both
/// halves of a [BrutalSplitButton].
BrutalSurfaceDecoration _buttonFace(
  BrutalThemeData theme,
  Set<WidgetState> states, {
  required _ButtonKind kind,
  required bool destructive,
  BrutalStyle? style,
  List<BrutalStyle?>? layers,
}) {
  final c = theme.colors;
  final layered = RawStyleOf(
    layers ?? _buttonLayers(theme, kind, destructive, style),
    states,
  );
  final disabled = states.contains(WidgetState.disabled);
  final pressed = states.contains(WidgetState.pressed);
  final focus = states.contains(WidgetState.focused)
      ? theme.focusColorOn(kind == _ButtonKind.text ? c.surface : c.foreground)
      : c.foreground.withValues(alpha: 0);
  const clear = Color(0x00000000);
  if (kind == _ButtonKind.text) {
    final words = disabled
        ? c.disabled
        : destructive
        ? c.danger
        : c.foreground;
    return layered.form(
      BrutalSurfaceDecoration(
        fill: clear,
        border: clear,
        foreground: layered.foregroundColor ?? words,
        focus: focus,
        borderWidth: 0,
        travel: pressed ? 1 : 0,
      ),
    );
  }
  if (disabled) {
    return layered.form(
      BrutalSurfaceDecoration(
        fill: layered.backgroundColor ?? c.surface,
        border: layered.ruleColor(c) ?? c.disabled,
        foreground: layered.foregroundColor ?? c.disabled,
        shadow: theme.shadowColor.withValues(alpha: 0),
      ),
    );
  }
  final fill = switch (kind) {
    _ButtonKind.filled => destructive ? c.danger : c.signal,
    _ => c.surface,
  };
  final words = switch (kind) {
    _ButtonKind.filled => destructive ? c.onDanger : c.onSignal,
    _ => destructive ? c.danger : c.foreground,
  };
  // A fill of the caller's own takes black or white words by contrast.
  final given = layered.backgroundColor;
  return layered.form(
    BrutalSurfaceDecoration(
      fill: given ?? fill,
      border: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
      foreground:
          layered.foregroundColor ?? (given == null ? words : c.onColor(given)),
      shadow: theme.shadowColor,
      // Half way into its shadow under a pointer; a press takes it home.
      travel: brutalTravel(states),
      focus: focus,
    ),
  );
}

/// The label of a text button over its line, which is thicker while the pointer
/// is over it and fills the space behind the label while pressed.
class _Underlined extends StatefulWidget {
  const _Underlined({
    required this.color,
    required this.width,
    required this.press,
    required this.child,
  });

  final Color color;
  final double width;

  // How far into a press: 0 at rest, a half under a pointer, 1 held.
  final double press;
  final Widget child;

  @override
  State<_Underlined> createState() => _UnderlinedState();
}

class _UnderlinedState extends State<_Underlined>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(vsync: this)
    ..value = widget.press;

  @override
  void didUpdateWidget(_Underlined old) {
    super.didUpdateWidget(old);
    if (old.press != widget.press) {
      BrutalTheme.of(context).motion.press
          .drive(_press, widget.press, mode: RawMotionScope.of(context));
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RulePainter(_press, widget.color, widget.width),
    child: Padding(
      padding: const EdgeInsets.only(bottom: BrutalSpacing.tight),
      child: widget.child,
    ),
  );
}

class _RulePainter extends CustomPainter {
  _RulePainter(this.press, this.color, this.width) : super(repaint: press);

  final Animation<double> press;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    // To half way the rule doubles; from there it rises to the words' top
    // and reaches past them at each side.
    final rise = ((press.value - 0.5) * 2).clamp(0.0, 1.0);
    final height = rise > 0
        ? 2 * width + (size.height - 2 * width) * rise
        : width + width * 2 * press.value.clamp(0.0, 0.5);
    final reach = BrutalSpacing.tight * rise;
    canvas.drawRect(
      Rect.fromLTRB(
        -reach,
        size.height - height,
        size.width + reach,
        size.height,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color || old.width != width;
}

enum _IconButtonKind { framed, plain }

/// A square button with an icon.
///
/// The unnamed constructor has a border and a hard shadow, as a [BrutalButton].
/// [BrutalIconButton.plain] has neither, for a bar or a cell with a border of
/// its own.
///
/// ```dart
/// BrutalIconButton(onPressed: () => share(), tooltip: 'Share', icon: const Icon(LucideIcons.share2))
/// ```
class BrutalIconButton extends StatelessWidget {
  /// An icon button with a border and a shadow.
  const BrutalIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.framed;

  /// An icon button without a border or a shadow. A press fills it.
  const BrutalIconButton.plain({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.plain;

  /// Called when it is pressed; null disables the button.
  final VoidCallback? onPressed;

  /// The icon.
  final Widget icon;

  /// Its name, shown in a [BrutalTooltip] and read by a screen reader.
  final String tooltip;

  /// Whether it is on; its colours are then the other way round. Null makes it
  /// a plain button, while true or false makes it a toggle, which a screen
  /// reader reads as on or off.
  final bool? isSelected;

  /// Its style, over [BrutalThemeData.iconButtonStyle].
  ///
  /// Doesn't use `padding`, `textStyle` or `overlayColor`. The height of
  /// `minimumSize` is the side of the square, and [brutalShadowSlot] its hard
  /// shadow.
  final BrutalStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _IconButtonKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final button = RawButton(
      mouseCursor: brutalCursor([style, theme.iconButtonStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      semanticLabel: tooltip,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final on = states.contains(WidgetState.selected);
        final plain = _kind == _IconButtonKind.plain;
        final inverted = on || (plain && pressed);
        final focus = states.contains(WidgetState.focused)
            ? theme.focusColorOn(
                plain && !inverted
                    ? (layered.backgroundColor ?? c.surface)
                    : c.foreground,
              )
            : c.foreground.withValues(alpha: 0);
        final face = layered.form(
          BrutalSurfaceDecoration(
            fill:
                layered.backgroundColor ??
                (inverted
                    ? c.foreground
                    : (plain ? c.foreground.withValues(alpha: 0) : c.surface)),
            border: plain
                ? c.foreground.withValues(alpha: 0)
                : disabled
                ? layered.ruleColor(c) ?? c.disabled
                : layered.sideColor ?? c.foreground,
            foreground:
                layered.foregroundColor ??
                (layered.backgroundColor != null
                    ? c.onColor(layered.backgroundColor!)
                    : disabled
                    ? c.disabled
                    : (inverted ? c.paper : c.foreground)),
            shadow: plain || disabled
                ? theme.shadowColor.withValues(alpha: 0)
                : theme.shadowColor,
            travel: plain ? 0 : brutalTravel(states),
            focus: focus,
            borderWidth: plain ? 0 : null,
          ),
        );
        final side = layered.minimumSize?.height ?? theme.controlHeight;
        return brutalTapTarget(
          context,
          layered,
          child: SizedBox.fromSize(
            size: layered.sizeOf(Size.square(side)),
            child: AnimatedBrutalSurface(
              decoration: face,
              // A plain key has no shadow to slide into: under a pointer
              // it takes a cell's rule.
              child: CustomPaint(
                foregroundPainter:
                    plain &&
                        brutalPointed(states) &&
                        !states.contains(WidgetState.focused)
                    ? BrutalKeyedRowPainter(face.foreground)
                    : null,
                child: Align(
                  alignment: layered.alignment ?? Alignment.center,
                  child: IconTheme.merge(
                    data: IconThemeData(size: layered.iconSize ?? 20),
                    child: icon,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    return brutalNamed(context, tooltip, child: button);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}

/// A button for a main action, with a second one beside it that opens a menu
/// with other ways to do it. Each has its own border, shadow and press.
///
/// Null [onPressed] disables the main action, but not the menu. An item of
/// [actions] whose `onPressed` is null is disabled in the menu.
///
/// ```dart
/// BrutalSplitButton(onPressed: save, actions: [BrutalMenuItem(label: Text('Save a copy'), onPressed: saveCopy), BrutalMenuItem(label: Text('Save as template'), onPressed: saveTemplate)], child: Text('Save'))
/// ```
class BrutalSplitButton extends StatelessWidget {
  /// A split button for [onPressed], with [actions] in its menu.
  const BrutalSplitButton({
    super.key,
    required this.onPressed,
    required this.actions,
    required this.child,
    this.filled = false,
    this.menuLabel,
    this.style,
  });

  /// The label of the main action: a [Text] or any widget.
  final Widget child;

  /// Called when the main action is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The items of the menu.
  final List<BrutalMenuItem> actions;

  /// Whether both are in the accent colour, for the main action of a page.
  final bool filled;

  /// The label of the second button for a screen reader; null uses "More
  /// options" in the reader's language.
  final String? menuLabel;

  /// The style of both, over [BrutalThemeData.filledButtonStyle] or
  /// [BrutalThemeData.framedButtonStyle].
  ///
  /// Its sizes are the height of both and the width of the second one. The
  /// first is as wide as its label.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final kind = filled ? _ButtonKind.filled : _ButtonKind.framed;
    final layers = _buttonLayers(theme, kind, false, style);
    return RawSplitButton(
      label: brutalTextOf(child) ?? '',
      labelWidget: child,
      onPressed: onPressed,
      actions: [
        for (final item in actions)
          RawSplitAction(
            label: brutalTextOf(item.label) ?? '',
            labelWidget: item.label,
            onPressed: item.onPressed,
            checked: item.checked,
            data: item,
          ),
      ],
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      // The main half gives way where the two are wider than the row
      // (large text on a phone): its label ends in an ellipsis.
      layoutBuilder: (context, main, toggle) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: main),
          const SizedBox(width: BrutalSpacing.tight),
          toggle,
        ],
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, :isOpen) = details;
        // The menu half stays pressed home while its menu is open.
        final now = {
          ...states,
          if (isOpen && part == RawSplitPart.toggle) WidgetState.pressed,
        };
        final layered = RawStyleOf(layers, now);
        final face = _buttonFace(
          theme,
          now,
          kind: kind,
          destructive: false,
          layers: layers,
        );
        final side = layered.minimumSize?.height ?? theme.controlHeight;
        final height = layered
            .sizeOf(Size.square(brutalGrownHeight(context, side)))
            .height;
        return brutalTapTarget(
          context,
          layered,
          child: SizedBox(
            height: height,
            width: part == RawSplitPart.toggle
                ? layered.sizeOf(Size.square(side)).width
                : null,
            child: AnimatedBrutalSurface(
              decoration: face,
              child: part == RawSplitPart.main
                  ? Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          EdgeInsets.symmetric(
                            horizontal: 20 + theme.density.paddingDelta,
                          ),
                      child: Center(
                        widthFactor: 1,
                        child: brutalSlot(
                          child,
                          layered.text(
                            theme.textTheme.label.copyWith(
                              color: face.foreground,
                            ),
                          ),
                          (w, s) => RawCapCenter(
                            capHeightFactor: BrutalTheme.of(context)
                                .capHeightFactor,
                            child: Text(
                              w,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: s,
                            ),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                  : Center(
                      child: _Turned(
                        open: isOpen,
                        child: CustomPaint(
                          size: const Size(12, 8),
                          painter: _TrianglePainter(face.foreground),
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => FadeTransition(
        opacity: info.animation,
        child: BrutalMenuPanel(
          maxHeight: info.maxSize.height - theme.shadowReach,
          children: items,
        ),
      ),
      itemBuilder: (context, action, states) {
        final item = action.data! as BrutalMenuItem;
        return BrutalMenuRow(
          label: item.label,
          icon: item.icon,
          states: states,
          chosen: action.checked ?? false,
          isDestructiveAction: item.isDestructiveAction,
          trailing: switch (item.shortcutLabel(context)) {
            final keys? => Text(keys),
            null => null,
          },
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(IntProperty('actions', actions.length))
      ..add(FlagProperty('filled', value: filled, ifTrue: 'filled'));
  }
}

/// Turns [child] upside down while [open], at once under Reduce Motion.
class _Turned extends StatelessWidget {
  const _Turned({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 0.5 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 140),
    builder: (context, turns, child) =>
        Transform.rotate(angle: turns * 6.283185307179586, child: child),
    child: child,
  );
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}

/// A large button over the content of a page, for its main action: a square
/// with an icon, or a wide button with a [label] too.
///
/// Put it in a `Stack` over the page, at the bottom end.
///
/// ```dart
/// BrutalFloatingButton(icon: Icon(LucideIcons.plus), tooltip: 'New event', onPressed: create)
/// ```
class BrutalFloatingButton extends StatelessWidget {
  /// A floating button.
  const BrutalFloatingButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.label,
    this.style,
  });

  /// Called when it is pressed; null disables the button.
  final VoidCallback? onPressed;

  /// The icon.
  final Widget icon;

  /// Its name when it has no [label], shown in a [BrutalTooltip] and read by a
  /// screen reader.
  final String tooltip;

  /// The label beside the icon: a [Text] or any widget.
  final Widget? label;

  /// Its style, over [BrutalThemeData.floatingButtonStyle].
  ///
  /// Without a [label], the height of `minimumSize` is also its width.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final button = RawButton(
      mouseCursor: brutalCursor([style, theme.floatingButtonStyle]),
      onPressed: onPressed,
      semanticLabel: brutalTextOf(label) ?? tooltip,
      excludeSemantics: label == null || brutalTextOf(label) != null,
      builder: (context, states, _) {
        final layers = [style, theme.floatingButtonStyle];
        final layered = RawStyleOf(layers, states);
        final face = _buttonFace(
          theme,
          states,
          kind: _ButtonKind.filled,
          destructive: false,
          layers: layers,
        );
        final side = layered.minimumSize?.height ?? 64;
        // A round key is its square; with a label, as long as its words, and
        // as the style's sizes hold it.
        return ConstrainedBox(
          constraints: label == null
              ? BoxConstraints.tight(layered.sizeOf(Size.square(side)))
              : layered.boxOf(BoxConstraints.tightFor(height: side)),
          child: AnimatedBrutalSurface(
            decoration: face,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(
                    horizontal: label == null ? 0 : BrutalSpacing.large,
                  ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 28,
                      color: face.foreground,
                    ),
                    child: icon,
                  ),
                  if (label != null) ...[
                    const SizedBox(width: BrutalSpacing.medium),
                    brutalSlot(
                      label!,
                      layered.text(
                        theme.textTheme.label.copyWith(color: face.foreground),
                      ),
                      (w, s) => RawCapCenter(
                        capHeightFactor: BrutalTheme.of(context)
                            .capHeightFactor,
                        child: Text(w, maxLines: 1, style: s),
                      ),
                      maxLines: 1,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
    return RawToasterKeepClear(
      child: label == null
          ? brutalNamed(context, tooltip, child: button)
          : button,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null));
  }
}

void _stay() {}

/// How the colours of [BrutalButton.styleFrom] change with the state: only a
/// disabled button has others, at 38%. A press or the pointer moves the button
/// into its shadow, and doesn't tint it.
///
/// ```dart
/// RawStyle.from(backgroundColor: const Color(0xFFFFD23F), tones: const BrutalStateTones())
/// ```
class BrutalStateTones extends RawStateTones {
  /// The colours by state of Brutalism.
  const BrutalStateTones();

  static Color _faded(Color color, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? color.withValues(alpha: color.a * 0.38)
      : color;

  @override
  Color fill(Color base, Set<WidgetState> states) => _faded(base, states);

  @override
  Color foreground(Color base, Set<WidgetState> states) => _faded(base, states);

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool brutalHasFace(Widget? child) => switch (child) {
  BrutalButton(:final _kind) => _kind != _ButtonKind.text,
  BrutalIconButton(:final _kind) => _kind != _IconButtonKind.plain,
  _ => false,
};
