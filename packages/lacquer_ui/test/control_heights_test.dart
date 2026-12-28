import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

/// What one writes or chooses in is as high as a button:
/// [LacquerMetrics.controlHeight].
void main() {
  final parts = <String, Widget>{
    'text field': const LacquerTextField(semanticLabel: 'Name'),
    'select': LacquerSelect<int>(
      semanticLabel: 'Size',
      value: 1,
      onChanged: (_) {},
      items: const [LacquerSelectItem(value: 1, label: Text('One'))],
    ),
    'date picker': LacquerDatePicker(
      value: DateTime(2026, 11, 20),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: (_) {},
    ),
    'number field': LacquerNumberField(
      semanticLabel: 'Copies',
      value: 2,
      onChanged: (_) {},
    ),
    'tag field': LacquerTagInput<String>(
      semanticLabel: 'Labels',
      values: const [],
      onChanged: (_) {},
    ),
  };
  for (final height in [40.0, 44.0, 52.0]) {
    for (final MapEntry(key: name, value: part) in parts.entries) {
      testWidgets('a $name is $height high with such controls', (tester) async {
        final theme = LacquerThemeData.light();
        await tester.pumpWidget(
          LacquerApp(
            debugShowCheckedModeBanner: false,
            theme: theme.copyWith(
              metrics: theme.metrics.copyWith(controlHeight: height),
            ),
            home: Center(child: SizedBox(width: 320, child: part)),
          ),
        );
        expect(tester.getSize(find.byType(LacquerWell).first).height, height);
      });
    }
  }
}
