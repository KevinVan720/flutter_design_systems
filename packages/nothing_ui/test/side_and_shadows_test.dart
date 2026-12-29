// A style's side and its shadows reach every box: the width of the line, and
// shadows in place of the part's own. What has no box takes neither.
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

const _ink = Color(0xFF7A1FA2), _under = Color(0xFF00A5C8);
const _side = BorderSide(color: _ink, width: 3);
const _shadow = BoxShadow(color: _under, offset: Offset(5, 5));
const _style = NothingStyle(
  side: WidgetStatePropertyAll(_side),
  shadows: WidgetStatePropertyAll([_shadow]),
);

final _theme = NothingThemeData.light().copyWith(
  bannerStyle: _style,
  buttonStyle: _style,
  calendarStyle: _style,
  cardStyle: _style,
  checkboxStyle: _style,
  chipStyle: _style,
  iconButtonStyle: _style,
  linkStyle: _style,
  listTileStyle: _style,
  radioStyle: _style,
  segmentedStyle: _style,
  selectStyle: _style,
  tagStyle: _style,
  textFieldStyle: _style,
);

/// The faces with the line of the style in [part].
List<NothingFace> _rims(WidgetTester tester, Finder part) => [
  for (final surface in tester.widgetList<NothingSurface>(
    find.descendant(
      of: part,
      matching: find.byType(NothingSurface),
      matchRoot: true,
    ),
  ))
    if (surface.face.rim == _side) surface.face,
];

void main() {
  final boxes = <String, Widget>{
    'button': const NothingButton(onPressed: _none, child: Text('Send')),
    'main button': const NothingButton.primary(
      onPressed: _none,
      child: Text('Send'),
    ),
    'banner': const NothingBanner(message: Text('Sync is paused')),
    'card': const NothingCard(child: Text('Harbour film')),
    'chip': const NothingChip(label: Text('Late')),
    'tag': const NothingTag(label: Text('Late')),
    'field': const NothingTextField(hintText: 'Name'),
    'checkbox': const NothingCheckbox(value: true, onChanged: _any),
    'radio button': const NothingRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: _any,
    ),
    'select': const NothingSelect<int>(
      items: [NothingSelectItem(value: 1, label: 'Room 1')],
      value: 1,
      onChanged: _any,
    ),
    'segments': const NothingSegmentedButton<int>(
      segments: [
        NothingSegment(value: 0, label: 'Day'),
        NothingSegment(value: 1, label: 'Week'),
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
    'button of words': const NothingButton.text(
      onPressed: _none,
      child: Text('Send'),
    ),
    'plain icon button': const NothingIconButton.plain(
      onPressed: _none,
      icon: NothingIcon(NothingIcons.close),
      semanticLabel: 'Close',
    ),
    'link': const NothingLink(onPressed: _none, child: Text('More')),
    'row': const NothingListTile(title: Text('Harbour film'), onTap: _none),
    'calendar': NothingCalendar(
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
    const part = NothingButton.text(
      onPressed: _none,
      style: _style,
      child: Text('Send'),
    );
    await show(tester, part);
    expect(_rims(tester, find.byWidget(part)), hasLength(1));
  });

  testWidgets('the line is 3 wide, the shadow round the box', (tester) async {
    const part = NothingCard(
      style: NothingStyle(
        side: WidgetStatePropertyAll(_side),
        shadows: WidgetStatePropertyAll([_shadow]),
        // Clear: the shadow must not show through it.
        backgroundColor: WidgetStatePropertyAll(Color(0x00FFFFFF)),
      ),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: NothingThemeData.light());
    final box = tester.getRect(find.byWidget(part));
    final y = box.center.dy.floorToDouble();
    Future<Color> at(double x) => pixel(tester, Offset(x, y));
    expect(await at(box.left + 0.5), _ink);
    expect(await at(box.left + 2.5), _ink);
    expect(await at(box.left + 6.5), isNot(anyOf(_ink, _under)));
    expect(await at(box.right + 2.5), _under);
  });

  testWidgets('a field in use and one in error keep their colour', (
    tester,
  ) async {
    Future<Color> line({String? errorText, bool focused = false}) async {
      await show(
        tester,
        NothingTextField(errorText: errorText, autofocus: focused),
        theme: _theme,
      );
      await tester.pump(const Duration(milliseconds: 400));
      return tester
          .widgetList<NothingSurface>(find.byType(NothingSurface))
          .map((surface) => surface.face.rim)
          .nonNulls
          .single
          .color;
    }

    expect(await line(), _ink);
    expect(await line(errorText: 'At most 8 letters'), isNot(_ink));
    await tester.pumpWidget(const SizedBox());
    expect(await line(focused: true), isNot(_ink));
  });

  testWidgets('a side of no style takes the line away', (tester) async {
    const part = NothingCard(
      style: NothingStyle(side: WidgetStatePropertyAll(BorderSide.none)),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: NothingThemeData.light());
    final face = tester
        .widget<NothingSurface>(
          find
              .descendant(
                of: find.byWidget(part),
                matching: find.byType(NothingSurface),
              )
              .first,
        )
        .face;
    expect(face.rim, BorderSide.none);
  });
}

void _none() {}
void _any(Object? value) {}
