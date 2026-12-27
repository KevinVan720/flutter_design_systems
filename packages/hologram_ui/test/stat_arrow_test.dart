// The arrow beside a stat's change is drawn as an icon: Sora has no arrows, and a browser shows an empty box for a
// letter its typeface does not have.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawStatTrend;

import 'support.dart';

void main() {
  setUpAll(loadSora);

  for (final (trend, icon) in [
    (RawStatTrend.up, LucideIcons.arrowUp),
    (RawStatTrend.down, LucideIcons.arrowDown),
    (RawStatTrend.flat, LucideIcons.arrowRight),
  ]) {
    testWidgets('a change going ${trend.name} has its arrow as an icon', (
      tester,
    ) async {
      await pumpHost(
        tester,
        SizedBox(
          width: 200,
          child: HologramStat(
            label: 'Week total',
            value: '15h 45m',
            change: '1h 15m',
            trend: trend,
            comparison: 'vs the week before',
          ),
        ),
      );
      expect(find.byIcon(icon), findsOneWidget);
      expect(find.textContaining(RegExp('[\u2190-\u21ff]')), findsNothing);
      // The change stays one piece beside its arrow, on one line.
      final arrow = tester.getRect(find.byIcon(icon));
      final change = tester.getRect(find.textContaining('1h 15m'));
      expect(arrow.right, lessThanOrEqualTo(change.left));
      expect((arrow.center.dy - change.center.dy).abs(), lessThan(1.5));
    });
  }
}
