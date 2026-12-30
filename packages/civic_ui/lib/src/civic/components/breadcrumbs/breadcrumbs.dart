import '../../parts/content.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../link/link.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';

/// A page in a [CivicBreadcrumbs].
@immutable
class CivicBreadcrumb {
  /// A page with [label].
  const CivicBreadcrumb({
    required this.label,
    this.labelWidget,
    this.onPressed,
    this.url,
  });

  /// The label.
  final String label;

  /// Shown instead of [label].
  final Widget? labelWidget;

  /// Called when pressed; null for the current page, which is no link.
  final VoidCallback? onPressed;

  /// The address of the page, for the browser and a screen reader. Set
  /// [onPressed] too.
  final Uri? url;
}

/// Links to the pages above the current one, before its heading.
///
/// Leave the current page out, or put it last without `onPressed`.
///
/// ```dart
/// CivicBreadcrumbs(
///   items: [
///     CivicBreadcrumb(label: 'Home', onPressed: goHome, url: Uri.parse('/')),
///     CivicBreadcrumb(
///       label: 'Your applications',
///       onPressed: goBack,
///       url: Uri.parse('/applications'),
///     ),
///   ],
/// )
/// ```
class CivicBreadcrumbs extends StatelessWidget {
  /// Links to [items].
  const CivicBreadcrumbs({super.key, required this.items, this.style});

  /// The pages, from the first page of the service down.
  final List<CivicBreadcrumb> items;

  /// Its style, over [CivicThemeData.breadcrumbsStyle].
  ///
  /// Uses only `foreground`, `iconColor` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.breadcrumbsStyle], const {});
    final ink = so.foregroundColor;
    final small = context.civicText.bodySmall.merge(so.textStyle);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // The places and chevrons stand 4 apart face to face, a link's target
      // reaching into the room between (ui_core's RawChipGroup).
      child: RawTapTargetScope(
        // An arrow stands as far from a short step as from a long one.
        targets: RawTapTargets.of(context).inLine,
        child: RawChipGroup(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CivicSpacing.s4,
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0)
                _onLine(
                  IgnorePointer(
                    child: ExcludeSemantics(
                      child: CivicGlyph(
                        RawGlyph.chevronEnd,
                        size: _chevron,
                        applyTextScaling: true,
                        color: so.iconColor ?? t.textSecondary,
                      ),
                    ),
                  ),
                ),
              if (item.onPressed case final go?)
                // Round the link, whose own box hugs its words.
                RawTapTargetPadding(
                  child: CivicLink.quiet(
                    onPressed: go,
                    url: item.url,
                    textStyle: ink == null ? small : small.copyWith(color: ink),
                    child: RawCapCenter(
                      capHeightFactor: context.civicText.capHeight,
                      child: item.labelWidget ?? Text(item.label),
                    ),
                  ),
                )
              else
                _onLine(
                  RawCapCenter(
                    capHeightFactor: context.civicText.capHeight,
                    child: civicText(
                      item.labelWidget ?? Text(item.label),
                      small.copyWith(
                        color: ink ?? so.textStyle?.color ?? t.textPrimary,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static const double _chevron = 16;

  // [child] level with the links, which keep the room of the bar their focus
  // draws under their words.
  static Widget _onLine(Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: CivicMetrics.bar),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('items', items.map((i) => i.label)))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
