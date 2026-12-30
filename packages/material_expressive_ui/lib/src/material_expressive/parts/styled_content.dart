/// The layout of a control's content.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../states.dart';
import '../theme.dart';

/// The content of a control, with the padding, sizes and colours of its style.
class ExpressiveStyledContent extends StatelessWidget {
  /// The content of a control.
  const ExpressiveStyledContent({
    required this.child,
    this.minimumSize = Size.zero,
    this.padding = EdgeInsets.zero,
    this.iconSize,
    this.textStyle,
    this.center = true,
    this.keylineSides = false,
    super.key,
  });

  /// The label, an icon or any other widget.
  final Widget child;

  /// The least size, before the theme's density.
  final Size minimumSize;

  /// The padding, before the theme's density.
  final EdgeInsetsGeometry padding;

  /// The size of the icons.
  final double? iconSize;

  /// The text style.
  final TextStyle? textStyle;

  /// Whether the content is centred.
  final bool center;

  /// Whether the padding at the sides stays the same at every density, as in a
  /// row, so that its text lines up with the page.
  final bool keylineSides;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final scope = ExpressiveStyleScope.maybeOf(context)!;
    final style = scope.style;
    final states = scope.states;
    final direction = Directionality.of(context);
    final inset = scope.inset.resolve(direction);
    final ownPadding = (style.padding?.resolve(states) ?? padding).resolve(
      direction,
    );
    final space =
        (style.padding?.resolve(states) == null
            ? (keylineSides
                  ? theme.density
                        .padding(ownPadding)
                        .copyWith(
                          left: ownPadding.left,
                          right: ownPadding.right,
                        )
                  : theme.density.padding(ownPadding))
            : ownPadding) +
        inset;
    final minimum = style.minimumSize?.resolve(states);
    final content = DefaultTextStyle.merge(
      style: (textStyle ?? const TextStyle())
          .merge(style.textStyle?.resolve(states))
          .copyWith(color: style.foregroundColor?.resolve(states)),
      child: IconTheme.merge(
        data: IconThemeData(
          size: style.iconSize?.resolve(states) ?? iconSize,
          color: style.foregroundColor?.resolve(states),
        ),
        child: child,
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth:
            minimum?.width ??
            theme.density.width(minimumSize.width, minimum: 0),
        minHeight:
            minimum?.height ??
            theme.density.height(minimumSize.height, minimum: 0),
      ),
      child: Padding(
        padding: space,
        child: center
            ? Center(widthFactor: 1, heightFactor: 1, child: content)
            : content,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Size>(
          'minimumSize',
          minimumSize,
          defaultValue: Size.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('center', value: center, ifFalse: 'start'))
      ..add(
        FlagProperty(
          'keylineSides',
          value: keylineSides,
          ifTrue: 'keyline sides',
        ),
      );
  }
}
