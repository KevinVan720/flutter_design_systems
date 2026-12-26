// A row's handle in a hand-ordered list is its dots alone until the pointer, a
// finger or the focus comes to it, and stays a finger wide. A check box is as
// large as a radio, and as easy to press as before.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/parts/latch.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  setUpAll(streamlineLoadFonts);

  testWidgets('a handle shows its key only when it is touched', (tester) async {
    await tester.pumpWidget(
      StreamlineApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: StreamlineReorderableList<String>(
              items: const ['Fieldwork', 'Review'],
              onReorder: (_, _) {},
              labelOf: (item) => item,
            ),
          ),
        ),
      ),
    );
    final colors = StreamlineTheme.of(tester.element(find.text('Review')))
        .colors;
    final dots = find.byWidgetPredicate(
      (widget) =>
          widget is StreamlineIcon && widget.icon == StreamlineIcons.dragHandle,
    );
    Color? ink(int row) =>
        tester.widgetList<StreamlineIcon>(dots).elementAt(row).color;

    expect(ink(0), colors.inkSoft);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(dots.first));
    await tester.pumpAndSettle();
    expect(ink(0), colors.onNeutral);
    expect(ink(1), colors.inkSoft);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(ink(0), colors.inkSoft);
  });

  testWidgets('a check box stands level with a radio', (tester) async {
    var checked = false;
    await tester.pumpWidget(
      StreamlineApp(
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamlineCheckbox(
                value: checked,
                onChanged: (value) => checked = value!,
                label: const Text('Insurance'),
              ),
              RadioGroup<int>(
                groupValue: 1,
                onChanged: (_) {},
                child: const StreamlineRadio(value: 1, label: Text('Economy')),
              ),
              StreamlineCheckbox(
                value: true,
                onChanged: (_) {},
                semanticLabel: 'Alone',
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(LatchFace).first), const Size(28, 28));
    expect(
      tester.getTopLeft(find.text('Insurance')).dx,
      tester.getTopLeft(find.text('Economy')).dx,
    );
    final row = tester.getRect(find.byType(StreamlineCheckbox).first);
    expect(row.height, greaterThanOrEqualTo(44));
    expect(
      tester.getSize(find.byType(StreamlineCheckbox).last),
      const Size(44, 44),
    );
    await tester.tapAt(row.topLeft + const Offset(2, 2));
    expect(checked, isTrue);
  });
}
