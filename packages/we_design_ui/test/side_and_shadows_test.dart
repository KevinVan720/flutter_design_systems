// A style's side and its shadows reach every box: the width of the line, and
// shadows in place of the part's own. What has no box takes neither.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

const _ink = Color(0xFF7A1FA2), _under = Color(0xFF00A5C8);
const _side = BorderSide(color: _ink, width: 3);
const _shadow = BoxShadow(color: _under, offset: Offset(5, 5));
const _style = WeStyle(
  side: WidgetStatePropertyAll(_side),
  shadows: WidgetStatePropertyAll([_shadow]),
);

final _theme = WeThemeData.light().copyWith(
  bannerStyle: _style,
  buttonStyle: _style,
  calendarStyle: _style,
  cardStyle: _style,
  chipStyle: _style,
  iconButtonStyle: _style,
  linkStyle: _style,
  listTileStyle: _style,
  meterStyle: _style,
  segmentedStyle: _style,
  selectStyle: _style,
  tagStyle: _style,
  textFieldStyle: _style,
);

/// The faces with the line of the style in [part].
List<WeFace> _rims(WidgetTester tester, Finder part) => [
  for (final surface in tester.widgetList<WeSurface>(
    find.descendant(
      of: part,
      matching: find.byType(WeSurface),
      matchRoot: true,
    ),
  ))
    if (surface.face.rim == _side) surface.face,
];

void main() {
  final boxes = <String, Widget>{
    'button': const WeButton(onPressed: _none, child: Text('Send')),
    'main button': const WeButton.primary(
      onPressed: _none,
      child: Text('Send'),
    ),
    'banner': const WeBanner(message: Text('Sync is paused')),
    'card': const WeCard(child: Text('Harbour film')),
    'chip': const WeChip(label: Text('Late')),
    'tag': const WeTag(label: Text('Late')),
    'field': const WeTextField(hintText: 'Name'),
    'select': const WeSelect<int>(
      items: [WeSelectItem(value: 1, label: 'Room 1')],
      value: 1,
      onChanged: _any,
    ),
    'segments': const WeSegmentedButton<int>(
      segments: [
        WeSegment(value: 0, label: 'Day'),
        WeSegment(value: 1, label: 'Week'),
      ],
      value: 0,
      onChanged: _any,
    ),
  };
  for (final MapEntry(key: name, value: part) in boxes.entries) {
    testWidgets('$name has the side and the shadows', (tester) async {
      await show(tester, part, theme: _theme);
      final rims = _rims(tester, find.byWidget(part));
      expect(rims, hasLength(1));
      expect(rims.single.shadows, const [_shadow]);
    });
  }

  final bare = <String, Widget>{
    'button of words': const WeButton.text(
      onPressed: _none,
      child: Text('Send'),
    ),
    'plain icon button': const WeIconButton(
      onPressed: _none,
      icon: WeIcon(WeIcons.close),
      semanticLabel: 'Close',
    ),
    'meter': const WeMeter(value: 0.4, semanticLabel: 'Seats'),
    'link': const WeLink(onPressed: _none, child: Text('More')),
    'row': const WeListTile(title: Text('Harbour film'), onTap: _none),
    'calendar': WeCalendar(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      currentDate: DateTime(2026, 6, 16),
      selectedDate: DateTime(2026, 6, 18),
      onDateChanged: _any,
    ),
  };
  for (final MapEntry(key: name, value: part) in bare.entries) {
    testWidgets('$name takes neither from the theme', (tester) async {
      await show(tester, part, theme: _theme);
      expect(_rims(tester, find.byWidget(part)), isEmpty);
    });
  }

  testWidgets('a button of words with a style of its own has both', (
    tester,
  ) async {
    const part = WeButton.text(
      onPressed: _none,
      style: _style,
      child: Text('Send'),
    );
    await show(tester, part);
    expect(_rims(tester, find.byWidget(part)), hasLength(1));
  });

  testWidgets('the line is 3 wide, the shadow round the box', (tester) async {
    const part = WeCard(
      style: WeStyle(
        side: WidgetStatePropertyAll(_side),
        shadows: WidgetStatePropertyAll([_shadow]),
        // Clear: the shadow must not show through it.
        backgroundColor: WidgetStatePropertyAll(Color(0x00FFFFFF)),
      ),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: WeThemeData.light());
    final box = tester.getRect(find.byWidget(part));
    final y = box.center.dy.floorToDouble();
    Future<Color> at(double x) => pixel(tester, Offset(x, y));
    expect(await at(box.left + 0.5), _ink);
    expect(await at(box.left + 2.5), _ink);
    expect(await at(box.left + 6.5), isNot(anyOf(_ink, _under)));
    expect(await at(box.right + 2.5), _under);
  });

  testWidgets('a side of no style takes the line away', (tester) async {
    const part = WeCard(
      style: WeStyle(side: WidgetStatePropertyAll(BorderSide.none)),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: WeThemeData.light());
    final face = tester
        .widget<WeSurface>(
          find
              .descendant(
                of: find.byWidget(part),
                matching: find.byType(WeSurface),
              )
              .first,
        )
        .face;
    expect(face.rim, BorderSide.none);
  });
}

void _none() {}
void _any(Object? value) {}
