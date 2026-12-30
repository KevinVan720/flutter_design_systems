/// Cards.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../color.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../parts/corners.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/elevated_card_tokens.g.dart';
import '../internal/tokens/filled_card_tokens.g.dart';
import '../internal/tokens/outlined_card_tokens.g.dart';
import '../motion.dart';
import '../parts/style_side.dart';
import '../states.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../internal/card_taps.dart';

/// The kinds of cards.
enum ExpressiveCardVariant {
  /// With a shadow, for a busy background.
  elevated,

  /// With a background: the usual card.
  filled,

  /// With a border.
  outlined,
}

/// The colours of a card.
@immutable
class ExpressiveCardColors with Diagnosticable {
  /// The colours of a card, enabled and disabled.
  const ExpressiveCardColors({
    required this.container,
    required this.content,
    required this.disabledContainer,
    required this.disabledContent,
    this.outline,
    this.disabledOutline,
  });

  /// The colours of a [variant] in the theme's [colors].
  factory ExpressiveCardColors.of(
    ExpressiveCardVariant variant,
    ExpressiveColorScheme colors,
  ) {
    Color contentOn(Color container) =>
        colors.contentColorFor(container) ?? colors.onSurface;
    Color dim(Color content) =>
        content.withValues(alpha: ExpressiveCardBehavior.disabledContentAlpha);
    switch (variant) {
      case ExpressiveCardVariant.elevated:
        final container = colors.role(
          ExpressiveElevatedCardTokens.containerColor,
        );
        final disabled = colors.role(
          ExpressiveElevatedCardTokens.disabledContainerColor,
        );
        return ExpressiveCardColors(
          container: container,
          content: contentOn(container),
          disabledContainer: Color.alphaBlend(
            disabled.withValues(
              alpha: ExpressiveElevatedCardTokens.disabledContainerOpacity,
            ),
            disabled,
          ),
          disabledContent: dim(contentOn(container)),
        );
      case ExpressiveCardVariant.filled:
        final container = colors.role(
          ExpressiveFilledCardTokens.containerColor,
        );
        return ExpressiveCardColors(
          container: container,
          content: contentOn(container),
          disabledContainer: Color.alphaBlend(
            colors
                .role(ExpressiveFilledCardTokens.disabledContainerColor)
                .withValues(
                  alpha: ExpressiveFilledCardTokens.disabledContainerOpacity,
                ),
            container,
          ),
          disabledContent: dim(contentOn(container)),
        );
      case ExpressiveCardVariant.outlined:
        final container = colors.role(
          ExpressiveOutlinedCardTokens.containerColor,
        );
        return ExpressiveCardColors(
          container: container,
          content: contentOn(container),
          disabledContainer: container,
          disabledContent: dim(contentOn(container)),
          outline: colors.role(ExpressiveOutlinedCardTokens.outlineColor),
          disabledOutline: Color.alphaBlend(
            colors
                .role(ExpressiveOutlinedCardTokens.disabledOutlineColor)
                .withValues(
                  alpha: ExpressiveOutlinedCardTokens.disabledOutlineOpacity,
                ),
            colors.role(ExpressiveElevatedCardTokens.containerColor),
          ),
        );
    }
  }

  /// The background.
  final Color container;

  /// The colour of the text and icons.
  final Color content;

  /// The background of a disabled card.
  final Color disabledContainer;

  /// The colour of the text and icons on a disabled card.
  final Color disabledContent;

  /// The border of an outlined card.
  final Color? outline;

  /// The border of a disabled outlined card.
  final Color? disabledOutline;

  /// A copy with some of the colours replaced.
  ExpressiveCardColors copyWith({
    Color? container,
    Color? content,
    Color? disabledContainer,
    Color? disabledContent,
    Color? outline,
    Color? disabledOutline,
  }) => ExpressiveCardColors(
    container: container ?? this.container,
    content: content ?? this.content,
    disabledContainer: disabledContainer ?? this.disabledContainer,
    disabledContent: disabledContent ?? this.disabledContent,
    outline: outline ?? this.outline,
    disabledOutline: disabledOutline ?? this.disabledOutline,
  );

  @override
  bool operator ==(Object other) =>
      other is ExpressiveCardColors &&
      other.container == container &&
      other.content == content &&
      other.disabledContainer == disabledContainer &&
      other.disabledContent == disabledContent &&
      other.outline == outline &&
      other.disabledOutline == disabledOutline;

  @override
  int get hashCode => Object.hash(
    container,
    content,
    disabledContainer,
    disabledContent,
    outline,
    disabledOutline,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('container', container))
      ..add(ColorProperty('content', content))
      ..add(ColorProperty('disabledContainer', disabledContainer))
      ..add(ColorProperty('disabledContent', disabledContent))
      ..add(ColorProperty('outline', outline, defaultValue: null))
      ..add(
        ColorProperty('disabledOutline', disabledOutline, defaultValue: null),
      );
  }
}

/// The shadow of a card in each state.
ExpressiveStateElevation expressiveCardElevation(
  ExpressiveCardVariant variant,
) => switch (variant) {
  ExpressiveCardVariant.elevated => const ExpressiveStateElevation(
    rest: ExpressiveElevatedCardTokens.containerElevation,
    pressed: ExpressiveElevatedCardTokens.pressedContainerElevation,
    focused: ExpressiveElevatedCardTokens.focusContainerElevation,
    hovered: ExpressiveElevatedCardTokens.hoverContainerElevation,
    dragged: ExpressiveElevatedCardTokens.draggedContainerElevation,
    disabled: ExpressiveElevatedCardTokens.disabledContainerElevation,
  ),
  ExpressiveCardVariant.filled => const ExpressiveStateElevation(
    rest: ExpressiveFilledCardTokens.containerElevation,
    pressed: ExpressiveFilledCardTokens.pressedContainerElevation,
    focused: ExpressiveFilledCardTokens.focusContainerElevation,
    hovered: ExpressiveFilledCardTokens.hoverContainerElevation,
    dragged: ExpressiveFilledCardTokens.draggedContainerElevation,
    disabled: ExpressiveFilledCardTokens.disabledContainerElevation,
  ),
  ExpressiveCardVariant.outlined => const ExpressiveStateElevation(
    rest: ExpressiveOutlinedCardTokens.containerElevation,
    pressed: ExpressiveOutlinedCardTokens.containerElevation,
    focused: ExpressiveOutlinedCardTokens.containerElevation,
    hovered: ExpressiveOutlinedCardTokens.containerElevation,
    dragged: ExpressiveOutlinedCardTokens.draggedContainerElevation,
    disabled: ExpressiveOutlinedCardTokens.disabledContainerElevation,
  ),
};

/// A card for one object. With [onPressed] the whole card can be pressed.
///
/// It has no padding of its own: set [padding], or let a picture go to its
/// edges.
///
/// ```dart
/// ExpressiveCard.elevated(onPressed: open, padding: EdgeInsets.all(ExpressiveSpacing.s16), child: Text('Ridge trail'))
/// ```
class ExpressiveCard extends StatelessWidget {
  /// A card with [child].
  const ExpressiveCard({
    required this.child,
    this.style,
    this.variant = ExpressiveCardVariant.filled,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  });

  /// A card with a shadow.
  const ExpressiveCard.elevated({
    required this.child,
    this.style,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  }) : variant = ExpressiveCardVariant.elevated;

  /// A card with a background.
  const ExpressiveCard.filled({
    required this.child,
    this.style,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  }) : variant = ExpressiveCardVariant.filled;

  /// A card with a border.
  const ExpressiveCard.outlined({
    required this.child,
    this.style,
    this.onPressed,
    this.onLongPress,
    this.padding,
    this.semanticLabel,
    this.dragged = false,
    this.focusNode,
    super.key,
  }) : variant = ExpressiveCardVariant.outlined;

  /// Its style, over [ExpressiveThemeData.cardTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The content.
  final Widget child;

  /// The kind.
  final ExpressiveCardVariant variant;

  /// Called when pressed; null for a card that can't be pressed.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it can be pressed.
  bool get enabled => clickable;

  /// The space around [child].
  final EdgeInsetsGeometry? padding;

  /// The name for a screen reader, in place of the text in the card.
  final String? semanticLabel;

  /// Whether it is being dragged.
  final bool dragged;

  /// The focus node of a card that can be pressed; null creates one.
  final FocusNode? focusNode;

  /// Whether it can be pressed.
  bool get clickable => onPressed != null || onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = ExpressiveCardColors.of(variant, theme.colors);
    final shape = theme.shapes.of(switch (variant) {
      ExpressiveCardVariant.elevated =>
        ExpressiveElevatedCardTokens.containerShape,
      ExpressiveCardVariant.filled => ExpressiveFilledCardTokens.containerShape,
      ExpressiveCardVariant.outlined =>
        ExpressiveOutlinedCardTokens.containerShape,
    });
    final active = !clickable || enabled;
    final outline = active ? colors.outline : colors.disabledOutline;
    final side = outline == null
        ? BorderSide.none
        : BorderSide(
            color: outline,
            width: ExpressiveOutlinedCardTokens.outlineWidth,
          );
    final elevation = expressiveCardElevation(variant);
    final resolved = theme.cardTheme.layeredUnder(style);
    final restingStates = expressiveComponentStates(enabled: active);
    final customShape = resolved.outlineIn(theme, restingStates);
    final shownShape =
        customShape ??
        expressiveCornersOver(
          theme,
          resolved.corners?.resolve(restingStates),
          shape,
        );
    final styledOutline = expressiveStyleOutline(
      resolved.outline,
      restingStates,
    );
    final shownSide =
        expressiveStyleSide(resolved.side, restingStates) ??
        side.copyWith(
          color: styledOutline,
          style: styledOutline == null ? null : BorderStyle.solid,
        );
    final Widget content = _StyledCardContent(
      fallback: resolved,
      states: restingStates,
      inherit: clickable,
      inset:
          customShape != null ||
              expressiveStyleSide(resolved.side, restingStates) != null ||
              styledOutline != null
          ? shownShape.copyWith(side: shownSide).dimensions
          : EdgeInsets.zero,
      padding: padding,
      child: child,
    );

    if (!clickable) {
      // Compose's non-clickable card: its rest elevation, no interactions.
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ExpressiveSurface(
          shape: shownShape,
          color: Color.alphaBlend(
            resolved.overlayColor?.resolve(restingStates) ??
                expressiveTransparent,
            resolved.backgroundColor?.resolve(restingStates) ??
                colors.container,
          ),
          contentColor:
              resolved.foregroundColor?.resolve(restingStates) ??
              colors.content,
          side: shownSide,
          shadowElevation: elevation.rest,
          child: content,
        ),
      );
    }
    return ExpressivePressable(
      style: style,
      componentStyle: theme.cardTheme,
      shapes: ExpressivePressShapes.all(shape),
      // A card never morphs its shape; the key only names the spring.
      motion: ExpressiveMotionKey.defaultSpatial,
      color: enabled ? colors.container : colors.disabledContainer,
      contentColor: enabled ? colors.content : colors.disabledContent,
      side: side,
      elevation: elevation,
      dragged: dragged,
      onPressed: enabled ? onPressed : null,
      onLongPress: enabled ? onLongPress : null,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      child: onPressed == null && onLongPress == null
          ? content
          : ExpressiveCardTaps(child: content),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveCardVariant>(
          'variant',
          variant,
          defaultValue: ExpressiveCardVariant.filled,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('dragged', value: dragged, ifTrue: 'dragged'))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// The content of a card with the text style and the padding.
class _StyledCardContent extends StatelessWidget {
  const _StyledCardContent({
    required this.fallback,
    required this.states,
    required this.inherit,
    required this.inset,
    required this.padding,
    required this.child,
  });
  final ExpressiveComponentThemeData fallback;
  final bool inherit;
  final Set<WidgetState> states;
  final EdgeInsetsGeometry inset;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = inherit ? ExpressiveStyleScope.maybeOf(context) : null;
    final style = scope?.style ?? fallback;
    final active = scope?.states ?? states;
    final minimum = style.minimumSize?.resolve(active);
    final contentPadding =
        (style.padding?.resolve(active) ?? padding ?? EdgeInsets.zero).add(
          scope?.inset ?? inset,
        );
    Widget content = Padding(padding: contentPadding, child: child);
    final textStyle = style.textStyle?.resolve(active);
    if (textStyle != null) {
      content = DefaultTextStyle.merge(style: textStyle, child: content);
    }
    final iconSize = style.iconSize?.resolve(active);
    if (iconSize != null) {
      content = IconTheme.merge(
        data: IconThemeData(size: iconSize),
        child: content,
      );
    }
    if (minimum != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minimum.width,
          minHeight: minimum.height,
        ),
        child: content,
      );
    }
    return content;
  }
}
