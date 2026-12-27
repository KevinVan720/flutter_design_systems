import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a bank of keys, a field and a button stand at one height', (
    tester,
  ) async {
    const style = StreamlineStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 46)),
    );
    const options = [
      StreamlineToggleOption(value: 0, label: 'Board'),
      StreamlineToggleOption(value: 1, label: 'List'),
    ];
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreamlineSegmentedButton(
              options: options,
              value: 0,
              onChanged: (_) {},
              style: style,
            ),
            StreamlineToggleGroup(
              options: options,
              selected: const {0},
              onSelectionChanged: (_) {},
              style: style,
            ),
            const StreamlineTextField(style: style),
            // Without one it keeps its own.
            StreamlineSegmentedButton(
              options: options,
              value: 0,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    double height(Finder part) => tester.getSize(part).height;
    expect(height(find.byType(StreamlineSegmentedButton<int>).first), 46);
    expect(height(find.byType(StreamlineToggleGroup<int>)), 46);
    expect(height(find.byType(StreamlineTextField)), 46);
    expect(height(find.byType(StreamlineSegmentedButton<int>).last), 60);
    expect(tester.takeException(), isNull);
  });
}
