import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';

/// Tools in a row: buttons, toggles, a select. The arrow
/// keys go through them, and Tab leaves the row.
///
/// Where the row has no room for all, it scrolls; with an [overflowBuilder]
/// the last tools leave it and that builds what holds them, such as an
/// [WeMenu].
///
/// ```dart
/// WeToolbar(
///   semanticLabel: 'Format',
///   children: [
///     WeIconButton(
///       icon: const WeIcon(WeIcons.pencil),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const WeToolbarDivider(),
///     WeIconButton(
///       icon: const WeIcon(WeIcons.delete),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class WeToolbar extends StatelessWidget {
  /// A bar of [children].
  const WeToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = false,
    this.style,
  });

  /// The tools.
  final List<Widget> children;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Along the page, or down it.
  final Axis direction;

  /// Builds what holds the tools that have left the row, given their places
  /// in [children].
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether it stands on a block of its own, or on the page.
  final bool framed;

  /// Its look over [WeThemeData.toolbarStyle]: the ground, the corner
  /// and the padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).toolbarStyle,
    ], const {});
    final overflow = overflowBuilder;
    final Widget line = overflow == null
        ? ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              scrollDirection: direction,
              child: Flex(
                direction: direction,
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: children,
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: 4,
            overflowBuilder: overflow,
            isSeparator: (index) => children[index] is WeToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              WeFace(
                fill: WeGround.isCard(context)
                    ? part.colors.fill
                    : part.colors.card,
                radius: part.corners.control,
              ),
              child: Padding(
                padding: part.padding(const EdgeInsets.all(4)),
                child: line,
              ),
            )
          : line,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A line between two groups of a [WeToolbar]'s tools.
///
/// {@category Actions}
class WeToolbarDivider extends StatelessWidget {
  /// A line across a bar that runs along [direction].
  const WeToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The way the bar runs.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final along = direction == Axis.horizontal;
    return Padding(
      padding: along
          ? const EdgeInsets.symmetric(horizontal: 4)
          : const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: along ? weLine : 24,
        height: along ? 24 : weLine,
        child: ColoredBox(color: WeTheme.of(context).colors.line),
      ),
    );
  }
}
