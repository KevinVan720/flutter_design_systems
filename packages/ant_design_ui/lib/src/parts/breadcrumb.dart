import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'outset.dart';
import 'way_back.dart';

/// A page in an [AntBreadcrumb].
///
/// {@category Navigation}
@immutable
class AntBreadcrumbItem {
  /// A page with [label].
  const AntBreadcrumbItem({
    required this.label,
    this.icon,
    this.onPressed,
    this.menu = const [],
  });

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Called when pressed; null for the current page, which is no link.
  final VoidCallback? onPressed;

  /// Other pages to choose from in a menu. With them, a press opens the menu
  /// and [onPressed] isn't called.
  final List<AntDropdownItem> menu;
}

/// The path from the first page to the current one, with a link to each page.
///
/// ```dart
/// AntBreadcrumb(
///   items: [
///     AntBreadcrumbItem(label: 'Projects', onPressed: openProjects),
///     const AntBreadcrumbItem(label: 'Harbour film'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class AntBreadcrumb extends StatelessWidget {
  /// A path of [items]; the last one is the current page.
  const AntBreadcrumb({
    super.key,
    required this.items,
    this.separator,
    this.semanticLabel,
    this.style,
  });

  /// The pages, starting with the first.
  final List<AntBreadcrumbItem> items;

  /// What is between two pages; a slash when null.
  final Widget? separator;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.breadcrumbStyle].
  ///
  /// Doesn't use `iconSize` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final quiet = part.type.base.copyWith(color: part.colors.textTertiary);
    final way = Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: RawTapTargetScope(
        // A slash stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: part.metrics.xs,
                      ),
                      child: DefaultTextStyle(
                        style: quiet,
                        child: IconTheme.merge(
                          data: IconThemeData(
                            color: quiet.color,
                            size: part.type.small.fontSize,
                          ),
                          child: separator ?? const Text('/'),
                        ),
                      ),
                    ),
                  ),
                ),
              _Step(item, isLast: i == items.length - 1, style: style),
            ],
          ],
        ),
      ),
    );
    return AntLeadsBack(leads: items.length > 1, child: way);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Step extends StatelessWidget {
  const _Step(this.item, {required this.isLast, required this.style});

  final AntBreadcrumbItem item;
  final bool isLast;
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).breadcrumbStyle];
    Widget words(AntPart part, {bool opens = false}) {
      final ink = part.ink(
        isLast || part.isHovered || part.isPressed
            ? part.colors.text
            : part.colors.textTertiary,
      );
      return AntWords(
        style: part.text(part.type.base, ink),
        icon: part.iconInk(ink),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            ?item.icon,
            Flexible(child: Text(item.label)),
            if (opens)
              AntIcon(AntIcons.downOutlined, size: part.type.small.fontSize),
          ],
        ),
      );
    }

    Widget pressed(VoidCallback? press, {bool opens = false}) => RawButton(
      role: opens ? RawButtonRole.button : RawButtonRole.link,
      onPressed: press,
      mouseCursor: AntPart.cursor(layers),
      builder: (context, states, _) {
        final part = AntPart(context, layers, states);
        return AntPressable(
          // The ground stands out by 4, and the words where they would.
          child: AntOutset(
            start: 4,
            end: 4,
            child: part.surface(
              AntFace(
                fill: part.isHovered || part.isPressed
                    ? part.colors.fillTertiary
                    : part.colors.fillTertiary.withValues(alpha: 0),
                radius: part.corners.sm,
              ),
              child: Padding(
                padding: part.padding(
                  const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: words(part, opens: opens),
              ),
            ),
          ),
        );
      },
    );

    if (item.menu.isNotEmpty) {
      return AntDropdown(
        items: item.menu,
        builder: (context, list) => pressed(list.toggle, opens: true),
      );
    }
    if (item.onPressed == null || isLast) {
      return Semantics(
        selected: isLast ? true : null,
        child: words(AntPart(context, layers, const {})),
      );
    }
    return pressed(item.onPressed);
  }
}
