import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../link/link.dart';

/// A bar with actions for the selected rows of a list or a table. It says how
/// many are selected and is hidden while [count] is 0.
///
/// Place it above or below the list.
///
/// ```dart
/// CivicActionBar(
///   count: picked.length,
///   onClear: () => setState(picked.clear),
///   actions: [
///     CivicButton.secondary(onPressed: renew, child: const Text('Renew')),
///   ],
/// )
/// ```
class CivicActionBar extends StatefulWidget {
  /// A bar for [count] selected rows.
  const CivicActionBar({
    super.key,
    required this.count,
    required this.actions,
    this.onClear,
    this.label,
    this.clearLabel,
    this.style,
  }) : assert(count >= 0);

  /// How many rows are selected; 0 hides the bar.
  final int count;

  /// The buttons.
  final List<Widget> actions;

  /// Called to select nothing; null shows no link for it.
  final VoidCallback? onClear;

  /// The text with the number; "2 items selected" in the app's language when
  /// null.
  final Widget? label;

  /// The label of the link that selects nothing; "Clear" in the app's language
  /// when null.
  final String? clearLabel;

  /// Its style, over [CivicThemeData.actionBarStyle].
  ///
  /// Doesn't use `foreground` and `iconSize`.
  final CivicStyle? style;

  @override
  State<CivicActionBar> createState() => _CivicActionBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('actions', actions.length))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClear', onClear))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicActionBarState extends State<CivicActionBar> {
  // The count it last showed, kept while it closes so its words hold.
  late int _shown = widget.count;

  @override
  void didUpdateWidget(CivicActionBar old) {
    super.didUpdateWidget(old);
    if (widget.count > 0) _shown = widget.count;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([widget.style, t.actionBarStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    final open = widget.count > 0;
    final words =
        (open ? widget.label : null) ?? Text(l.selectedRowCountTitle(_shown));
    final onClear = widget.onClear;
    // Civic's band stands on a rule across its top; an app's outline draws
    // the band in it, its side round it.
    final band = civicSized(
      so,
      DecoratedBox(
        decoration: civicGivesOutline(so)
            ? RawShapeDecoration(
                color: so.backgroundColor ?? t.surface,
                shape: civicShape(
                  t,
                  so,
                  RawCorner.none,
                  side: so.side ?? BorderSide.none,
                ),
                shadows: so.shadows,
              )
            : RawBoxDecoration(
                color: so.backgroundColor ?? t.surface,
                border: Border(
                  top: BorderSide(
                    color: so.sideColor ?? so.side?.color ?? t.action,
                    width: so.side?.width ?? CivicMetrics.edge * 2,
                  ),
                ),
                boxShadow: so.shadows,
              ),
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: CivicSpacing.s16,
                vertical: CivicSpacing.s16,
              ),
          child: Wrap(
            spacing: CivicSpacing.s16,
            runSpacing: CivicSpacing.s12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                liveRegion: open,
                child: civicText(
                  words,
                  text.label.copyWith(color: t.textPrimary).merge(so.textStyle),
                ),
              ),
              ...widget.actions,
              if (onClear != null)
                CivicLink(
                  onPressed: onClear,
                  child: Text(widget.clearLabel ?? l.clearButtonTooltip),
                ),
            ],
          ),
        ),
      ),
    );
    // With less motion the band has its height at once and fades in; shut, it
    // is gone at once.
    final still = rawReduceMotionOf(context);
    return CivicSpringValue(
      value: open ? 1 : 0,
      role: CivicMotionRole.panel,
      effects: still,
      child: band,
      builder: (context, shown, band) {
        final at = shown.clamp(0.0, 1.0);
        if (!open && (still || at < 0.001)) {
          return const SizedBox(width: double.infinity);
        }
        return IgnorePointer(
          ignoring: !open,
          child: ExcludeFocus(
            excluding: !open,
            child: ExcludeSemantics(
              excluding: !open,
              child: ClipRect(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  heightFactor: still ? 1 : at,
                  // The band spans its column as it opens.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [Opacity(opacity: at, child: band!)],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
