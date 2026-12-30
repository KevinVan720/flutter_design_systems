import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Tools in a row on one grey piece: buttons, toggles, a select. The arrow
/// keys go through them, and Tab leaves the row.
///
/// Where the row has no room for all, it scrolls; with an [overflowBuilder]
/// the last tools leave it and that builds what holds them, such as a
/// [HyperMenu].
///
/// ```dart
/// HyperToolbar(
///   semanticLabel: 'Format',
///   children: [
///     HyperIconButton.plain(
///       icon: const HyperIcon(HyperIcons.edit),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const HyperToolbarDivider(),
///     HyperIconButton.plain(
///       icon: const HyperIcon(HyperIcons.trash),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class HyperToolbar extends StatelessWidget {
  /// A bar of [children].
  const HyperToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.isFloating = false,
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

  /// Whether it floats over the page, as a phone's bar of places does, rather
  /// than stand on it.
  final bool isFloating;

  /// Its look over [HyperThemeData.toolbarStyle]: the face, the corner and
  /// the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).toolbarStyle,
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
                spacing: 2,
                children: children,
              ),
            ),
          )
        : RawToolbarOverflow(
            direction: direction,
            spacing: 2,
            overflowBuilder: overflow,
            isSeparator: (index) => children[index] is HyperToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              HyperFace(
                fill: isFloating
                    ? part.colors.bar
                    : part.ground == HyperGroundKind.page
                    ? part.colors.card
                    : part.ground.fillColor(part.colors),
                edge: isFloating ? part.flatEdge : null,
                edgeWidth: isFloating && part.flatEdge != null ? 1 : 0,
                material: isFloating ? HyperMaterial.glass : HyperMaterial.card,
                radius: 100,
                lift: isFloating ? HyperLift.low : HyperLift.none,
              ),
              child: Padding(
                padding: part.padding(const EdgeInsets.all(4)),
                child: HyperToolbarScope(child: line),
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
      ..add(FlagProperty('isFloating', value: isFloating, ifTrue: 'floating'))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line between two groups of a [HyperToolbar]'s tools.
///
/// {@category Actions}
class HyperToolbarDivider extends StatelessWidget {
  /// A line across a bar that runs along [direction].
  const HyperToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The way the bar runs.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final along = direction == Axis.horizontal;
    return Padding(
      padding: along
          ? const EdgeInsets.symmetric(horizontal: 5)
          : const EdgeInsets.symmetric(vertical: 5),
      child: SizedBox(
        width: along ? 1 : 22,
        height: along ? 22 : 1,
        child: ColoredBox(color: HyperTheme.of(context).colors.rule),
      ),
    );
  }
}
