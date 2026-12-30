/// A sheet at a side of the screen.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../theme.dart';
import '../host.dart';
import '../icon-button/icon_button.dart';
import '../sheet.dart';
import '../../parts/content.dart';

import '../../parts/end_glyph.dart';
import '../../parts/field_room.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

export 'package:ui_core/ui_core.dart' show RawSheetEdge;

/// A sheet at a side of the screen, such as with filters.
///
/// [show] opens it. Used as a widget, it is drawn in place.
///
/// ```dart
/// LedgerSideSheet(title: Text('Filters'), onClose: () {}, child: Text('Money in'))
/// ```
class LedgerSideSheet extends StatelessWidget {
  /// A sheet with [title] and [child].
  const LedgerSideSheet({
    required this.title,
    required this.child,
    this.foot = const [],
    this.onClose,
    this.side = AxisDirection.right,
    this.style,
    super.key,
  });

  /// Its title.
  final Widget title;

  /// Its content, which scrolls.
  final Widget child;

  /// The buttons at the bottom; two share the width.
  final List<Widget> foot;

  /// Called by the close button; null closes the sheet.
  final VoidCallback? onClose;

  /// The side of the screen it is at.
  final AxisDirection side;

  /// Its style, over [LedgerComponentThemes.sideSheet].
  ///
  /// Doesn't use `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(DiagnosticsProperty<AxisDirection>('side', side));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.sideSheet], const {});
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.border);
    // Its open edge meets the screen's: only the inner corners round.
    final inner = side == AxisDirection.right
        ? const RawCorners.only(
            topStart: RawCorner.none,
            bottomStart: RawCorner.none,
          )
        : const RawCorners.only(
            topEnd: RawCorner.none,
            bottomEnd: RawCorner.none,
          );
    return so.bounded(
      DecoratedBox(
        decoration: RawBoxDecoration(
          color: so.backgroundColor ?? t.surface,
          borderRadius: ledgerGivesCorners(so)
              ? ledgerRadiusOf(t, so, inner)
              : null,
          border: Border(
            left: side == AxisDirection.right ? rule : BorderSide.none,
            right: side == AxisDirection.left ? rule : BorderSide.none,
          ),
          boxShadow: so.lift(t.sheetShadow),
        ),
        child: SafeArea(
          left: side == AxisDirection.left,
          right: side == AxisDirection.right,
          child: RawScrollingBody(
            minChildHeight: ledgerFieldRoom(context),
            expand: true,
            top: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    LedgerChromeMetrics.gutter,
                    LedgerSpacing.s16,
                    LedgerChromeMetrics.gutter,
                    LedgerSpacing.s12,
                  ),
                  child: LedgerSheetHead(
                    title: ledgerText(
                      title,
                      style: so.textStyleOver(t.sheetTitle),
                    ),
                    close: LedgerIconButton.outlined(
                      const LedgerRoleGlyph(RawGlyph.close, LucideIcons.x),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      size: LedgerIconButtonSize.small,
                      tapAlignment: AlignmentDirectional.centerEnd,
                      onPressed:
                          onClose ?? () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
                SizedBox(height: 1, child: ColoredBox(color: t.hairline)),
              ],
            ),
            bottom: foot.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 1, child: ColoredBox(color: t.hairline)),
                      Padding(
                        padding: const EdgeInsets.all(
                          LedgerChromeMetrics.gutter,
                        ),
                        child: LedgerSheetShell.footOf(foot),
                      ),
                    ],
                  ),
            child: Padding(
              padding:
                  so.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: LedgerChromeMetrics.gutter,
                    vertical: LedgerSpacing.s20,
                  ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// Opens a sheet over the whole app. The result is the value it is closed
  /// with, or null.
  ///
  /// It comes in from [edge] and is [width] wide, on a phone at most the screen
  /// less 56. [foot] builds the buttons at the bottom.
  ///
  /// ```dart
  /// final applied = await LedgerSideSheet.show<bool>(context, title: 'Filters', builder: (context) => filters);
  /// ```
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required WidgetBuilder builder,
    List<Widget> Function(BuildContext context)? foot,
    RawSheetEdge edge = RawSheetEdge.end,
    double width = 400,
  }) {
    final navigator = LedgerHost.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push<T>(
      RawSideSheetRoute<T>(
        edge: edge,
        width: width,
        semanticLabel: title,
        builder: (sheetContext, sheet) => themes.wrap(
          Builder(
            builder: (context) => LedgerSideSheet(
              title: Text(title),
              side: sheet.side,
              onClose: sheet.close,
              foot: foot?.call(context) ?? const [],
              child: builder(context),
            ),
          ),
        ),
      ),
    );
  }
}
