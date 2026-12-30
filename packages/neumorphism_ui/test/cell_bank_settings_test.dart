// A component copied from the package before 5.10.1 gives its cell bank a shape or corners by themselves: they hold
// beside the style that says both now.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_parts.dart';

const _cut = BeveledRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(6)),
);

Future<OutlinedBorder> _outline(
  WidgetTester tester, {
  OutlinedBorder? shape,
  RawCorners? corners,
}) async {
  late OutlinedBorder bank;
  Widget cell() => Builder(
    builder: (context) {
      bank =
          (NeumorphicCellScope.of(context).border as NeumorphicCellBorder).bank;
      return const SizedBox();
    },
  );
  await tester.pumpWidget(
    NeumorphicApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: NeumorphicCellBank(
            selected: 0,
            minCellWidth: 60,
            contentHeight: (_) => 20,
            shape: shape,
            corners: corners,
            children: [cell(), cell()],
          ),
        ),
      ),
    ),
  );
  return bank;
}

void main() {
  testWidgets('a shape given by itself is the bank\'s', (tester) async {
    expect(await _outline(tester, shape: _cut), _cut);
  });

  testWidgets('corners given by themselves are the bank\'s', (tester) async {
    final own = await _outline(tester);
    final square = await _outline(
      tester,
      corners: const RawCorners.all(RawCorner.none),
    );
    expect(square, isNot(own));
    const box = Rect.fromLTWH(0, 0, 300, 48);
    expect(square.getOuterPath(box).contains(const Offset(1, 1)), isTrue);
    expect(own.getOuterPath(box).contains(const Offset(1, 1)), isFalse);
  });
}
