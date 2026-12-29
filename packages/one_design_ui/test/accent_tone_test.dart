import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

void main() {
  testWidgets(
    'a tag and a badge in the accent take the accent the app has set',
    (tester) async {
      const green = Color(0xFF0B7A3B);
      for (final (part, words) in [
        (const OneTag(label: Text('Now'), tone: OneTone.accent), green),
        (
          const OneBadge(label: '3', tone: OneTone.accent),
          const Color(0xFFFFFFFF),
        ),
      ]) {
        await show(tester, part, feel: const OneFeel(accent: green));
        final text = find.descendant(
          of: find.byWidget(part),
          matching: find.byType(RichText),
        );
        expect(tester.widget<RichText>(text).text.style!.color, words);
        final piece = tester.widget<OneSurface>(
          find
              .descendant(
                of: find.byWidget(part),
                matching: find.byType(OneSurface),
              )
              .first,
        );
        expect(piece.face.fill.withValues(alpha: 1), green);
      }
    },
  );
}
