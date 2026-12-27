import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Tools in a row on a piece that floats over the page: buttons, toggles, a
/// select. The arrow
/// keys go through them, and Tab leaves the row.
///
/// Where the row has no room for all, it scrolls; with an [overflowBuilder]
/// the last tools leave it and that builds what holds them, such as an
/// [AntDropdown].
///
/// ```dart
/// AntToolbar(
///   semanticLabel: 'Format',
///   children: [
///     AntButton.icon(
///       type: AntButtonType.text,
///       icon: const AntIcon(AntIcons.editOutlined),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const AntToolbarDivider(),
///     AntButton.icon(
///       type: AntButtonType.text,
///       icon: const AntIcon(AntIcons.deleteOutlined),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class AntToolbar extends StatelessWidget {
  /// A bar of [children].
  const AntToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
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

  /// Whether it stands on a piece of its own, or on the page.
  final bool framed;

  /// Its look over [AntThemeData.toolbarStyle]: the face, the corner and
  /// the padding.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).toolbarStyle,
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
            isSeparator: (index) => children[index] is AntToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              AntFace(
                fill: part.colors.elevated,
                line: antEdge(part),
                radius: part.corners.lg,
                shadows: AntElevation.floating.shadows(
                  isDark: part.colors.isDark,
                ),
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
      ..add(EnumProperty<Axis>('direction', direction))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A line between two groups of a [AntToolbar]'s tools.
///
/// {@category Actions}
class AntToolbarDivider extends StatelessWidget {
  /// A line across a bar that runs along [direction].
  const AntToolbarDivider({super.key, this.direction = Axis.horizontal});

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
        width: along ? 1 : 16,
        height: along ? 16 : 1,
        child: ColoredBox(color: AntTheme.of(context).colors.split),
      ),
    );
  }
}
