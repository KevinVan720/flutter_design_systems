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
/// [BacklitMenu].
///
/// ```dart
/// BacklitToolbar(
///   semanticLabel: 'Format',
///   children: [
///     BacklitIconButton.plain(
///       icon: const BacklitIcon(BacklitIcons.edit),
///       semanticLabel: 'Edit',
///       onPressed: edit,
///     ),
///     const BacklitToolbarDivider(),
///     BacklitIconButton.plain(
///       icon: const BacklitIcon(BacklitIcons.trash),
///       semanticLabel: 'Delete',
///       onPressed: delete,
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class BacklitToolbar extends StatelessWidget {
  /// A bar of [children].
  const BacklitToolbar({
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

  /// Its look over [BacklitThemeData.toolbarStyle]: the face, the corner and
  /// the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).toolbarStyle,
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
            isSeparator: (index) => children[index] is BacklitToolbarDivider,
            children: children,
          );
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: framed
          ? part.surface(
              BacklitFace(
                fill: part.colors.panel,
                radius: part.height / 2 + 5,
                touch: 0,
              ),
              isWall: true,
              child: Padding(
                padding: part.padding(const EdgeInsets.all(5)),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line between two groups of a [BacklitToolbar]'s tools.
///
/// {@category Actions}
class BacklitToolbarDivider extends StatelessWidget {
  /// A line across a bar that runs along [direction].
  const BacklitToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// The way the bar runs.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final along = direction == Axis.horizontal;
    return Padding(
      padding: along
          ? const EdgeInsets.symmetric(horizontal: 6)
          : const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: along ? 1 : 22,
        height: along ? 22 : 1,
        child: ColoredBox(color: BacklitTheme.of(context).colors.rule),
      ),
    );
  }
}
