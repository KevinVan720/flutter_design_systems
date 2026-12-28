// Each place is a page of its own: it opens at its top, and the bar says it is
// the one that is open. Today and Time are built alike, and what was kept of the
// one was taken for the other's: Time opened as far down as Today had been
// scrolled, and on a phone Liquid Glass's bar went back to the tab that was left.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

const _w = StintWords();

/// From each place to each other one, in one walk from Today back to Today.
final _walk = [
  for (var step = 1; step < Place.tabs.length; step++)
    for (var i = 1; i <= Place.tabs.length; i++)
      Place.tabs[i * step % Place.tabs.length],
];

/// The lists the page scrolls in, from top to bottom.
Iterable<ScrollPosition> _lists(WidgetTester tester) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: find.byType(StintPane),
        matching: find.byType(Scrollable),
        skipOffstage: false,
      ),
    )
    .map((list) => list.position)
    .where((at) => at.axisDirection == AxisDirection.down)
    .where((at) => at.hasContentDimensions);

/// The places the app's bar or its side list shows as the open one.
Set<Place> _chosen() => {
  for (final node in find.semantics.byPredicate((_) => true).evaluate())
    if (node.getSemanticsData() case final data
        when data.flagsCollection.isSelected == Tristate.isTrue)
      for (final place in Place.tabs)
        if (RegExp(
          '^${RegExp.escape(_w.nameOf(place))}\\b',
          caseSensitive: false,
        ).hasMatch(data.label))
          place,
};

void main() {
  for (final look in looks) {
    for (final (device, size) in [
      ('phone', const Size(402, 874)),
      ('desktop', const Size(1440, 900)),
    ]) {
      testWidgets('$look, $device: each place is a page of its own', (
        tester,
      ) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch()),
        );
        await tester.pumpWidget(app!);
        Future<void> rest() async {
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
        }

        await rest();
        final host = tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host;
        var from = Place.today;
        for (final place in _walk) {
          for (final list in _lists(tester).toList()) {
            list.jumpTo(math.min(300, list.maxScrollExtent));
          }
          await tester.pump();
          await host.currentState!.go(place);
          await rest();
          final way = '${from.name} to ${place.name}';
          // A side list marks the open project or chat in place of theirs.
          expect(
            _chosen(),
            device == 'phone' ? {place} : anyOf(isEmpty, {place}),
            reason: '$way: the open place',
          );
          // A wide window opens a chat with the places, at its last words, and
          // in Retro Desktop that stays there in a window of its own.
          if (place != Place.chats &&
              (look != 'retro_desktop' || device == 'phone')) {
            expect(
              _lists(tester).where((list) => list.pixels > 0),
              isEmpty,
              reason: '$way: at its top',
            );
          }
          from = place;
        }
        expect(tester.takeException(), isNull);
        semantics.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
