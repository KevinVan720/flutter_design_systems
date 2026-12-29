// The ring round a column's first card is whole: the cards scroll in a box that
// begins as far over it as the ring reaches.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  testWidgets("a column's first card has room for its ring", (tester) async {
    await tester.pumpWidget(
      ExpressiveApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: 220,
            child: ExpressiveBoard<String>(
              columns: const [
                RawBoardColumn(
                  id: 'todo',
                  label: 'To do',
                  items: ['Write', 'Call', 'Print', 'Post'],
                ),
              ],
              labelOf: (item) => item,
              onMove: (_) {},
              itemBuilder: (context, item) =>
                  SizedBox(height: 60, child: Text(item)),
            ),
          ),
        ),
      ),
    );
    final board = tester.getRect(find.byType(ExpressiveBoard<String>));
    // The card's own space over its words.
    final card = tester.getRect(find.text('Write')).top - ExpressiveSpacing.s12;
    final list = tester.getRect(find.byType(Viewport).last);
    expect(
      card - list.top,
      greaterThanOrEqualTo(
        ExpressiveFocusRing.offset + ExpressiveFocusRing.thickness,
      ),
    );
    // It stands where Material's spaces put it, whatever the ring needs.
    expect(card - board.top, ExpressiveSpacing.s48 + ExpressiveSpacing.s4);
  });
}
