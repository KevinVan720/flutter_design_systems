import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'pressable.dart';

/// A step of a [MinimalBreadcrumb].
///
/// ```dart
/// MinimalBreadcrumbItem('HAB-4', mono: true)
/// ```
@immutable
class MinimalBreadcrumbItem {
  /// A step labelled [label].
  const MinimalBreadcrumbItem(this.label, {this.mono = false, this.onPressed});

  /// The label.
  final String label;

  /// Whether the label is in Geist Mono, for an id.
  final bool mono;

  /// Called when pressed; null for a step that can't be pressed. The last one never can.
  final VoidCallback? onPressed;
}

/// The path to the current page, such as "Habits / HAB-4". The steps before the last one can be pressed.
///
/// A [MinimalAppBar] shows its own from `parent`; use this one elsewhere.
///
/// ```dart
/// MinimalBreadcrumb(crumbs: [MinimalBreadcrumbItem('Habits', onPressed: toHabits), MinimalBreadcrumbItem('HAB-4', mono: true)])
/// ```
class MinimalBreadcrumb extends StatelessWidget {
  /// A path of [crumbs].
  const MinimalBreadcrumb({super.key, required this.crumbs, this.style});

  /// The steps; the last one is the current page.
  final List<MinimalBreadcrumbItem> crumbs;

  /// Its style, over [MinimalComponentThemes.breadcrumb]; [WidgetState.selected] is the current page. The shape and the
  /// padding are those of a step that can be pressed.
  ///
  /// Doesn't use `backgroundColor`, `sideColor`, `side`, `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    if (crumbs.isEmpty) return const SizedBox.shrink();
    final t = context.minimalTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final styles = [style, t.components.breadcrumb];
    final so = RawStyleOf(styles, const {});
    final type = so.text(
      t.bodySmall.copyWith(fontSize: MinimalControlMetrics.pillLabel),
      t.textTertiary,
    );
    TextStyle styleOf(MinimalBreadcrumbItem crumb, bool current) {
      final at = RawStyleOf(styles, {if (current) WidgetState.selected});
      return at.text(
        crumb.mono
            ? t.mono.copyWith(fontSize: MinimalControlMetrics.pillLabel)
            : t.bodySmall.copyWith(fontSize: MinimalControlMetrics.pillLabel),
        at.foregroundColor ?? (current ? t.foreground : t.mutedForeground),
      );
    }

    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final slash = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MinimalChromeMetrics.barCrumbGap,
      ),
      child: minimalCapLabel(Text('/', style: type)),
    );
    final slashWidth =
        widthOf('/', type) + 2 * MinimalChromeMetrics.barCrumbGap;
    final needs = [
      for (final (i, crumb) in crumbs.indexed)
        widthOf(crumb.label, styleOf(crumb, i == crumbs.length - 1)),
    ];
    final natural =
        needs.fold<double>(0, (sum, w) => sum + w) +
        (crumbs.length - 1) * slashWidth;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Only a path that does not fit shortens. The current step keeps
        // its whole label while it takes at most half the line; then the
        // LONGEST steps shorten first, all to one common width, so a short
        // ancestor (`Orders`) is never cut while a long one runs on.
        final max = constraints.maxWidth;
        final keepCurrent = needs.last <= max / 2;
        var cap = double.infinity;
        if (natural > max) {
          var room = max - (crumbs.length - 1) * slashWidth;
          if (keepCurrent) room -= needs.last;
          final sorted = [
            for (final (i, need) in needs.indexed)
              if (!(i == needs.length - 1 && keepCurrent)) need,
          ]..sort();
          var left = sorted.length;
          for (final need in sorted) {
            if (need * left <= room) {
              room -= need;
              left -= 1;
            } else {
              cap = room / left;
              break;
            }
          }
          // Sub-pixel text metrics: leave a hair so nothing overflows.
          cap = (cap - 1).clamp(0, double.infinity);
        }
        final children = <Widget>[];
        for (final (i, crumb) in crumbs.indexed) {
          final current = i == crumbs.length - 1;
          if (i > 0) {
            children.add(IgnorePointer(child: ExcludeSemantics(child: slash)));
          }
          Widget label = Text(
            crumb.label,
            style: styleOf(crumb, current),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            // A shortened step ends at its ellipsis, so the slash after it
            // keeps the same gap as every other.
            textWidthBasis: TextWidthBasis.longestLine,
          );
          // By its capitals, as every label in the bar beside it.
          label = minimalCapLabel(label);
          final onPressed = crumb.onPressed;
          if (!current && onPressed != null) {
            label = MinimalPressable(
              onPressed: onPressed,
              shape: so.outline(t, RawCorner.extraSmall),
              style: so.press,
              semanticLabel: crumb.label,
              child: ExcludeSemantics(
                child: Padding(
                  padding:
                      so.paddingIn(context) ??
                      const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
                  child: label,
                ),
              ),
            );
          } else if (current) {
            label = Semantics(
              label: crumb.label,
              selected: true,
              child: ExcludeSemantics(child: label),
            );
          }
          children.add(
            needs[i] > cap && !(current && keepCurrent)
                ? ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: cap),
                    child: label,
                  )
                : label,
          );
        }
        Widget line = RawTapTargetScope(
          // A slash stands as far from a short step as from a long one.
          targets: RawTapTargets.of(context).inLine,
          child: Row(mainAxisSize: MainAxisSize.min, children: children),
        );
        // A path with a way back stands in a band at the tap floor, so a
        // crumb's tap area reaches the full minimum above and below its text.
        line = so.sized(
          line,
          crumbs.any((crumb) => crumb.onPressed != null)
              ? BoxConstraints(minHeight: minimalTapTargetHeight(context))
              : null,
        );
        return Semantics(
          container: true,
          label: MinimalLocalizations.of(context).breadcrumb,
          explicitChildNodes: true,
          child: line,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalBreadcrumbItem>('crumbs', crumbs))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
