import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets("a part keeps its Text's own lines and overflow", (tester) async {
    const said =
        'Three tasks are due tomorrow. The map comes first: Sam needs it back '
        'by noon, and the printer needs the files by four';
    Future<double> high(Text words) async {
      await tester.pumpWidget(
        ApplianceApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: ApplianceListTile(
                title: const Text('Pin'),
                subtitle: words,
              ),
            ),
          ),
        ),
      );
      return tester.getSize(find.text(said)).height;
    }

    final all = await high(const Text(said));
    final one = await high(
      const Text(said, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    expect(one, lessThan(all / 2));
    final drawn = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(said), matching: find.byType(RichText)),
    );
    expect(drawn.didExceedMaxLines, isTrue);
    expect(drawn.overflow, TextOverflow.ellipsis);
  });
}
