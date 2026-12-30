/// Buttons, toggle buttons, segmented buttons, groups of buttons, and links.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../color.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../parts/cap_label.dart';
import '../parts/part_style.dart';
import '../parts/group_radio.dart';
import '../parts/state_container.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/button_group_large_tokens.g.dart';
import '../internal/tokens/button_group_medium_tokens.g.dart';
import '../internal/tokens/button_group_small_tokens.g.dart';
import '../internal/tokens/button_group_x_large_tokens.g.dart';
import '../internal/tokens/button_group_x_small_tokens.g.dart';
import '../internal/tokens/button_large_tokens.g.dart';
import '../internal/tokens/button_medium_tokens.g.dart';
import '../internal/tokens/button_small_tokens.g.dart';
import '../internal/tokens/button_x_large_tokens.g.dart';
import '../internal/tokens/button_x_small_tokens.g.dart';
import '../internal/tokens/connected_button_group_large_tokens.g.dart';
import '../internal/tokens/connected_button_group_medium_tokens.g.dart';
import '../internal/tokens/connected_button_group_small_tokens.g.dart';
import '../internal/tokens/connected_button_group_x_large_tokens.g.dart';
import '../internal/tokens/connected_button_group_x_small_tokens.g.dart';
import '../internal/tokens/elevated_button_tokens.g.dart';
import '../internal/tokens/filled_button_tokens.g.dart';
import '../internal/tokens/filled_tonal_button_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/outlined_button_tokens.g.dart';
import '../internal/tokens/text_button_tokens.g.dart';
import '../internal/tokens/tonal_button_tokens.g.dart';
import '../parts/squeeze_limit.dart';
import '../parts/width_probe.dart';
import '../motion.dart';
import '../shape.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import 'loading.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';
import '../parts/corners.dart';

/// The kinds of buttons, the strongest first.
enum ExpressiveButtonKind {
  /// For the most important action.
  filled,

  /// For an important action beside the main one.
  tonal,

  /// For other actions, with a border.
  outlined,

  /// As [tonal], with a shadow, for a button on a busy background.
  elevated,

  /// For the least important actions: only a label.
  text,
}

/// The heights of a button. [large] and [extraLarge] are for one big action on
/// a page.
enum ExpressiveButtonSize {
  /// 32.
  extraSmall,

  /// 40, the usual height.
  small,

  /// 56.
  medium,

  /// 96.
  large,

  /// 136.
  extraLarge;

  /// The height, in logical pixels.
  double get height => _ButtonMetrics.of(this).height;
}

/// The corners of a button.
enum ExpressiveButtonShape {
  /// Round ends.
  round,

  /// Less rounded corners.
  square,
}

/// The kinds of toggle buttons.
enum ExpressiveToggleButtonKind {
  /// With a background; strong while on.
  filled,

  /// With a shadow; strong while on.
  elevated,

  /// In the secondary colour.
  tonal,

  /// With a border; dark while on, or light in dark mode.
  outlined,
}

/// The colours of a toggle button. One that is null comes from its kind.
@immutable
class ExpressiveToggleButtonColors with Diagnosticable {
  /// Colours for a toggle button; those left out come from its kind.
  const ExpressiveToggleButtonColors({
    this.container,
    this.content,
    this.checkedContainer,
    this.checkedContent,
  });

  /// The background while off.
  final Color? container;

  /// The label and the icon while off.
  final Color? content;

  /// The background while on.
  final Color? checkedContainer;

  /// The label and the icon while on.
  final Color? checkedContent;

  /// A copy with some of the colours replaced.
  ExpressiveToggleButtonColors copyWith({
    Color? container,
    Color? content,
    Color? checkedContainer,
    Color? checkedContent,
  }) => ExpressiveToggleButtonColors(
    container: container ?? this.container,
    content: content ?? this.content,
    checkedContainer: checkedContainer ?? this.checkedContainer,
    checkedContent: checkedContent ?? this.checkedContent,
  );

  @override
  bool operator ==(Object other) =>
      other is ExpressiveToggleButtonColors &&
      other.container == container &&
      other.content == content &&
      other.checkedContainer == checkedContainer &&
      other.checkedContent == checkedContent;

  @override
  int get hashCode =>
      Object.hash(container, content, checkedContainer, checkedContent);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('container', container, defaultValue: null))
      ..add(ColorProperty('content', content, defaultValue: null))
      ..add(
        ColorProperty('checkedContainer', checkedContainer, defaultValue: null),
      )
      ..add(
        ColorProperty('checkedContent', checkedContent, defaultValue: null),
      );
  }
}

/// A button with a label and an optional icon.
///
/// Use one of its kinds: [ExpressiveFilledButton],
/// [ExpressiveFilledButton.tonal], [ExpressiveOutlinedButton],
/// [ExpressiveElevatedButton] or [ExpressiveTextButton]. Use one filled button
/// for the main action on a page.
///
/// ```dart
/// ExpressiveFilledButton(onPressed: save, child: const Text('Save'));
/// ExpressiveFilledButton.tonal(
///   size: ExpressiveButtonSize.large,
///   onPressed: share,
///   child: const Text('Share'),
/// );
/// ```
abstract class ExpressiveButton extends StatelessWidget {
  const ExpressiveButton._({
    required this.child,
    required this.kind,
    this.onPressed,
    this.style,
    this.busy = false,
    this.size = ExpressiveButtonSize.small,
    this.shape = ExpressiveButtonShape.round,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.expand = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(
         icon == null || leading == null,
         'a button leads with an icon or a leading widget, not both',
       );

  /// The kind.
  final ExpressiveButtonKind kind;

  /// The label. A text can take two lines.
  final Widget child;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Whether its action is going on. It then shows a loading indicator and
  /// can't be pressed.
  final bool busy;

  /// Its style, over the theme's for its kind.
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The size.
  final ExpressiveButtonSize size;

  /// The corners.
  final ExpressiveButtonShape shape;

  /// An icon before the label.
  final Widget? icon;

  /// Another widget before the label, in place of [icon].
  final Widget? leading;

  /// An icon after the label.
  final Widget? trailingIcon;

  /// Whether it fills the available width.
  final bool expand;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final enabled = onPressed != null;
    // Every style takes its size's padding: Expressive's button is Compose's
    // `shapes` overload (it morphs on press), whose default content padding
    // is `ButtonDefaults.contentPaddingFor(MinHeight)` for the text button
    // too — not the shape-less `TextButton`'s `TextButtonContentPadding`.
    final metrics = _ButtonMetrics.of(size);
    final kindTheme = _kindTheme(
      theme,
      kind,
    ).layeredUnder(_GroupSlot.styleOf(context));
    final paint = _buttonPaint(
      theme.colors,
      kind,
      enabled: enabled || busy,
    ).themed(kindTheme, expressiveComponentStates(enabled: enabled || busy));
    final rest = switch (shape) {
      ExpressiveButtonShape.round => metrics.roundShape,
      ExpressiveButtonShape.square => metrics.squareShape,
    };
    final button = ExpressivePressable(
      style: style,
      componentStyle: kindTheme,
      shapes: ExpressivePressShapes(
        shape: theme.shapes.of(rest),
        pressed: theme.shapes.of(metrics.pressedShape),
      ),
      motion: ExpressiveButtonBehavior.pressMotion,
      color: paint.container,
      contentColor: paint.content,
      side: paint.side,
      elevation: paint.elevation,
      onPressed: onPressed,
      busy: busy,
      onPressedChanged: ExpressiveButtonGroup.pressedHandlerOf(context),
      semanticLabel: busy
          ? [
              ?(semanticLabel ?? expressiveChildText(child)),
              ExpressiveLocalizations.of(context).loading,
            ].join(', ')
          : semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      // A [semanticLabel] is said instead of the visible words, not as well.
      child: ExcludeSemantics(
        excluding: semanticLabel != null,
        child: _busy(
          busy,
          metrics.iconSize,
          paint.content,
          _ButtonContent(
            metrics: metrics,
            minWidth: ExpressiveButtonBehavior.minWidth,
            expand: expand,
            textStyle: theme.type
                .of(metrics.textStyle)
                .copyWith(color: paint.content),
            label: child,
            leading: icon != null ? expressiveIconChild(icon!) : leading,
            trailing: trailingIcon == null
                ? null
                : expressiveIconChild(trailingIcon!),
          ),
        ),
      ),
    );
    return button;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ExpressiveButtonKind>('kind', kind))
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveButtonSize.small,
        ),
      )
      ..add(
        EnumProperty<ExpressiveButtonShape>(
          'shape',
          shape,
          defaultValue: ExpressiveButtonShape.round,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'trailingIcon',
          trailingIcon,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A filled button, for the most important action.
///
/// [ExpressiveFilledButton.tonal] is for an important action beside it.
class ExpressiveFilledButton extends ExpressiveButton {
  /// A filled button with [child] as its label.
  const ExpressiveFilledButton({
    required super.child,
    super.onPressed,
    super.style,
    super.busy = false,
    super.size = ExpressiveButtonSize.small,
    super.shape = ExpressiveButtonShape.round,
    super.icon,
    super.leading,
    super.trailingIcon,
    super.expand = false,
    super.semanticLabel,
    super.focusNode,
    super.autofocus = false,
    super.key,
  }) : super._(kind: ExpressiveButtonKind.filled);

  /// A tonal button with [child] as its label.
  const ExpressiveFilledButton.tonal({
    required super.child,
    super.onPressed,
    super.style,
    super.busy = false,
    super.size = ExpressiveButtonSize.small,
    super.shape = ExpressiveButtonShape.round,
    super.icon,
    super.leading,
    super.trailingIcon,
    super.expand = false,
    super.semanticLabel,
    super.focusNode,
    super.autofocus = false,
    super.key,
  }) : super._(kind: ExpressiveButtonKind.tonal);

  /// A style with these colours for an enabled button, such as red for deleting
  /// something.
  ///
  /// A disabled button keeps its usual colours.
  ///
  /// ```dart
  /// final c = context.expressiveTheme.colors;
  /// ExpressiveFilledButton(
  ///   style: ExpressiveFilledButton.styleFrom(
  ///     backgroundColor: c.error,
  ///     foregroundColor: c.onError,
  ///   ),
  ///   onPressed: delete,
  ///   child: const Text('Delete'),
  /// );
  /// ```
  static ExpressiveComponentThemeData styleFrom({
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    WidgetStateProperty<Color?>? enabled(Color? color) => color == null
        ? null
        : WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? null : color,
          );
    return ExpressiveComponentThemeData(
      backgroundColor: enabled(backgroundColor),
      foregroundColor: enabled(foregroundColor),
    );
  }
}

/// A button with a border, for other actions beside the main one.
class ExpressiveOutlinedButton extends ExpressiveButton {
  /// An outlined button with [child] as its label.
  const ExpressiveOutlinedButton({
    required super.child,
    super.onPressed,
    super.style,
    super.busy = false,
    super.size = ExpressiveButtonSize.small,
    super.shape = ExpressiveButtonShape.round,
    super.icon,
    super.leading,
    super.trailingIcon,
    super.expand = false,
    super.semanticLabel,
    super.focusNode,
    super.autofocus = false,
    super.key,
  }) : super._(kind: ExpressiveButtonKind.outlined);
}

/// A button with a shadow, for a busy background.
class ExpressiveElevatedButton extends ExpressiveButton {
  /// An elevated button with [child] as its label.
  const ExpressiveElevatedButton({
    required super.child,
    super.onPressed,
    super.style,
    super.busy = false,
    super.size = ExpressiveButtonSize.small,
    super.shape = ExpressiveButtonShape.round,
    super.icon,
    super.leading,
    super.trailingIcon,
    super.expand = false,
    super.semanticLabel,
    super.focusNode,
    super.autofocus = false,
    super.key,
  }) : super._(kind: ExpressiveButtonKind.elevated);
}

/// A button that is only a label, for the least important actions.
class ExpressiveTextButton extends ExpressiveButton {
  /// A text button with [child] as its label.
  const ExpressiveTextButton({
    required super.child,
    super.onPressed,
    super.style,
    super.busy = false,
    super.size = ExpressiveButtonSize.small,
    super.shape = ExpressiveButtonShape.round,
    super.icon,
    super.leading,
    super.trailingIcon,
    super.expand = false,
    super.semanticLabel,
    super.focusNode,
    super.autofocus = false,
    super.key,
  }) : super._(kind: ExpressiveButtonKind.text);
}

/// [content], or a loading indicator in its place while [busy].
Widget _busy(bool busy, double dimension, Color color, Widget content) => !busy
    ? content
    : Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Visibility.maintain(visible: false, child: content),
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: dimension,
              child: FittedBox(child: ExpressiveLoadingIndicator(color: color)),
            ),
          ),
        ],
      );

/// A button that is on or off. Its shape and colours change with it.
class ExpressiveToggleButton extends StatelessWidget {
  /// A toggle button with [label].
  const ExpressiveToggleButton({
    required this.value,
    required this.onChanged,
    required this.label,
    this.kind = ExpressiveToggleButtonKind.filled,
    this.style,
    this.size = ExpressiveButtonSize.small,
    this.shape = ExpressiveButtonShape.round,
    this.icon,
    this.colors,
    this.shapes,
    this.expand = false,
    this.semanticLabel,
    this.focusNode,
    super.key,
  }) : _role = ExpressivePressRole.toggle,
       _inSegments = false,
       _focusTarget = null,
       _outer = ExpressiveOuterCorners.all;

  const ExpressiveToggleButton._segment({
    required this.value,
    required this.onChanged,
    required this.label,
    required this.kind,
    required this.style,
    required this.size,
    required this.icon,
    required this.shapes,
    required this._role,
    this._focusTarget,
    required this._outer,
  }) : focusNode = null,
       shape = ExpressiveButtonShape.round,
       colors = null,
       expand = false,
       semanticLabel = null,
       _inSegments = true;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The label. If it isn't a text, give it a [semanticLabel].
  final Widget label;

  /// The kind.
  final ExpressiveToggleButtonKind kind;

  /// Its style, over [ExpressiveThemeData.buttonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The size.
  final ExpressiveButtonSize size;

  /// The corners while off. While on, it has the other ones.
  final ExpressiveButtonShape shape;

  /// An icon before the label.
  final Widget? icon;

  /// The colours, in place of those of its kind.
  final ExpressiveToggleButtonColors? colors;

  /// The shapes, in place of those of its size.
  final ExpressivePressShapes? shapes;

  /// Whether it fills the available width.
  final bool expand;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  final ExpressivePressRole _role;

  // A segment of a single-choice group: the group's radio, which takes the
  // focus over the segment ([ExpressivePressable.focusTarget]).
  final Widget? _focusTarget;

  /// Whether it is in a segmented button, which has a theme of its own.
  final bool _inSegments;

  // The corners a style's `corners` reach: a segment's outer ones.
  final ExpressiveOuterCorners _outer;

  /// The style from the theme.
  ExpressiveComponentThemeData _toggleTheme(BuildContext context) {
    final theme = context.expressiveTheme;
    return (_inSegments ? theme.segmentedButtonTheme : theme.buttonTheme)
        .layeredUnder(_GroupSlot.styleOf(context));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final enabled = onChanged != null;
    final metrics = _ButtonMetrics.of(size);
    final styled =
        _togglePaint(
          theme.colors,
          kind,
          enabled: enabled,
          checked: value,
        ).themed(
          _toggleTheme(context),
          expressiveComponentStates(enabled: enabled, selected: value),
        );
    final colors = this.colors;
    final paint = colors == null || !enabled
        ? styled
        : _Paint(
            container:
                (value ? colors.checkedContainer : colors.container) ??
                styled.container,
            content:
                (value ? colors.checkedContent : colors.content) ??
                styled.content,
            side: styled.side,
            elevation: styled.elevation,
          );
    final shapes =
        this.shapes ??
        ExpressivePressShapes(
          shape: theme.shapes.of(switch (shape) {
            ExpressiveButtonShape.round => metrics.roundShape,
            ExpressiveButtonShape.square => metrics.squareShape,
          }),
          pressed: theme.shapes.of(metrics.pressedShape),
          selected: theme.shapes.of(switch (shape) {
            ExpressiveButtonShape.round => metrics.checkedFromRound,
            ExpressiveButtonShape.square => metrics.checkedFromSquare,
          }),
        );
    final content = _ButtonContent(
      metrics: metrics,
      minWidth: 0,
      expand: expand,
      textStyle: theme.type
          .of(metrics.textStyle)
          .copyWith(color: paint.content),
      label: label,
      leading: icon == null
          ? null
          : expressiveIconChild(icon!, selected: value),
    );
    final onPressed = enabled ? () => onChanged!(!value) : null;
    final groupHandler = ExpressiveButtonGroup.pressedHandlerOf(context);
    // The outline springs its width on a spatial spring and its colour on
    // an effects spring (ToggleButton.kt animateBorderStrokeAsState).
    final button = ExpressiveSpringValue(
      value: paint.side.width,
      motion: ExpressiveToggleButtonBehavior.borderWidthMotion,
      builder: (context, width, _) => ExpressiveSpringColor(
        value: paint.side.color,
        motion: ExpressiveToggleButtonBehavior.borderColorMotion,
        builder: (context, color, _) => ExpressivePressable(
          style: style,
          componentStyle: _toggleTheme(context).layeredUnder(
            colors == null || !enabled
                ? null
                : ExpressiveComponentThemeData(
                    backgroundColor: WidgetStatePropertyAll(
                      value ? colors.checkedContainer : colors.container,
                    ),
                    foregroundColor: WidgetStatePropertyAll(
                      value ? colors.checkedContent : colors.content,
                    ),
                  ),
          ),
          shapes: shapes,
          outerCorners: _outer,
          motion: ExpressiveToggleButtonBehavior.shapeMotion,
          color: paint.container,
          contentColor: paint.content,
          side: width <= 0
              ? BorderSide.none
              : BorderSide(color: color, width: width),
          elevation: paint.elevation,
          selected: value,
          role: _role,
          onPressed: onPressed,
          onPressedChanged: groupHandler,
          semanticLabel: semanticLabel,
          focusNode: focusNode,
          focusTarget: _focusTarget,
          // A segment stands 2dp from the next, which would paint over a
          // ring outside it: the ring stands inside, as the toggle group's.
          focusInward: _inSegments,
          child: content,
        ),
      ),
    );
    return button;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        EnumProperty<ExpressiveToggleButtonKind>(
          'kind',
          kind,
          defaultValue: ExpressiveToggleButtonKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveButtonSize.small,
        ),
      )
      ..add(
        EnumProperty<ExpressiveButtonShape>(
          'shape',
          shape,
          defaultValue: ExpressiveButtonShape.round,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveToggleButtonColors?>(
          'colors',
          colors,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressivePressShapes?>(
          'shapes',
          shapes,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// Buttons in a row. A pressed button gets wider, and the ones beside it
/// narrower.
///
/// Buttons, toggle buttons and icon buttons do this by themselves. For a
/// control of your own, pass [pressedHandlerOf] as its `onPressedChanged`.
class ExpressiveButtonGroup extends StatefulWidget {
  /// A group of [children].
  const ExpressiveButtonGroup({
    required this.children,
    this.size = ExpressiveButtonSize.small,
    this.expand = false,
    this.weights,
    this.expandedRatio = ExpressiveButtonGroupBehavior.expandedRatio,
    this.style,
    super.key,
  }) : _spacing = null,
       assert(weights == null || weights.length == children.length);

  const ExpressiveButtonGroup._connected({
    required this.children,
    required this.size,
    required this.expand,
    required double this._spacing,
  }) : weights = null,
       style = null,
       expandedRatio = ExpressiveButtonGroupBehavior.expandedRatio;

  /// The buttons, in order.
  final List<Widget> children;

  /// The size of the buttons, which decides the space between them. It doesn't
  /// change the buttons.
  final ExpressiveButtonSize size;

  /// Whether the buttons share the available width equally.
  final bool expand;

  /// The part of the width for each button; 0 for one that keeps its own width.
  /// It comes before [expand].
  final List<double>? weights;

  /// How much wider a pressed button gets, as a part of its width.
  final double expandedRatio;

  final double? _spacing;

  /// A style for the buttons, below each button's own and over
  /// [ExpressiveThemeData.buttonGroupTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// What a control in the group calls when a press starts and ends; null
  /// outside a group.
  static ValueChanged<bool>? pressedHandlerOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_GroupSlot>()?.onPressedChanged;

  @override
  State<ExpressiveButtonGroup> createState() => _ExpressiveButtonGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ExpressiveButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveButtonSize.small,
        ),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(IterableProperty<double>('weights', weights, defaultValue: null))
      ..add(
        DoubleProperty(
          'expandedRatio',
          expandedRatio,
          defaultValue: ExpressiveButtonGroupBehavior.expandedRatio,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveButtonGroupState extends State<ExpressiveButtonGroup>
    with TickerProviderStateMixin {
  final List<AnimationController> _press = <AnimationController>[];
  final List<VoidCallback?> _pendingRelease = <VoidCallback?>[];

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ExpressiveButtonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    while (_press.length < widget.children.length) {
      _press.add(AnimationController.unbounded(vsync: this));
      _pendingRelease.add(null);
    }
    while (_press.length > widget.children.length) {
      _press.removeLast().dispose();
      _pendingRelease.removeLast();
    }
  }

  /// Whether the group is still on the page.
  bool _active = true;

  @override
  void activate() {
    super.activate();
    _active = true;
  }

  @override
  void deactivate() {
    _active = false;
    super.deactivate();
  }

  @override
  void dispose() {
    for (final controller in _press) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Starts the change of width on a press, and ends it on a release.
  void _pressedChanged(int index, bool pressed) {
    if (!mounted || !_active || index >= _press.length) return;
    final controller = _press[index];
    final spring = ExpressiveMotion.of(context)
        .spring(ExpressiveButtonGroupBehavior.motion);
    final pending = _pendingRelease[index];
    if (pending != null) {
      controller.removeListener(pending);
      _pendingRelease[index] = null;
    }
    if (pressed) {
      controller.springTo(1, spring);
      return;
    }
    if (controller.value > ExpressiveButtonGroupBehavior.releaseThreshold ||
        !controller.isAnimating) {
      controller.springTo(0, spring);
      return;
    }
    void wait() {
      if (controller.value > ExpressiveButtonGroupBehavior.releaseThreshold) {
        controller.removeListener(wait);
        _pendingRelease[index] = null;
        controller.springTo(0, spring);
      }
    }

    _pendingRelease[index] = wait;
    controller.addListener(wait);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.children.length;
    final theme = context.expressiveTheme.buttonGroupTheme;
    final style = widget.style == null && theme.isEmpty
        ? null
        : theme.layeredUnder(widget.style);
    final weights =
        widget.weights ?? List<double>.filled(count, widget.expand ? 1 : 0);
    final group = _GroupLayout(
      spacing: widget._spacing ?? _groupSpacing(widget.size),
      weights: weights,
      progress: List<Animation<double>>.of(_press),
      expandedRatio: widget.expandedRatio,
      textDirection: Directionality.of(context),
      children: <Widget>[
        for (var i = 0; i < count; i++)
          _GroupSlot(
            onPressedChanged: (pressed) => _pressedChanged(i, pressed),
            style: style,
            child: widget.children[i],
          ),
      ],
    );
    return group;
  }
}

double _groupSpacing(ExpressiveButtonSize size) => switch (size) {
  ExpressiveButtonSize.extraSmall =>
    ExpressiveButtonGroupXSmallTokens.betweenSpace,
  ExpressiveButtonSize.small => ExpressiveButtonGroupSmallTokens.betweenSpace,
  ExpressiveButtonSize.medium => ExpressiveButtonGroupMediumTokens.betweenSpace,
  ExpressiveButtonSize.large => ExpressiveButtonGroupLargeTokens.betweenSpace,
  ExpressiveButtonSize.extraLarge =>
    ExpressiveButtonGroupXLargeTokens.betweenSpace,
};

class _GroupSlot extends InheritedWidget {
  const _GroupSlot({
    required this.onPressedChanged,
    required this.style,
    required super.child,
  });

  final ValueChanged<bool> onPressedChanged;

  /// The style for the buttons in the group, or null.
  final ExpressiveComponentThemeData? style;

  /// The style of the group around [context], or null.
  static ExpressiveComponentThemeData? styleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupSlot>()?.style;

  @override
  bool updateShouldNotify(_GroupSlot oldWidget) => style != oldWidget.style;
}

/// One option of an [ExpressiveSegmentedButton].
@immutable
class ExpressiveButtonSegment<T> {
  /// An option of [value] with [label].
  const ExpressiveButtonSegment(
    this.value,
    this.label, {
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be selected.
  final bool enabled;
}

/// One choice of two to five options, side by side.
///
/// For several choices use an [ExpressiveMultiChoiceSegmentedButton].
///
/// ```dart
/// ExpressiveSegmentedButton<int>(segments: [const ExpressiveButtonSegment(0, Text('Day')), const ExpressiveButtonSegment(1, Text('Week'))], value: range, onChanged: setRange)
/// ```
class ExpressiveSegmentedButton<T> extends StatelessWidget {
  /// A choice from [segments].
  const ExpressiveSegmentedButton({
    required this.segments,
    required this.value,
    required this.onChanged,
    this.kind = ExpressiveToggleButtonKind.filled,
    this.style,
    this.size = ExpressiveButtonSize.small,
    this.expand,
    super.key,
  });

  /// The options, in order.
  final List<ExpressiveButtonSegment<T>> segments;

  /// The value of the chosen option; null for none.
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The kind of its buttons.
  final ExpressiveToggleButtonKind kind;

  /// Its style, over [ExpressiveThemeData.segmentedButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The size.
  final ExpressiveButtonSize size;

  /// Whether it fills the available width; null does so in a window under 600
  /// wide.
  final bool? expand;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return _ConnectedSegments<T>(
      segments: segments,
      isSelected: (segment) => segment == value,
      onToggle: onChanged == null
          ? null
          : (segment) {
              if (segment != value) onChanged(segment);
            },
      role: ExpressivePressRole.radio,
      radioValue: value,
      kind: kind,
      style: style,
      size: size,
      expand: expand,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveButtonSegment<T>>('segments', segments))
      ..add(DiagnosticsProperty<T?>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(
        EnumProperty<ExpressiveToggleButtonKind>(
          'kind',
          kind,
          defaultValue: ExpressiveToggleButtonKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveButtonSize.small,
        ),
      )
      ..add(DiagnosticsProperty<bool?>('expand', expand, defaultValue: null));
  }
}

/// Several choices from two to five options, side by side.
///
/// For one choice use an [ExpressiveSegmentedButton].
///
/// ```dart
/// ExpressiveMultiChoiceSegmentedButton<String>(segments: [const ExpressiveButtonSegment('wifi', Text('Wi-Fi')), const ExpressiveButtonSegment('pool', Text('Pool'))], value: amenities, onChanged: setAmenities)
/// ```
class ExpressiveMultiChoiceSegmentedButton<T> extends StatelessWidget {
  /// Choices from [segments].
  const ExpressiveMultiChoiceSegmentedButton({
    required this.segments,
    required this.value,
    required this.onChanged,
    this.emptySelectionAllowed = false,
    this.kind = ExpressiveToggleButtonKind.filled,
    this.style,
    this.size = ExpressiveButtonSize.small,
    this.expand,
    super.key,
  });

  /// The options, in order.
  final List<ExpressiveButtonSegment<T>> segments;

  /// The values of the chosen options.
  final Set<T> value;

  /// Called with the new values; null disables it.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether the last chosen option can be taken away.
  final bool emptySelectionAllowed;

  /// The kind of its buttons.
  final ExpressiveToggleButtonKind kind;

  /// Its style, over [ExpressiveThemeData.segmentedButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The size.
  final ExpressiveButtonSize size;

  /// Whether it fills the available width; null does so in a window under 600
  /// wide.
  final bool? expand;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return _ConnectedSegments<T>(
      segments: segments,
      isSelected: value.contains,
      onToggle: onChanged == null
          ? null
          : (segment) {
              final next = Set<T>.of(value);
              if (!next.remove(segment)) {
                next.add(segment);
              } else if (next.isEmpty && !emptySelectionAllowed) {
                return;
              }
              onChanged(next);
            },
      role: ExpressivePressRole.toggle,
      kind: kind,
      style: style,
      size: size,
      expand: expand,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveButtonSegment<T>>('segments', segments))
      ..add(IterableProperty<T>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has('onChanged', onChanged),
      )
      ..add(
        FlagProperty(
          'emptySelectionAllowed',
          value: emptySelectionAllowed,
          ifTrue: 'emptySelectionAllowed',
        ),
      )
      ..add(
        EnumProperty<ExpressiveToggleButtonKind>(
          'kind',
          kind,
          defaultValue: ExpressiveToggleButtonKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveButtonSize.small,
        ),
      )
      ..add(DiagnosticsProperty<bool?>('expand', expand, defaultValue: null));
  }
}

/// The row of buttons in both segmented buttons.
class _ConnectedSegments<T> extends StatelessWidget {
  const _ConnectedSegments({
    required this.segments,
    required this.isSelected,
    required this.onToggle,
    required this.role,
    this.radioValue,
    required this.kind,
    required this.style,
    required this.size,
    required this.expand,
  });

  final List<ExpressiveButtonSegment<T>> segments;
  final bool Function(T value) isSelected;
  final ValueChanged<T>? onToggle;
  final ExpressivePressRole role;
  final T? radioValue;
  final ExpressiveToggleButtonKind kind;

  /// Its style, over the theme's.
  final ExpressiveComponentThemeData? style;
  final ExpressiveButtonSize size;
  final bool? expand;

  @override
  Widget build(BuildContext context) {
    assert(segments.isNotEmpty, 'a segmented button has segments');
    final fill =
        expand ??
        MediaQuery.widthOf(context) <
            ExpressiveChromeMetrics.railMinWindowWidth;
    final connected = _ConnectedMetrics.of(size);
    final count = segments.length;
    final onToggle = this.onToggle;
    Widget layout(BuildContext context, List<Widget> items) {
      final group = ExpressiveButtonGroup._connected(
        size: size,
        expand: fill,
        spacing: connected.between,
        children: items,
      );
      // At its segments' own widths it stands at its column's start, its
      // box no wider than they are (and its own height where offered more).
      return fill
          ? group
          : Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: group,
            );
    }

    Widget segment(
      int index,
      VoidCallback? activate, {
      Widget? focusTarget,
      bool? chosen,
    }) {
      final option = segments[index];
      final selected = chosen ?? isSelected(option.value);
      final radio = role == ExpressivePressRole.radio;
      final button = ExpressiveToggleButton._segment(
        value: selected,
        onChanged: activate == null ? null : (_) => activate(),
        label: option.label,
        icon: option.icon,
        kind: kind,
        style: style,
        size: size,
        shapes: connected.shapes(first: index == 0, last: index == count - 1),
        outer: ExpressiveOuterCorners.inRow(index, count),
        role: radio ? ExpressivePressRole.radio : ExpressivePressRole.none,
        focusTarget: focusTarget,
      );
      return radio
          ? button
          : MergeSemantics(
              // A segment of a group that takes many choices is a toggle
              // button: a button that is selected or not, as a segment of
              // Flutter's multi-select SegmentedButton is.
              child: Semantics(button: true, selected: selected, child: button),
            );
    }

    if (role == ExpressivePressRole.radio) {
      // Flutter's radio group, each segment one of its radios: one Tab stop,
      // the arrows moving and choosing, with ui_core's keyboard fix inside
      // (the Tab stop when the chosen segment is off, Left and Right right
      // to left) until Flutter's own fixes do.
      return RadioGroup<T>(
        groupValue: radioValue,
        onChanged: (choice) {
          if (choice != null) onToggle?.call(choice);
        },
        child: RawRadioGroupTraversal<T>(
          child: layout(context, [
            for (var index = 0; index < count; index++)
              ExpressiveGroupRadio<T>(
                key: ObjectKey(segments[index].value),
                value: segments[index].value,
                enabled: onToggle != null && segments[index].enabled,
                control: (context, target, chosen) => segment(
                  index,
                  onToggle == null || !segments[index].enabled
                      ? null
                      : () => onToggle(segments[index].value),
                  focusTarget: target,
                  chosen: chosen,
                ),
              ),
          ]),
        ),
      );
    }
    return layout(context, [
      for (var index = 0; index < count; index++)
        segment(
          index,
          onToggle == null || !segments[index].enabled
              ? null
              : () => onToggle(segments[index].value),
        ),
    ]);
  }
}

/// A text that opens another page or a website.
///
/// In a sentence, use [ExpressiveLink.span].
class ExpressiveLink extends StatelessWidget {
  /// A link with [text].
  const ExpressiveLink(
    this.text, {
    required this.onPressed,
    this.style,
    this.semanticLabel,
    super.key,
    this.focusNode,
    this.autofocus = false,
  }) : _inline = false;

  const ExpressiveLink._inline(
    this.text, {
    required this.onPressed,
    this.style,
    this.semanticLabel,
  }) : focusNode = null,
       autofocus = false,
       _inline = true;

  /// A link in a sentence, for a `Text.rich`.
  static InlineSpan span(
    String text, {
    required VoidCallback? onPressed,
    TextStyle? style,
    String? semanticLabel,
  }) => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: ExpressiveLink._inline(
      Text(text),
      onPressed: onPressed,
      style: style,
      semanticLabel: semanticLabel,
    ),
  );

  /// The text.
  final Widget text;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The style of the text, over that of the text around it.
  final TextStyle? style;

  /// The name for a screen reader; the text when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it is in a sentence, where it has no larger tap target.
  final bool _inline;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final color = onPressed == null
        ? _alpha(
            colors,
            ExpressiveTextButtonTokens.disabledLabelColor,
            ExpressiveTextButtonTokens.disabledLabelOpacity,
          )
        : colors.role(ExpressiveButtonBehavior.textButtonContentColor);
    final textStyle = DefaultTextStyle.of(context).style
        .merge(style)
        .copyWith(
          color: color,
          decoration: TextDecoration.underline,
          decorationColor: color,
        );
    return ExpressivePressable(
      focusNode: focusNode,
      autofocus: autofocus,
      shapes: ExpressivePressShapes.all(theme.shapes.extraSmall),
      motion: ExpressiveButtonBehavior.pressMotion,
      color: _transparent,
      contentColor: color,
      role: ExpressivePressRole.link,
      minimumInteractiveSize: !_inline,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      child: expressiveTextChild(text, style: textStyle),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<TextStyle?>('style', style, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// ---------------------------------------------------------------------------
// Metrics and paint.

/// No colour.
const Color _transparent = expressiveTransparent;

/// The sizes in a button of one height.
@immutable
class _ButtonMetrics {
  const _ButtonMetrics({
    required this.height,
    required this.start,
    required this.end,
    required this.top,
    required this.bottom,
    required this.iconSize,
    required this.iconSpacing,
    required this.textStyle,
    required this.roundShape,
    required this.squareShape,
    required this.pressedShape,
    required this.checkedFromRound,
    required this.checkedFromSquare,
  });

  static _ButtonMetrics of(ExpressiveButtonSize size) => switch (size) {
    ExpressiveButtonSize.extraSmall => _xs,
    ExpressiveButtonSize.small => _s,
    ExpressiveButtonSize.medium => _m,
    ExpressiveButtonSize.large => _l,
    ExpressiveButtonSize.extraLarge => _xl,
  };

  // ExtraSmallContentPadding (hard-coded in Compose beside a TODO).
  static const _ButtonMetrics _xs = _ButtonMetrics(
    height: ExpressiveButtonXSmallTokens.containerHeight,
    start: ExpressiveButtonBehavior.extraSmallContentPaddingStart,
    end: ExpressiveButtonBehavior.extraSmallContentPaddingEnd,
    top: ExpressiveButtonBehavior.extraSmallContentPaddingTop,
    bottom: ExpressiveButtonBehavior.extraSmallContentPaddingBottom,
    iconSize: ExpressiveButtonXSmallTokens.iconSize,
    iconSpacing: ExpressiveButtonBehavior.extraSmallIconSpacing,
    textStyle: ExpressiveTypeKey.labelLarge,
    roundShape: ExpressiveButtonXSmallTokens.containerShapeRound,
    squareShape: ExpressiveButtonXSmallTokens.containerShapeSquare,
    pressedShape: ExpressiveButtonXSmallTokens.pressedContainerShape,
    checkedFromRound: ExpressiveButtonXSmallTokens.selectedContainerShapeSquare,
    checkedFromSquare: ExpressiveButtonXSmallTokens.selectedContainerShapeRound,
  );

  // getSmallContentPadding on a touch screen.
  static const _ButtonMetrics _s = _ButtonMetrics(
    height: ExpressiveButtonSmallTokens.containerHeight,
    start: ExpressiveButtonSmallTokens.leadingSpace,
    end: ExpressiveButtonSmallTokens.trailingSpace,
    top: ExpressiveButtonBehavior.smallVerticalPadding,
    bottom: ExpressiveButtonBehavior.smallVerticalPadding,
    iconSize: ExpressiveButtonSmallTokens.iconSize,
    iconSpacing: ExpressiveButtonSmallTokens.iconLabelSpace,
    textStyle: ExpressiveTypeKey.labelLarge,
    roundShape: ExpressiveButtonSmallTokens.containerShapeRound,
    squareShape: ExpressiveButtonSmallTokens.containerShapeSquare,
    pressedShape: ExpressiveButtonSmallTokens.pressedContainerShape,
    checkedFromRound: ExpressiveToggleButtonBehavior.checkedShape,
    checkedFromSquare: ExpressiveButtonSmallTokens.selectedContainerShapeRound,
  );

  static const _ButtonMetrics _m = _ButtonMetrics(
    height: ExpressiveButtonMediumTokens.containerHeight,
    start: ExpressiveButtonMediumTokens.leadingSpace,
    end: ExpressiveButtonMediumTokens.trailingSpace,
    top: ExpressiveButtonBehavior.mediumVerticalPadding,
    bottom: ExpressiveButtonBehavior.mediumVerticalPadding,
    iconSize: ExpressiveButtonMediumTokens.iconSize,
    iconSpacing: ExpressiveButtonMediumTokens.iconLabelSpace,
    textStyle: ExpressiveTypeKey.titleMedium,
    roundShape: ExpressiveButtonMediumTokens.containerShapeRound,
    squareShape: ExpressiveButtonMediumTokens.containerShapeSquare,
    pressedShape: ExpressiveButtonMediumTokens.pressedContainerShape,
    checkedFromRound: ExpressiveButtonMediumTokens.selectedContainerShapeSquare,
    checkedFromSquare: ExpressiveButtonMediumTokens.selectedContainerShapeRound,
  );

  static const _ButtonMetrics _l = _ButtonMetrics(
    height: ExpressiveButtonLargeTokens.containerHeight,
    start: ExpressiveButtonLargeTokens.leadingSpace,
    end: ExpressiveButtonLargeTokens.trailingSpace,
    top: ExpressiveButtonBehavior.largeVerticalPadding,
    bottom: ExpressiveButtonBehavior.largeVerticalPadding,
    iconSize: ExpressiveButtonLargeTokens.iconSize,
    iconSpacing: ExpressiveButtonLargeTokens.iconLabelSpace,
    textStyle: ExpressiveTypeKey.headlineSmall,
    roundShape: ExpressiveButtonLargeTokens.containerShapeRound,
    squareShape: ExpressiveButtonLargeTokens.containerShapeSquare,
    pressedShape: ExpressiveButtonLargeTokens.pressedContainerShape,
    checkedFromRound: ExpressiveButtonLargeTokens.selectedContainerShapeSquare,
    checkedFromSquare: ExpressiveButtonLargeTokens.selectedContainerShapeRound,
  );

  // ExtraLargeContentPadding.
  static const _ButtonMetrics _xl = _ButtonMetrics(
    height: ExpressiveButtonXLargeTokens.containerHeight,
    start: ExpressiveButtonXLargeTokens.leadingSpace,
    end: ExpressiveButtonXLargeTokens.trailingSpace,
    top: ExpressiveButtonBehavior.extraLargeVerticalPadding,
    bottom: ExpressiveButtonBehavior.extraLargeVerticalPadding,
    iconSize: ExpressiveButtonXLargeTokens.iconSize,
    iconSpacing: ExpressiveButtonXLargeTokens.iconLabelSpace,
    textStyle: ExpressiveTypeKey.headlineLarge,
    roundShape: ExpressiveButtonXLargeTokens.containerShapeRound,
    squareShape: ExpressiveButtonXLargeTokens.containerShapeSquare,
    pressedShape: ExpressiveButtonXLargeTokens.pressedContainerShape,
    checkedFromRound: ExpressiveButtonXLargeTokens.selectedContainerShapeSquare,
    checkedFromSquare: ExpressiveButtonXLargeTokens.selectedContainerShapeRound,
  );

  final double height;
  final double start;
  final double end;
  final double top;
  final double bottom;
  final double iconSize;
  final double iconSpacing;
  final ExpressiveTypeKey textStyle;
  final ExpressiveShapeKey roundShape;
  final ExpressiveShapeKey squareShape;
  final ExpressiveShapeKey pressedShape;
  final ExpressiveShapeKey checkedFromRound;
  final ExpressiveShapeKey checkedFromSquare;
}

/// The sizes in a segmented button of one height.
@immutable
class _ConnectedMetrics {
  const _ConnectedMetrics(this.between, this.inner, this.pressedInner);

  static _ConnectedMetrics of(ExpressiveButtonSize size) => switch (size) {
    ExpressiveButtonSize.extraSmall => const _ConnectedMetrics(
      ExpressiveConnectedButtonGroupXSmallTokens.betweenSpace,
      ExpressiveConnectedButtonGroupXSmallTokens.innerCornerCornerSize,
      ExpressiveConnectedButtonGroupXSmallTokens.pressedInnerCornerCornerSize,
    ),
    ExpressiveButtonSize.small => const _ConnectedMetrics(
      ExpressiveConnectedButtonGroupSmallTokens.betweenSpace,
      ExpressiveConnectedButtonGroupSmallTokens.innerCornerCornerSize,
      ExpressiveConnectedButtonGroupSmallTokens.pressedInnerCornerCornerSize,
    ),
    ExpressiveButtonSize.medium => const _ConnectedMetrics(
      ExpressiveConnectedButtonGroupMediumTokens.betweenSpace,
      ExpressiveConnectedButtonGroupMediumTokens.innerCornerCornerSize,
      ExpressiveConnectedButtonGroupMediumTokens.pressedInnerCornerCornerSize,
    ),
    ExpressiveButtonSize.large => const _ConnectedMetrics(
      ExpressiveConnectedButtonGroupLargeTokens.betweenSpace,
      ExpressiveConnectedButtonGroupLargeTokens.innerCornerCornerSize,
      ExpressiveConnectedButtonGroupLargeTokens.pressedInnerCornerCornerSize,
    ),
    ExpressiveButtonSize.extraLarge => const _ConnectedMetrics(
      ExpressiveConnectedButtonGroupXLargeTokens.betweenSpace,
      ExpressiveConnectedButtonGroupXLargeTokens.innerCornerCornerSize,
      ExpressiveConnectedButtonGroupXLargeTokens.pressedInnerCornerCornerSize,
    ),
  };

  /// Fully round.
  static const ExpressiveCornerSize _full = ExpressiveCornerSize.fraction(0.5);

  final double between;
  final double inner;
  final double pressedInner;

  /// The shapes of a button that is [first] or [last] in the row, or between
  /// others.
  ExpressivePressShapes shapes({required bool first, required bool last}) {
    ExpressiveCornerBorder at(double corner) {
      final innerSize = ExpressiveCornerSize.dp(corner);
      return ExpressiveCornerBorder(
        topStart: first ? _full : innerSize,
        bottomStart: first ? _full : innerSize,
        topEnd: last ? _full : innerSize,
        bottomEnd: last ? _full : innerSize,
      );
    }

    return ExpressivePressShapes(
      shape: at(inner),
      pressed: at(pressedInner),
      selected: const ExpressiveCornerBorder.all(_full),
    );
  }
}

/// The colours, border and shadow of a button in one state.
@immutable
class _Paint {
  const _Paint({
    required this.container,
    required this.content,
    this.side = BorderSide.none,
    this.elevation = ExpressiveStateElevation.none,
  });

  final Color container;
  final Color content;
  final BorderSide side;
  final ExpressiveStateElevation elevation;

  /// These with the style from the [theme].
  _Paint themed(ExpressiveComponentThemeData theme, Set<WidgetState> states) {
    if (theme.isEmpty) return this;
    return _Paint(
      container: ExpressiveComponentThemeData.resolve(
        theme.backgroundColor,
        states,
        container,
      ),
      content: ExpressiveComponentThemeData.resolve(
        theme.foregroundColor,
        states,
        content,
      ),
      side: side.style == BorderStyle.none || side.width <= 0
          ? side
          : side.copyWith(
              color: ExpressiveComponentThemeData.resolve(
                theme.outline,
                states,
                side.color,
              ),
            ),
      elevation: elevation,
    );
  }
}

Color _alpha(
  ExpressiveColorScheme colors,
  ExpressiveColorRole role,
  double alpha,
) => colors.role(role).withValues(alpha: alpha);

/// The border of an outlined button.
BorderSide _outline(ExpressiveColorScheme colors, {required bool enabled}) =>
    BorderSide(
      width: ExpressiveButtonSmallTokens.outlinedOutlineWidth,
      color: enabled
          ? colors.role(ExpressiveOutlinedButtonTokens.outlineColor)
          : _alpha(
              colors,
              ExpressiveOutlinedButtonTokens.outlineColor,
              ExpressiveOutlinedButtonTokens.disabledContainerOpacity,
            ),
    );

const ExpressiveStateElevation _filledElevation = ExpressiveStateElevation(
  rest: ExpressiveFilledButtonTokens.containerElevation,
  pressed: ExpressiveFilledButtonTokens.pressedContainerElevation,
  focused: ExpressiveFilledButtonTokens.focusedContainerElevation,
  hovered: ExpressiveFilledButtonTokens.hoveredContainerElevation,
  disabled: ExpressiveFilledButtonTokens.disabledContainerElevation,
);

// FilledTonalButtonDefaults: its disabled elevation is 0 in code.
const ExpressiveStateElevation _tonalElevation = ExpressiveStateElevation(
  rest: ExpressiveFilledTonalButtonTokens.containerElevation,
  pressed: ExpressiveFilledTonalButtonTokens.pressedContainerElevation,
  focused: ExpressiveFilledTonalButtonTokens.focusContainerElevation,
  hovered: ExpressiveFilledTonalButtonTokens.hoverContainerElevation,
  disabled: ExpressiveElevationLevel.level0,
);

const ExpressiveStateElevation _elevatedElevation = ExpressiveStateElevation(
  rest: ExpressiveElevatedButtonTokens.containerElevation,
  pressed: ExpressiveElevatedButtonTokens.pressedContainerElevation,
  focused: ExpressiveElevatedButtonTokens.focusedContainerElevation,
  hovered: ExpressiveElevatedButtonTokens.hoveredContainerElevation,
  disabled: ExpressiveElevatedButtonTokens.disabledContainerElevation,
);

/// The colours, border and shadow of a button.
_Paint _buttonPaint(
  ExpressiveColorScheme colors,
  ExpressiveButtonKind style, {
  required bool enabled,
}) {
  switch (style) {
    case ExpressiveButtonKind.filled:
      if (!enabled) {
        return _Paint(
          container: _alpha(
            colors,
            ExpressiveFilledButtonTokens.disabledContainerColor,
            ExpressiveFilledButtonTokens.disabledContainerOpacity,
          ),
          content: _alpha(
            colors,
            ExpressiveFilledButtonTokens.disabledLabelTextColor,
            ExpressiveFilledButtonTokens.disabledLabelTextOpacity,
          ),
          elevation: _filledElevation,
        );
      }
      return _Paint(
        container: colors.role(ExpressiveFilledButtonTokens.containerColor),
        content: colors.role(ExpressiveFilledButtonTokens.labelTextColor),
        elevation: _filledElevation,
      );
    case ExpressiveButtonKind.tonal:
      return enabled
          ? _Paint(
              container: colors.role(
                ExpressiveFilledTonalButtonTokens.containerColor,
              ),
              content: colors.role(
                ExpressiveFilledTonalButtonTokens.labelTextColor,
              ),
              elevation: _tonalElevation,
            )
          : _Paint(
              container: _alpha(
                colors,
                ExpressiveFilledTonalButtonTokens.disabledContainerColor,
                ExpressiveFilledTonalButtonTokens.disabledContainerOpacity,
              ),
              content: _alpha(
                colors,
                ExpressiveFilledTonalButtonTokens.disabledLabelTextColor,
                ExpressiveFilledTonalButtonTokens.disabledLabelTextOpacity,
              ),
              elevation: _tonalElevation,
            );
    case ExpressiveButtonKind.outlined:
      return _Paint(
        container: _transparent,
        content: enabled
            ? colors.role(ExpressiveOutlinedButtonTokens.labelTextColor)
            : _alpha(
                colors,
                ExpressiveOutlinedButtonTokens.disabledLabelTextColor,
                ExpressiveOutlinedButtonTokens.disabledLabelTextOpacity,
              ),
        side: _outline(colors, enabled: enabled),
      );
    case ExpressiveButtonKind.elevated:
      return enabled
          ? _Paint(
              container: colors.role(
                ExpressiveElevatedButtonTokens.containerColor,
              ),
              content: colors.role(
                ExpressiveElevatedButtonTokens.labelTextColor,
              ),
              elevation: _elevatedElevation,
            )
          : _Paint(
              container: _alpha(
                colors,
                ExpressiveElevatedButtonTokens.disabledContainerColor,
                ExpressiveElevatedButtonTokens.disabledContainerOpacity,
              ),
              content: _alpha(
                colors,
                ExpressiveElevatedButtonTokens.disabledLabelTextColor,
                ExpressiveElevatedButtonTokens.disabledLabelTextOpacity,
              ),
              elevation: _elevatedElevation,
            );
    case ExpressiveButtonKind.text:
      return _Paint(
        container: _transparent,
        content: enabled
            ? colors.role(ExpressiveButtonBehavior.textButtonContentColor)
            : _alpha(
                colors,
                ExpressiveTextButtonTokens.disabledLabelColor,
                ExpressiveTextButtonTokens.disabledLabelOpacity,
              ),
      );
  }
}

/// The colours, border and shadow of a toggle button.
_Paint _togglePaint(
  ExpressiveColorScheme colors,
  ExpressiveToggleButtonKind style, {
  required bool enabled,
  required bool checked,
}) {
  switch (style) {
    case ExpressiveToggleButtonKind.filled:
      if (!enabled) {
        return _Paint(
          container: _alpha(
            colors,
            ExpressiveFilledButtonTokens.disabledContainerColor,
            ExpressiveFilledButtonTokens.disabledContainerOpacity,
          ),
          content: _alpha(
            colors,
            ExpressiveFilledButtonTokens.disabledLabelTextColor,
            ExpressiveFilledButtonTokens.disabledLabelTextOpacity,
          ),
          elevation: _filledElevation,
        );
      }
      return _Paint(
        container: colors.role(
          checked
              ? ExpressiveFilledButtonTokens.selectedContainerColor
              : ExpressiveFilledButtonTokens.unselectedContainerColor,
        ),
        content: colors.role(
          checked
              ? ExpressiveFilledButtonTokens.selectedPressedLabelTextColor
              : ExpressiveFilledButtonTokens.unselectedPressedLabelTextColor,
        ),
        elevation: _filledElevation,
      );
    case ExpressiveToggleButtonKind.elevated:
      if (!enabled) {
        return _Paint(
          container: _alpha(
            colors,
            ExpressiveElevatedButtonTokens.disabledContainerColor,
            ExpressiveElevatedButtonTokens.disabledContainerOpacity,
          ),
          content: _alpha(
            colors,
            ExpressiveElevatedButtonTokens.disabledLabelTextColor,
            ExpressiveElevatedButtonTokens.disabledLabelTextOpacity,
          ),
          elevation: _elevatedElevation,
        );
      }
      return _Paint(
        container: colors.role(
          checked
              ? ExpressiveElevatedButtonTokens.selectedContainerColor
              : ExpressiveElevatedButtonTokens.unselectedContainerColor,
        ),
        content: colors.role(
          checked
              ? ExpressiveElevatedButtonTokens.selectedPressedLabelTextColor
              : ExpressiveElevatedButtonTokens.unselectedPressedLabelTextColor,
        ),
        elevation: _elevatedElevation,
      );
    case ExpressiveToggleButtonKind.tonal:
      if (!enabled) {
        return _Paint(
          container: _alpha(
            colors,
            ExpressiveTonalButtonTokens.disabledContainerColor,
            ExpressiveTonalButtonTokens.disabledContainerOpacity,
          ),
          content: _alpha(
            colors,
            ExpressiveTonalButtonTokens.disabledLabelTextColor,
            ExpressiveTonalButtonTokens.disabledLabelTextOpacity,
          ),
          elevation: _tonalElevation,
        );
      }
      return _Paint(
        container: colors.role(
          checked
              ? ExpressiveTonalButtonTokens.selectedContainerColor
              : ExpressiveTonalButtonTokens.unselectedContainerColor,
        ),
        content: colors.role(
          checked
              ? ExpressiveTonalButtonTokens.selectedLabelTextColor
              : ExpressiveTonalButtonTokens.unselectedLabelTextColor,
        ),
        elevation: _tonalElevation,
      );
    case ExpressiveToggleButtonKind.outlined:
      if (!enabled) {
        return _Paint(
          container: _alpha(
            colors,
            ExpressiveOutlinedButtonTokens.disabledOutlineColor,
            ExpressiveOutlinedButtonTokens.disabledContainerOpacity,
          ),
          content: _alpha(
            colors,
            ExpressiveOutlinedButtonTokens.disabledLabelTextColor,
            ExpressiveOutlinedButtonTokens.disabledLabelTextOpacity,
          ),
          side: checked ? BorderSide.none : _outline(colors, enabled: false),
        );
      }
      return _Paint(
        container: checked
            ? colors.role(ExpressiveOutlinedButtonTokens.selectedContainerColor)
            : _transparent,
        content: colors.role(
          checked
              ? ExpressiveOutlinedButtonTokens.selectedLabelTextColor
              : ExpressiveOutlinedButtonTokens.unselectedLabelTextColor,
        ),
        side: checked ? BorderSide.none : _outline(colors, enabled: true),
      );
  }
}

// ---------------------------------------------------------------------------
// Layout.

/// The label and the icons of a button.
class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.metrics,
    required this.minWidth,
    required this.expand,
    required this.textStyle,
    required this.label,
    this.leading,
    this.trailing,
  });

  final _ButtonMetrics metrics;
  final double minWidth;
  final bool expand;
  final TextStyle textStyle;
  final Widget label;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scope = ExpressiveStyleScope.maybeOf(context);
    final style = scope?.style;
    final states = scope?.states ?? const <WidgetState>{};
    final density = context.expressiveTheme.density;
    final minimum = style?.minimumSize?.resolve(states);
    final actualTextStyle = style?.textStyle?.resolve(states) ?? textStyle;
    final foreground = style?.foregroundColor?.resolve(states);
    final actualIconSize = style?.iconSize?.resolve(states) ?? metrics.iconSize;
    final ownPadding = EdgeInsetsDirectional.fromSTEB(
      metrics.start,
      metrics.top,
      metrics.end,
      metrics.bottom,
    ).resolve(Directionality.of(context));
    final padding =
        (style?.padding?.resolve(states) ?? density.padding(ownPadding)).add(
          scope?.inset ?? EdgeInsets.zero,
        );
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minimum?.width ?? minWidth,
        minHeight: minimum?.height ?? density.height(metrics.height),
      ),
      // In a group, a press widens one button and narrows its neighbours
      // (ButtonGroup.kt), each only down to its label on one line: a
      // narrowed button keeps its padding.
      child: Padding(
        padding: padding,
        child: IconTheme.merge(
          data: IconThemeData(
            size: actualIconSize,
            color: style?.iconColor?.resolve(states) ?? foreground,
          ),
          child: _ButtonRow(
            gap: metrics.iconSpacing,
            hasLeading: leading != null,
            textDirection: Directionality.of(context),
            children: <Widget>[
              ?leading,
              if (label is! Text)
                // A label of its own (a count that rolls, a word that swaps)
                // takes the type and colour, centred by its capitals too.
                DefaultTextStyle.merge(
                  style: actualTextStyle.copyWith(color: foreground),
                  child: expressiveCapLabel(label),
                )
              else
                expressiveCapLabel(
                  expressiveTextChild(
                    label,
                    style: actualTextStyle.copyWith(color: foreground),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    // A wrapped label is as wide as its longest line, so
                    // the icon stays beside it and the pair centres.
                    textWidthBasis: TextWidthBasis.longestLine,
                  ),
                ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
    if (expand) {
      content = SizedBox(width: double.infinity, child: content);
    }
    return ExpressiveFillProbedWidth(child: content);
  }
}

class _RowParentData extends ContainerBoxParentData<RenderBox> {}

/// The icons, with a label that takes the space between them.
class _ButtonRow extends MultiChildRenderObjectWidget {
  const _ButtonRow({
    required this.gap,
    required this.hasLeading,
    required this.textDirection,
    required super.children,
  });

  final double gap;
  final bool hasLeading;
  final TextDirection textDirection;

  @override
  _RenderButtonRow createRenderObject(BuildContext context) =>
      _RenderButtonRow(gap, hasLeading, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderButtonRow renderObject) {
    renderObject
      ..gap = gap
      ..hasLeading = hasLeading
      ..textDirection = textDirection;
  }
}

class _RenderButtonRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowParentData> {
  _RenderButtonRow(this._gap, this._hasLeading, this._textDirection);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  bool _hasLeading;
  set hasLeading(bool value) {
    if (value == _hasLeading) return;
    _hasLeading = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowParentData) {
      child.parentData = _RowParentData();
    }
  }

  RenderBox get _label => getChildrenAsList()[_hasLeading ? 1 : 0];

  Iterable<RenderBox> get _icons {
    final label = _label;
    return getChildrenAsList().where((child) => child != label);
  }

  double get _gaps => _icons.length * _gap;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _icons.fold<double>(0, (w, c) => w + c.getMaxIntrinsicWidth(height)) +
      _gaps +
      _label.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      getChildrenAsList().fold<double>(
        0,
        (w, c) => w + c.getMaxIntrinsicWidth(height),
      ) +
      _gaps;

  @override
  double computeMinIntrinsicHeight(double width) => getChildrenAsList()
      .fold<double>(0, (h, c) => math.max(h, c.getMinIntrinsicHeight(width)));

  @override
  double computeMaxIntrinsicHeight(double width) => getChildrenAsList()
      .fold<double>(0, (h, c) => math.max(h, c.getMaxIntrinsicHeight(width)));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final loose = constraints.loosen();
    var iconsWidth = 0.0;
    var height = 0.0;
    for (final icon in _icons) {
      final size = dry
          ? icon.getDryLayout(loose)
          : (icon..layout(loose, parentUsesSize: true)).size;
      iconsWidth += size.width;
      height = math.max(height, size.height);
    }
    final labelConstraints = BoxConstraints(
      maxWidth: constraints.hasBoundedWidth
          ? math.max(0, constraints.maxWidth - iconsWidth - _gaps)
          : double.infinity,
      maxHeight: loose.maxHeight,
    );
    final label = _label;
    final labelSize = dry
        ? label.getDryLayout(labelConstraints)
        : (label..layout(labelConstraints, parentUsesSize: true)).size;
    height = math.max(height, labelSize.height);
    return constraints.constrain(
      Size(iconsWidth + _gaps + labelSize.width, height),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
    final children = getChildrenAsList();
    final contentWidth =
        children.fold<double>(0, (w, c) => w + c.size.width) + _gaps;
    final ordered = _textDirection == TextDirection.ltr
        ? children
        : children.reversed.toList();
    var x = (size.width - contentWidth) / 2;
    for (final child in ordered) {
      (child.parentData! as _RowParentData).offset = Offset(
        x,
        (size.height - child.size.height) * 0.5,
      );
      x += child.size.width + _gap;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

class _GroupParentData extends ContainerBoxParentData<RenderBox> {}

/// Lays out the buttons of a group, and changes their widths on a press.
class _GroupLayout extends MultiChildRenderObjectWidget {
  const _GroupLayout({
    required this.spacing,
    required this.weights,
    required this.progress,
    required this.expandedRatio,
    required this.textDirection,
    required super.children,
  });

  final double spacing;
  final List<double> weights;
  final List<Animation<double>> progress;
  final double expandedRatio;
  final TextDirection textDirection;

  @override
  _RenderGroup createRenderObject(BuildContext context) => _RenderGroup(
    spacing: spacing,
    weights: weights,
    progress: progress,
    expandedRatio: expandedRatio,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderGroup renderObject) {
    renderObject
      ..spacing = spacing
      ..weights = weights
      ..progress = progress
      ..expandedRatio = expandedRatio
      ..textDirection = textDirection;
  }
}

class _RenderGroup extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GroupParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GroupParentData> {
  _RenderGroup({
    required this._spacing,
    required this._weights,
    required this._progress,
    required this._expandedRatio,
    required this._textDirection,
  });

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  List<double> _weights;
  set weights(List<double> value) {
    if (listEquals(value, _weights)) return;
    _weights = value;
    markNeedsLayout();
  }

  List<Animation<double>> _progress;
  set progress(List<Animation<double>> value) {
    if (listEquals(value, _progress)) return;
    if (attached) {
      for (final p in _progress) {
        p.removeListener(markNeedsLayout);
      }
      for (final p in value) {
        p.addListener(markNeedsLayout);
      }
    }
    _progress = value;
    markNeedsLayout();
  }

  double _expandedRatio;
  set expandedRatio(double value) {
    if (value == _expandedRatio) return;
    _expandedRatio = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (final p in _progress) {
      p.addListener(markNeedsLayout);
    }
  }

  @override
  void detach() {
    for (final p in _progress) {
      p.removeListener(markNeedsLayout);
    }
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GroupParentData) {
      child.parentData = _GroupParentData();
    }
  }

  double _weightOf(int index) => index < _weights.length ? _weights[index] : 0;

  double get _spacingTotal => math.max(0, childCount - 1) * _spacing;

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  /// The width in which every button has its own width.
  @override
  double computeMaxIntrinsicWidth(double height) {
    final children = getChildrenAsList();
    var fixed = 0.0;
    var totalWeight = 0.0;
    for (var i = 0; i < children.length; i++) {
      final weight = _weightOf(i);
      if (weight > 0) {
        totalWeight += weight;
      } else {
        fixed += children[i].getMaxIntrinsicWidth(height);
      }
    }
    var shared = 0.0;
    for (var i = 0; i < children.length; i++) {
      final weight = _weightOf(i);
      if (weight <= 0) continue;
      shared = math.max(
        shared,
        children[i].getMaxIntrinsicWidth(height) * totalWeight / weight,
      );
    }
    return fixed + shared + _spacingTotal;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMaxIntrinsicHeight(w));

  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final children = getChildrenAsList();
    final c = BoxConstraints(maxWidth: width);
    final widths = _baseWidths(children, c);
    final rows = _rows(widths, c);
    var height = 0.0;
    for (final row in rows) {
      height += row.fold<double>(
        0,
        (h, i) => math.max(h, heightOf(children[i], widths[i])),
      );
    }
    return height + (rows.length - 1) * _runSpacing;
  }

  /// The space between rows, when there are more than one.
  double get _runSpacing => math.max(_spacing, 8);

  /// The rows of buttons: more than one when they don't fit side by side.
  List<List<int>> _rows(List<double> widths, BoxConstraints c) {
    final all = [for (var i = 0; i < widths.length; i++) i];
    if (!c.hasBoundedWidth) return [all];
    final total = widths.fold<double>(0, (a, b) => a + b) + _spacingTotal;
    if (total <= c.maxWidth + 0.01) return [all];
    final rows = <List<int>>[];
    var row = <int>[];
    var x = 0.0;
    for (final i in all) {
      widths[i] = math.min(widths[i], c.maxWidth);
      if (row.isNotEmpty && x + _spacing + widths[i] > c.maxWidth + 0.01) {
        rows.add(row);
        row = <int>[];
        x = 0;
      }
      x += (row.isEmpty ? 0 : _spacing) + widths[i];
      row.add(i);
    }
    rows.add(row);
    // An expanded group's rows each fill the width, shared by weight.
    for (final row in rows) {
      final weight = row.fold<double>(0, (a, i) => a + _weightOf(i));
      final spare = c.maxWidth - _rowWidth(row, widths);
      if (weight <= 0 || spare <= 0) continue;
      for (final i in row) {
        widths[i] += spare * _weightOf(i) / weight;
      }
    }
    return rows;
  }

  /// The width of each button when none is pressed. When there is too little
  /// space they get narrower, but no word is cut.
  List<double> _baseWidths(List<RenderBox> children, BoxConstraints c) {
    final widths = List<double>.filled(children.length, 0);
    var fixed = 0.0;
    var totalWeight = 0.0;
    for (var i = 0; i < children.length; i++) {
      final weight = _weightOf(i);
      if (weight > 0) {
        totalWeight += weight;
      } else {
        widths[i] = children[i].getMaxIntrinsicWidth(c.maxHeight);
        fixed += widths[i];
      }
    }
    final target = c.hasBoundedWidth ? c.maxWidth : c.minWidth;
    if (totalWeight > 0) {
      final left = math.max(0, target - fixed - _spacingTotal);
      var fits = true;
      for (var i = 0; i < children.length; i++) {
        final weight = _weightOf(i);
        if (weight <= 0) continue;
        widths[i] = left * weight / totalWeight;
        if (c.hasBoundedWidth &&
            widths[i] + 0.01 < children[i].getMinIntrinsicWidth(c.maxHeight)) {
          fits = false;
        }
      }
      if (fits) return widths;
      // A share too narrow for a word of its label: every button at its own
      // width, narrowed or flowed onto rows as an unweighted group's are
      // ([_rows] fills each row by weight again).
      for (var i = 0; i < children.length; i++) {
        if (_weightOf(i) <= 0) continue;
        widths[i] = children[i].getMaxIntrinsicWidth(c.maxHeight);
        fixed += widths[i];
      }
    }
    if (c.hasBoundedWidth && fixed > 0 && fixed + _spacingTotal > c.maxWidth) {
      final room = math.max(0.0, c.maxWidth - _spacingTotal);
      final narrowest = [
        for (final child in children) child.getMinIntrinsicWidth(c.maxHeight),
      ];
      final floor = narrowest.fold<double>(0, (a, b) => a + b);
      final give = fixed - floor;
      if (floor <= room && give > 0) {
        final k = (fixed - room) / give;
        for (var i = 0; i < widths.length; i++) {
          widths[i] -= (widths[i] - math.min(narrowest[i], widths[i])) * k;
        }
      }
    }
    return widths;
  }

  /// Changes the widths for a press: the pressed button takes its width from
  /// the ones beside it.
  ///
  /// A button never gets narrower than its label.
  void _squish(List<double> widths, List<int> index, List<RenderBox> children) {
    final n = widths.length;
    if (n < 2) return;
    const limit = ExpressiveButtonGroupBehavior.compressionLimit;
    double room(int k) {
      final child = children[index[k]];
      final floor =
          expressiveSqueezeLimitOf(child) ??
          child.getMaxIntrinsicWidth(constraints.maxHeight);
      return math.max(0, widths[k] - floor);
    }

    for (var i = 0; i < n; i++) {
      final at = index[i];
      final p = at < _progress.length ? _progress[at].value : 0.0;
      if (p == 0) continue;
      // On the spring's rebound the progress passes rest and the pressed
      // button itself narrows: it too stops at its one-line width, so its
      // label never wraps as it settles.
      double growth;
      if (i > 0 && i < n - 1) {
        final target = p * math.min(_expandedRatio * widths[i] / 2, limit);
        final each = target < 0 ? math.max(target, -room(i) / 2) : target;
        final left = math.min(each, room(i - 1));
        final right = math.min(each, room(i + 1));
        widths[i - 1] -= left;
        widths[i + 1] -= right;
        growth = left + right;
      } else {
        final neighbour = i == 0 ? 1 : n - 2;
        final target = p * math.min(_expandedRatio * widths[i], limit);
        final own = target < 0 ? math.max(target, -room(i)) : target;
        growth = math.min(own, room(neighbour));
        widths[neighbour] -= growth;
      }
      widths[i] += growth;
    }
  }

  BoxConstraints _childConstraints(
    double width,
    BoxConstraints c, {
    bool oneRow = true,
  }) => BoxConstraints(
    minWidth: width,
    maxWidth: width,
    minHeight: oneRow ? c.minHeight : 0,
    maxHeight: c.maxHeight,
  );

  double _rowWidth(List<int> row, List<double> widths) =>
      row.fold<double>(0, (a, i) => a + widths[i]) +
      math.max(0, row.length - 1) * _spacing;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final children = getChildrenAsList();
    final widths = _baseWidths(children, constraints);
    final rows = _rows(widths, constraints);
    var main = 0.0;
    var height = (rows.length - 1) * _runSpacing;
    for (final row in rows) {
      main = math.max(main, _rowWidth(row, widths));
      height += row.fold<double>(
        0,
        (h, i) => math.max(
          h,
          children[i]
              .getDryLayout(
                _childConstraints(
                  widths[i],
                  constraints,
                  oneRow: rows.length == 1,
                ),
              )
              .height,
        ),
      );
    }
    return constraints.constrain(Size(main, height));
  }

  @override
  void performLayout() {
    final children = getChildrenAsList();
    final widths = _baseWidths(children, constraints);
    final rows = _rows(widths, constraints);
    var main = 0.0;
    final heights = <double>[];
    for (final row in rows) {
      main = math.max(main, _rowWidth(row, widths));
      final own = [for (final i in row) widths[i]];
      _squish(own, row, children);
      var height = 0.0;
      for (var k = 0; k < row.length; k++) {
        final child = children[row[k]];
        child.layout(
          _childConstraints(own[k], constraints, oneRow: rows.length == 1),
          parentUsesSize: true,
        );
        height = math.max(height, child.size.height);
      }
      heights.add(height);
    }
    size = constraints.constrain(
      Size(
        main,
        heights.fold<double>(0, (a, b) => a + b) +
            (rows.length - 1) * _runSpacing,
      ),
    );
    var y = 0.0;
    for (var r = 0; r < rows.length; r++) {
      var x = 0.0;
      for (final i in rows[r]) {
        final child = children[i];
        final left = _textDirection == TextDirection.ltr
            ? x
            : size.width - x - child.size.width;
        (child.parentData! as _GroupParentData).offset = Offset(
          left,
          y + (heights[r] - child.size.height) * 0.5,
        );
        x += child.size.width + _spacing;
      }
      y += heights[r] + _runSpacing;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

// ---------------------------------------------------------------------------
// The toggle group
// ---------------------------------------------------------------------------

/// Toggle buttons that belong together, side by side in one control.
///
/// One of them is on, or with [ExpressiveToggleGroup.multiple] any number, as
/// for bold and italic. A group of one choice is one Tab stop, and the arrow
/// keys choose.
///
/// ```dart
/// ExpressiveToggleGroup<String>(label: 'View', segments: const [ExpressiveButtonSegment('list', Text('List'), icon: Icon(ExpressiveSymbols.list)), ExpressiveButtonSegment('grid', Text('Grid'), icon: Icon(ExpressiveSymbols.gridView))], value: view, onChanged: setView)
/// ```
class ExpressiveToggleGroup<T> extends StatelessWidget {
  /// A group in which one of [segments] is on.
  const ExpressiveToggleGroup({
    required this.segments,
    required this._value,
    required this._onChanged,
    this.label,
    this.kind = ExpressiveToggleButtonKind.filled,
    this.size = ExpressiveButtonSize.small,
    this.showLabels = true,
    this.selectFollowsFocus = false,
    this.style,
    super.key,
  }) : _values = null,
       _onChangedMany = null;

  /// A group in which any number of [segments] can be on.
  const ExpressiveToggleGroup.multiple({
    required this.segments,
    required Set<T> this._values,
    required ValueChanged<Set<T>>? onChanged,
    this.label,
    this.kind = ExpressiveToggleButtonKind.filled,
    this.size = ExpressiveButtonSize.small,
    this.showLabels = true,
    this.style,
    super.key,
  }) : _onChangedMany = onChanged,
       _value = null,
       _onChanged = null,
       selectFollowsFocus = false;

  /// The options, in order.
  final List<ExpressiveButtonSegment<T>> segments;

  /// The name for a screen reader.
  final String? label;

  /// The kind of its buttons.
  final ExpressiveToggleButtonKind kind;

  /// The size.
  final ExpressiveButtonSize size;

  /// Whether to show the labels. If false, only the icons are shown, and a
  /// screen reader still reads the labels.
  final bool showLabels;

  /// Whether Home and End choose the option they move to. The arrow keys always
  /// do.
  final bool selectFollowsFocus;

  /// Its style, over [ExpressiveThemeData.toggleGroupTheme].
  ///
  /// Doesn't use `outline`, `overlayColor`, `alignment`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  final T? _value;
  final ValueChanged<T>? _onChanged;
  final Set<T>? _values;
  final ValueChanged<Set<T>>? _onChangedMany;

  bool get _multiple => _values != null;

  ExpressiveButtonSegment<T> _segment(T value) =>
      segments.firstWhere((segment) => segment.value == value);

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final metrics = _ButtonMetrics.of(size);
    final connected = _ConnectedMetrics.of(size);
    final values = <T>[for (final segment in segments) segment.value];
    Widget layout(BuildContext context, List<Widget> items) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) SizedBox(width: connected.between),
          items[i],
        ],
      ],
    );

    Widget face(BuildContext context, T value, Set<WidgetState> states) {
      final index = values.indexOf(value);
      final segment = segments[index];
      final shapes = connected.shapes(
        first: index == 0,
        last: index == values.length - 1,
      );
      final selected = states.contains(WidgetState.selected);
      final enabled = !states.contains(WidgetState.disabled);
      final paint = _togglePaint(
        t.colors,
        kind,
        enabled: enabled,
        checked: selected,
      );
      final own = ExpressivePartStyle(t.toggleGroupTheme, style, states);
      final layered = t.toggleGroupTheme.layeredUnder(style);
      // A style's shape or radius on every segment; its corners on the
      // group's outer ones, the inner ones keeping their morph.
      final shape = expressiveOutline(
        t,
        layered,
        states,
        states.contains(WidgetState.pressed)
            ? shapes.pressed ?? shapes.shape
            : selected
            ? shapes.selected ?? shapes.shape
            : shapes.shape,
        reach: ExpressiveOuterCorners.inRow(index, values.length),
      );
      final icon = segment.icon;
      final content = own.foreground ?? paint.content;
      Widget segmentFace = ExpressiveStateContainer(
        states: states,
        shape: shape,
        color: own.background ?? paint.container,
        contentColor: content,
        side: own.side ?? paint.side,
        motion: ExpressiveToggleButtonBehavior.shapeMotion,
        // The segments stand 2dp apart, and the next one paints over a
        // ring outside this one: the ring stands inside, as on rows
        // stacked flush.
        focusInward: true,
        // A style's elevation and shadows under the segment.
        componentStyle: own.elevation == null && own.shadows == null
            ? null
            : ExpressiveComponentThemeData(
                elevation: layered.elevation,
                shadows: layered.shadows,
              ),
        // The content reads a style's padding, least size and glyph size
        // as a button's does.
        child: ExpressiveStyleScope(
          style: ExpressiveComponentThemeData(
            padding: layered.padding,
            minimumSize: layered.minimumSize,
            iconSize: layered.iconSize,
          ),
          states: states,
          inset: EdgeInsets.zero,
          child: _ButtonContent(
            metrics: metrics,
            minWidth: 0,
            expand: false,
            textStyle: own.text(t.type.of(metrics.textStyle), color: content),
            // An icon-only segment shows its glyph and says its label.
            label: showLabels || icon == null
                ? segment.label
                : Semantics(
                    label: expressiveChildText(segment.label),
                    child: ExcludeSemantics(
                      child: expressiveIconChild(icon, selected: selected),
                    ),
                  ),
            leading: !showLabels || icon == null
                ? null
                : expressiveIconChild(icon, selected: selected),
          ),
        ),
      );
      // A style's own or most size sets the segment's container, centred in its
      // touch target.
      final fixed = own.fixedSize;
      final most = own.maximumSize;
      if (fixed != null || most != null) {
        segmentFace = Center(
          widthFactor: 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: expressiveSizeConstraints(null, most, fixed)!,
            child: segmentFace,
          ),
        );
      }
      return segmentFace;
    }

    final target = ExpressiveMinimumInteractiveSize.minimumSizeAt(context);
    if (_multiple) {
      return RawSegmentedButton<T>(
        options: values,
        selected: _values!,
        multiSelectionEnabled: true,
        emptySelectionAllowed: true,
        isEnabled: (value) => _segment(value).enabled,
        labelOf: (value) => expressiveChildText(_segment(value).label) ?? '',
        semanticLabel: label,
        minimumSize: target,
        onSelectionChanged: _onChangedMany,
        layoutBuilder: layout,
        itemBuilder: face,
      );
    }

    return _SingleChoiceToggles<T>(
      values: values,
      value: _value,
      onChanged: _onChanged,
      isEnabled: (value) => _segment(value).enabled,
      labelOf: (value) => expressiveChildText(_segment(value).label) ?? '',
      label: label,
      selectFollowsFocus: selectFollowsFocus,
      minimumSize: target,
      layout: layout,
      face: face,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveButtonSegment<T>>('segments', segments))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveToggleButtonKind>(
          'kind',
          kind,
          defaultValue: ExpressiveToggleButtonKind.filled,
        ),
      )
      ..add(
        EnumProperty<ExpressiveButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveButtonSize.small,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('showLabels', showLabels, defaultValue: true),
      )
      ..add(
        FlagProperty(
          'selectFollowsFocus',
          value: selectFollowsFocus,
          ifTrue: 'selectFollowsFocus',
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The group with one choice, with its keys.
class _SingleChoiceToggles<T> extends StatefulWidget {
  const _SingleChoiceToggles({
    required this.values,
    required this.value,
    required this.onChanged,
    required this.isEnabled,
    required this.labelOf,
    required this.label,
    required this.selectFollowsFocus,
    required this.minimumSize,
    required this.layout,
    required this.face,
  });

  final List<T> values;
  final T? value;
  final ValueChanged<T>? onChanged;
  final bool Function(T value) isEnabled;
  final String Function(T value) labelOf;
  final String? label;
  final bool selectFollowsFocus;
  final Size minimumSize;
  final Widget Function(BuildContext context, List<Widget> items) layout;
  final Widget Function(BuildContext context, T value, Set<WidgetState> states)
  face;

  @override
  State<_SingleChoiceToggles<T>> createState() =>
      _SingleChoiceTogglesState<T>();
}

class _SingleChoiceTogglesState<T> extends State<_SingleChoiceToggles<T>> {
  // Each segment's focus node, kept while the segment stays.
  final _nodes = <T, FocusNode>{};

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.values;
    for (final gone in _nodes.keys.toSet().difference(values.toSet())) {
      _nodes.remove(gone)!.dispose();
    }
    final onChanged = widget.onChanged;
    final enabled = [if (onChanged != null) ...values.where(widget.isEnabled)];
    void moveTo(T value) {
      _nodes[value]?.requestFocus();
      if (widget.selectFollowsFocus && widget.value != value) {
        onChanged?.call(value);
      }
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      child: CallbackShortcuts(
        bindings: {
          if (enabled.isNotEmpty) ...{
            const SingleActivator(LogicalKeyboardKey.home): () =>
                moveTo(enabled.first),
            const SingleActivator(LogicalKeyboardKey.end): () =>
                moveTo(enabled.last),
          },
        },
        child: RadioGroup<T>(
          groupValue: widget.value,
          onChanged: (choice) {
            if (choice != null && choice != widget.value) {
              onChanged?.call(choice);
            }
          },
          child: RawRadioGroupTraversal<T>(
            child: widget.layout(context, [
              for (final value in values)
                ExpressiveGroupRadio<T>.builder(
                  key: ObjectKey(value),
                  value: value,
                  enabled: onChanged != null && widget.isEnabled(value),
                  focusNode: _nodes.putIfAbsent(value, FocusNode.new),
                  semanticLabel: widget.labelOf(value),
                  minimumSize: widget.minimumSize,
                  builder: (context, states) =>
                      widget.face(context, value, states),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The style from the theme for a button of [kind].
ExpressiveComponentThemeData _kindTheme(
  ExpressiveThemeData theme,
  ExpressiveButtonKind kind,
) => theme.buttonTheme.layeredUnder(switch (kind) {
  ExpressiveButtonKind.filled => theme.filledButtonTheme,
  ExpressiveButtonKind.tonal => theme.tonalButtonTheme,
  ExpressiveButtonKind.outlined => theme.outlinedButtonTheme,
  ExpressiveButtonKind.elevated => theme.elevatedButtonTheme,
  ExpressiveButtonKind.text => theme.textButtonTheme,
});
