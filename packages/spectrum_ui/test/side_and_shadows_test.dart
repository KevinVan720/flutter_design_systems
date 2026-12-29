// A style's side and its shadows reach every box: the width of the line, and
// shadows in place of the part's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

const _ink = Color(0xFF2C2C2C), _under = Color(0xFFE0409F);
const _side = BorderSide(color: _ink, width: 3);
const _shadow = BoxShadow(color: _under, offset: Offset(4, 4));
const _style = SpectrumStyle(
  side: WidgetStatePropertyAll(_side),
  shadows: WidgetStatePropertyAll([_shadow]),
);

final _theme = SpectrumThemeData.light().copyWith(
  buttonStyle: _style,
  actionButtonStyle: _style,
  textFieldStyle: _style,
  pickerStyle: _style,
  cardStyle: _style,
  segmentedStyle: _style,
);

/// The faces with the line of the style in [part].
Iterable<SpectrumFace> _rims(WidgetTester tester, Finder part) => tester
    .widgetList<SpectrumSurface>(
      find.descendant(
        of: part,
        matching: find.byType(SpectrumSurface),
        matchRoot: true,
      ),
    )
    .map((surface) => surface.face)
    .where((face) => face.line == _ink && face.lineWidth == 3);

void main() {
  final boxes = <String, (Widget, int)>{
    'button': (const SpectrumButton(onPressed: _none, child: Text('Send')), 1),
    'action button': (
      const SpectrumActionButton(onPressed: _none, child: Text('Edit')),
      1,
    ),
    'text field': (const SpectrumTextField(labelText: 'Name'), 1),
    'card': (const SpectrumCard(title: Text('Harbour film')), 1),
    // The track and the chosen piece, and no line round each word.
    'segmented control': (
      const SpectrumSegmentedControl<int>(
        segments: [
          SpectrumSegment(value: 0, label: 'Day'),
          SpectrumSegment(value: 1, label: 'Week'),
        ],
        value: 0,
        onChanged: _any,
      ),
      2,
    ),
  };
  for (final MapEntry(key: name, value: (part, count)) in boxes.entries) {
    testWidgets('$name has the side and the shadows', (tester) async {
      await show(tester, part, theme: _theme);
      final rims = _rims(tester, find.byWidget(part));
      expect(rims, hasLength(count));
      for (final face in rims) {
        expect(face.shadows, const [_shadow]);
        expect(face.lineOutside, isFalse);
      }
    });
  }

  testWidgets('a quiet button has no box to put them round', (tester) async {
    const part = SpectrumActionButton(
      onPressed: _none,
      quiet: true,
      child: Text('Edit'),
    );
    await show(tester, part, theme: _theme);
    expect(_rims(tester, find.byWidget(part)), isEmpty);
  });

  testWidgets('the line is 3 wide, the shadow round the box', (tester) async {
    // A tertiary card is clear: its shadow must not show through.
    const part = SpectrumCard(
      variant: SpectrumCardVariant.tertiary,
      title: Text('Harbour film'),
    );
    await show(tester, part, theme: _theme);
    final box = tester.getRect(
      find
          .descendant(
            of: find.byWidget(part),
            matching: find.byType(SpectrumSurface),
          )
          .first,
    );
    final y = box.center.dy.floorToDouble();
    expect(await pixel(tester, Offset(box.left + 1, y)), _ink);
    expect(await pixel(tester, Offset(box.left + 2.5, y)), _ink);
    expect(await pixel(tester, Offset(box.left + 6, y)), isNot(_ink));
    expect(await pixel(tester, Offset(box.left + 6, y)), isNot(_under));
    expect(await pixel(tester, Offset(box.right + 2, y)), _under);
  });
}

void _none() {}
void _any(int value) {}
