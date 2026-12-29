import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

void main() {
  testWidgets(
    'a tag and a badge in the accent take the accent the app has set',
    (tester) async {
      const green = Color(0xFF0B7A3B);
      for (final (part, words) in [
        (const HyperTag(label: Text('Now'), tone: HyperTone.accent), green),
        (
          const HyperBadge(label: '3', tone: HyperTone.accent),
          const Color(0xFFFFFFFF),
        ),
      ]) {
        await show(tester, part, feel: const HyperFeel(accent: green));
        final text = find.descendant(
          of: find.byWidget(part),
          matching: find.byType(RichText),
        );
        expect(tester.widget<RichText>(text).text.style!.color, words);
        final piece = tester.widget<HyperSurface>(
          find
              .descendant(
                of: find.byWidget(part),
                matching: find.byType(HyperSurface),
              )
              .first,
        );
        expect(piece.face.fill.withValues(alpha: 1), green);
      }
    },
  );
}
