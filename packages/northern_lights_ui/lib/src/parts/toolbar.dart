import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Tools in a row on one grey piece: buttons, toggles, a select. The arrow
/// keys go through them, and Tab leaves the row.
///
/// Where the row has no room for all, it scrolls; with an [overflowBuilder]
/// the last tools leave it and that builds what holds them, such as an
/// [AuroraMenu].
///
/// ```dart
/// AuroraToolbar(
///   semanticLabel: 'Format',
///   children: [
///     AuroraIconButton.plain(
///       icon: const AuroraIcon(AuroraIcons.edit),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const AuroraToolbarDivider(),
///     AuroraIconButton.plain(
///       icon: const AuroraIcon(AuroraIcons.trash),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class AuroraToolbar extends StatelessWidget {
  /// A bar of [children].
  const AuroraToolbar({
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

  /// Its look over [AuroraThemeData.toolbarStyle]: the face, the corner and
  /// the padding.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).toolbarStyle,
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
            isSeparator: (index) => children[index] is AuroraToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              AuroraFace(
                fill: part.colors.piece,
                hairline: 0.07,
                radius: part.height / 2 + 4,
                reach: 0,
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
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line between two groups of an [AuroraToolbar]'s tools.
///
/// {@category Actions}
class AuroraToolbarDivider extends StatelessWidget {
  /// A line across a bar that runs along [direction].
  const AuroraToolbarDivider({super.key, this.direction = Axis.horizontal});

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
        child: ColoredBox(color: AuroraTheme.of(context).colors.rule),
      ),
    );
  }
}
