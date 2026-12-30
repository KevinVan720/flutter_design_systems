import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCorner;

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/face.dart';
import '../../parts/footer_band.dart';
import '../../parts/measure.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// A bar at the bottom of a page with a [summary], such as a total, and the
/// main button of the page.
///
/// In the `footer` of a [FrostedScaffold] it uses the bar of glass there;
/// elsewhere it draws its own, or with [floating] a card. Where the space is
/// narrow or the text large, the summary is above the button. While it is
/// [busy] the button says "Working…" and can't be pressed.
///
/// ```dart
/// FrostedActionBar(summary: Text('\$500.00'), detail: Text('To Maren Holt · arrives Thursday'), label: Text('Transfer'), onPressed: transfer)
/// ```
class FrostedActionBar extends StatelessWidget {
  /// A bar with a button.
  const FrostedActionBar({
    required this.label,
    required this.onPressed,
    this.summary,
    this.detail,
    this.busy = false,
    this.floating = false,
    this.style,
    super.key,
  });

  /// The label of the button.
  final Widget label;

  /// Called when the button is pressed; null disables it.
  final VoidCallback? onPressed;

  /// A total, a number or a time.
  final Widget? summary;

  /// The text below the summary.
  final Widget? detail;

  /// Whether the action is running.
  final bool busy;

  /// Whether it is a floating card instead of a bar.
  final bool floating;

  /// Its style, over [FrostedComponentThemes.actionBar], for its surface, its
  /// size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.actionBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final scaled =
        MediaQuery.textScalerOf(context).scale(1) >=
        FrostedChromeMetrics.actionBarStackScale;
    // Busy, the act keeps its full strength and takes no press or focus: a
    // disabled pill's dim put "Working…" under 4.5:1 (law 8), and the act
    // is at work, not unavailable.
    final act = Semantics(
      liveRegion: busy,
      child: IgnorePointer(
        ignoring: busy,
        child: ExcludeFocus(
          excluding: busy,
          child: FrostedButton(
            expand: summary == null,
            onPressed: busy ? _atWork : onPressed,
            child: busy
                ? Text(FrostedLocalizations.of(context).working)
                : label,
          ),
        ),
      ),
    );
    final words = summary == null
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              frostedText(
                context,
                summary!,
                t.textTheme.amount.tabular,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (detail != null)
                frostedText(context, detail!, t.textTheme.bodyMedium),
            ],
          );
    final content = LayoutBuilder(
      builder: (context, box) {
        // From 600 wide the lone act keeps a button's measure at the bar's
        // end, rather than running across it.
        if (words == null) {
          return MediaQuery.sizeOf(context).width >= frostedMeasureFrom
              ? Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: act,
                )
              : act;
        }
        if (scaled || box.maxWidth < FrostedChromeMetrics.actionBarStackWidth) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.actionBarGap,
            children: [words, act],
          );
        }
        return Row(
          spacing: FrostedChromeMetrics.actionBarGap,
          children: [
            Expanded(child: words),
            act,
          ],
        );
      },
    );
    if (floating) {
      return FrostedBottomStand(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            FrostedChromeMetrics.tabBarSide,
            0,
            FrostedChromeMetrics.tabBarSide,
            math.max(FrostedChromeMetrics.tabBarBottom, inset),
          ),
          child: FrostedGlass(
            material: FrostedMaterial.bar,
            radius: BorderRadius.circular(
              t.corner(RawCorner.extraLarge, FrostedCorners.r22),
            ),
            edge: t.glass.edge,
            sheen: t.glass.rim,
            shadows: t.shadows.tile,
            padding: const EdgeInsets.symmetric(
              horizontal: FrostedChromeMetrics.actionBarSide,
              vertical: FrostedChromeMetrics.actionBarTop,
            ),
            child: content,
          ),
        ),
      );
    }
    // In a screen's footer the screen draws the band; the bar is its content.
    if (FrostedFooterBand.around(context)) return content;
    // Docked, it stands on the footer's glass, the page passing under it.
    return FrostedBottomStand(
      child: FrostedFootGlass(
        padding: EdgeInsets.fromLTRB(
          FrostedChromeMetrics.actionBarSide,
          FrostedChromeMetrics.actionBarTop,
          FrostedChromeMetrics.actionBarSide,
          math.max(FrostedChromeMetrics.actionBarTop, inset),
        ),
        child: FrostedFooterBand(child: content),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('summary', summary, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('detail', detail, defaultValue: null))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'));
  }
}

// What the act does while it is at work: nothing (it takes no press then).
void _atWork() {}
