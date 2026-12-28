// What someone types into a date or a time is the date or the time the app
// gets: over an old value and none, with the separators and without, from a
// keyboard and pasted.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _segment(BuildContext context, RawDateSegmentDetails details) =>
    SizedBox(
      width: 48,
      height: 48,
      child: Text(details.text, key: ValueKey(details.type)),
    );

enum _Kind { date, time, dateTime }

/// A field that keeps what it says, and lists all it has said.
class _Host<T> extends StatefulWidget {
  const _Host(
    this.kind,
    this.value, {
    this.locale = const Locale('en'),
    this.h24,
    this.firstDate,
    this.lastDate,
    this.today,
  });

  final _Kind kind;
  final T? value;
  final Locale locale;
  final bool? h24;
  final DateTime? firstDate, lastDate, today;

  @override
  State<_Host<T>> createState() => _HostState<T>();
}

class _HostState<T> extends State<_Host<T>> {
  late T? value = widget.value;
  final List<T?> told = [];

  void _tell(Object? next) => setState(() {
    told.add(next as T?);
    value = next;
  });

  void set(T? next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) => Localizations(
    locale: widget.locale,
    delegates: const [
      RawWidgetsLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    child: Align(
      alignment: Alignment.topLeft,
      child: switch (widget.kind) {
        _Kind.date => RawDateField(
          value: value as DateTime?,
          onChanged: _tell,
          autofocus: true,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.today,
          segmentBuilder: _segment,
        ),
        _Kind.time => RawTimeField(
          value: value as RawTimeOfDay?,
          onChanged: _tell,
          autofocus: true,
          alwaysUse24HourFormat: widget.h24,
          segmentBuilder: _segment,
        ),
        _Kind.dateTime => RawDateTimeField(
          value: value as DateTime?,
          onChanged: _tell,
          autofocus: true,
          alwaysUse24HourFormat: widget.h24,
          segmentBuilder: _segment,
        ),
      },
    ),
  );
}

_HostState<T> _host<T>(WidgetTester tester) =>
    tester.state<_HostState<T>>(find.byType(_Host<T>));

/// Types [text] key by key, as a person does; a tab is the Tab key.
Future<void> _type(WidgetTester tester, String text) async {
  for (final character in text.split('')) {
    if (character == '\t') {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    } else {
      await tester.sendKeyEvent(LogicalKeyboardKey.space, character: character);
    }
    await tester.pump();
  }
}

/// Gives the field [text] at once, as a phone's keyboard pastes it.
Future<void> _paste(WidgetTester tester, String text) async {
  final idle = tester.testTextInput.editingState!['text'] as String;
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: '$idle$text',
      selection: TextSelection.collapsed(offset: idle.length + text.length),
    ),
  );
  await tester.pump();
}

/// What the field holds once [text] is typed into it over [old].
Future<T?> _typed<T>(
  WidgetTester tester,
  _Kind kind,
  T? old,
  String text, {
  Locale locale = const Locale('en'),
  bool? h24,
  bool paste = false,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    harness(
      Column(
        children: [
          _Host<T>(kind, old, locale: locale, h24: h24),
          const Focus(child: SizedBox(width: 48, height: 48)),
        ],
      ),
    ),
  );
  await tester.pump();
  await (paste ? _paste : _type)(tester, text);
  return _host<T>(tester).value;
}

List<String> _drawn(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.byWidgetPredicate(
      (w) => w is Text && w.key is ValueKey<RawDateSegmentType>,
    ),
  ))
    text.data!,
];

/// Takes the focus out of the field.
Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus!.unfocus();
  await tester.pump();
  await tester.pump();
}

String? _focused() {
  final label = FocusManager.instance.primaryFocus?.debugLabel ?? '';
  return label.startsWith('date segment ') ? label.substring(13) : null;
}

void main() {
  group('a date', () {
    final old = DateTime(2025, 3, 15);

    // A part goes on by itself after its last digit; the separator typed then
    // belongs to it.
    for (final text in [
      '6/20/2026',
      '06/20/2026',
      '06202026',
      '6-20-2026',
      '6.20.2026',
      '6 / 20 / 2026',
      '6, 20, 2026',
      '06\t20\t2026',
      '6\t20\t2026',
    ]) {
      testWidgets('"${text.replaceAll('\t', ' Tab ')}", over an old date and '
          'over none', (tester) async {
        for (final value in [old, null]) {
          expect(
            await _typed(tester, _Kind.date, value, text),
            DateTime(2026, 6, 20),
          );
        }
      });
    }

    testWidgets('two separators keep the part between them', (tester) async {
      for (final (text, day) in [
        ('6//2026', DateTime(2026, 6, 15)),
        ('//2026', DateTime(2026, 3, 15)),
        ('/20/', DateTime(2025, 3, 20)),
        ('06\t\t2026', DateTime(2026, 6, 15)),
      ]) {
        expect(await _typed(tester, _Kind.date, old, text), day, reason: text);
      }
    });

    testWidgets('29 February, before the year is there', (tester) async {
      for (final value in [null, old, DateTime(2026, 1, 31)]) {
        for (final text in ['02292028', '2/29/2028']) {
          expect(
            await _typed(tester, _Kind.date, value, text),
            DateTime(2028, 2, 29),
            reason: '$text over $value',
          );
        }
      }
    });

    testWidgets('29 February to another leap year, by the year alone', (
      tester,
    ) async {
      expect(
        await _typed(tester, _Kind.date, DateTime(2024, 2, 29), '//2028'),
        DateTime(2028, 2, 29),
      );
      expect(
        await _typed(tester, _Kind.date, DateTime(2024, 2, 29), '//2027'),
        DateTime(2027, 2, 28),
      );
    });

    testWidgets('a day the month lacks is its last day, not another number', (
      tester,
    ) async {
      for (final (text, day) in [
        ('04/31/2026', DateTime(2026, 4, 30)),
        ('04312026', DateTime(2026, 4, 30)),
        ('2/30/2026', DateTime(2026, 2, 28)),
        ('02/31/2028', DateTime(2028, 2, 29)),
      ]) {
        for (final value in [null, old]) {
          expect(
            await _typed(tester, _Kind.date, value, text),
            day,
            reason: '$text over $value',
          );
        }
      }
      expect(
        await _typed(
          tester,
          _Kind.date,
          old,
          '2026/02/30',
          locale: const Locale('ja'),
        ),
        DateTime(2026, 2, 28),
      );
    });

    testWidgets('31 March over 30 April, the day in front', (tester) async {
      for (final text in ['31032026', '31.3.2026', '31. 3. 2026', '31.03.']) {
        expect(
          await _typed(
            tester,
            _Kind.date,
            DateTime(2026, 4, 30),
            text,
            locale: const Locale('de'),
          ),
          DateTime(2026, 3, 31),
          reason: text,
        );
      }
    });

    testWidgets('31 over 30 April waits for the month, and is 30 once the '
        'field is left or Enter is pressed', (tester) async {
      Future<void> type31() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          harness(
            _Host<DateTime>(
              _Kind.date,
              DateTime(2026, 4, 30),
              locale: const Locale('de'),
            ),
          ),
        );
        await tester.pump();
        await _type(tester, '31');
        expect(_drawn(tester), ['31', '4', '2026']);
        expect(_focused(), 'month');
      }

      await type31();
      await _leave(tester);
      expect(_drawn(tester), ['30', '4', '2026']);
      // Of the 3, and of the 30 once it is left; not of a 31 in between.
      expect(_host<DateTime>(tester).told, [
        DateTime(2026, 4, 3),
        DateTime(2026, 4, 30),
      ]);

      await type31();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_drawn(tester), ['30', '4', '2026']);
    });

    testWidgets('the app hears of no month 0', (tester) async {
      await _typed(tester, _Kind.date, DateTime(2026, 3, 8), '05');
      expect(_host<DateTime>(tester).told, [DateTime(2026, 5, 8)]);
      // Left at "0" it is empty, and "00" is still the start of a month.
      await _typed(tester, _Kind.date, DateTime(2026, 3, 8), '00');
      expect(_drawn(tester).first, '0');
      expect(_focused(), 'month');
      expect(_host<DateTime>(tester).told, isEmpty);
      await _type(tester, '7');
      expect(_host<DateTime>(tester).value, DateTime(2026, 7, 8));
    });

    testWidgets('no error while a year is half typed', (tester) async {
      await tester.pumpWidget(
        harness(
          _Host<DateTime>(
            _Kind.date,
            DateTime(2026, 3, 8),
            firstDate: DateTime(2020),
          ),
        ),
      );
      await tester.pump();
      String? hint() => tester
          .getSemantics(find.byType(RawDateField))
          .getSemanticsData()
          .hint;
      await _type(tester, '//202');
      expect(hint(), isEmpty);
      await _type(tester, '7');
      expect(hint(), isEmpty);
      await _type(tester, '1999');
      expect(hint(), isNotEmpty);
    });

    // ICU's window: 80 years back to 19 ahead of the field's today.
    testWidgets('a year of two digits is the one near today, inside the range '
        'of the field', (tester) async {
      final today = DateTime(2026, 12, 27);
      Future<DateTime?> left(
        String text, {
        DateTime? first,
        DateTime? last,
        Locale locale = const Locale('en'),
        LogicalKeyboardKey? key,
      }) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          harness(
            _Host<DateTime>(
              _Kind.date,
              null,
              locale: locale,
              firstDate: first,
              lastDate: last,
              today: today,
            ),
          ),
        );
        await tester.pump();
        await _type(tester, text);
        if (key == null) {
          await _leave(tester);
        } else {
          await tester.sendKeyEvent(key);
          await tester.pump();
        }
        return _host<DateTime>(tester).value;
      }

      expect(await left('6/20/27'), DateTime(2027, 6, 20));
      expect(_host<DateTime>(tester).told, [DateTime(2027, 6, 20)]);
      expect(await left('6/20/45'), DateTime(2045, 6, 20));
      expect(await left('6/20/46'), DateTime(1946, 6, 20));
      expect(await left('6/20/07'), DateTime(2007, 6, 20));
      expect(await left('6/20/00'), DateTime(2000, 6, 20));
      expect(await left('2/29/28'), DateTime(2028, 2, 29));
      // A date of birth, and a plan.
      expect(await left('6/20/27', last: today), DateTime(1927, 6, 20));
      expect(await left('6/20/64', first: today), DateTime(2064, 6, 20));
      // By Enter, by the arrow, and with the year in front.
      expect(
        await left('6/20/27', key: LogicalKeyboardKey.enter),
        DateTime(2027, 6, 20),
      );
      expect(
        await left('6/20/27', key: LogicalKeyboardKey.arrowUp),
        DateTime(2028, 6, 20),
      );
      expect(
        await left('27/6/20', locale: const Locale('ja')),
        DateTime(2027, 6, 20),
      );
      expect(
        await left('00/6/20', locale: const Locale('ja')),
        DateTime(2000, 6, 20),
      );
      // One digit, three and four are the year as typed.
      expect(await left('6/20/7'), DateTime(7, 6, 20));
      expect(await left('6/20/202'), DateTime(202, 6, 20));
      expect(await left('6/20/0027'), DateTime(27, 6, 20));
    });

    testWidgets('Backspace clears the part typing went on to, and an echo '
        'from the app that comes late changes nothing', (tester) async {
      await _typed(tester, _Kind.date, old, '6');
      expect(_focused(), 'day');
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(_drawn(tester), ['6', 'dd', '2025']);
      await _type(tester, '0');
      // The app says again what the field said last.
      _host<DateTime>(tester).set(DateTime(2025, 6, 15));
      await tester.pump();
      _host<DateTime>(tester).set(null);
      await tester.pump();
      await _type(tester, '7');
      expect(_host<DateTime>(tester).told.last, isNull);
    });

    testWidgets('Tab moves the focus where typing has not gone on by itself, '
        'and Shift+Tab always', (tester) async {
      await _typed(tester, _Kind.date, old, '\t');
      expect(_focused(), 'day');
      await _type(tester, '20');
      expect(_focused(), 'year');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _type(tester, '\t');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(_focused(), 'day');
      await _type(tester, '20\t');
      expect(_focused(), 'year', reason: 'this Tab belongs to the 20');
      await _type(tester, '\t');
      expect(_focused(), isNull, reason: 'the next one leaves the field');
    });

    testWidgets('pasted, it is taken whole or not at all', (tester) async {
      for (final (text, day) in [
        ('6/20/2026', DateTime(2026, 6, 20)),
        ('06/20/2026 ', DateTime(2026, 6, 20)),
        ('06202026', DateTime(2026, 6, 20)),
        // Another order, or no date.
        ('2026-06-20', old),
        ('20.06.2026', old),
        ('6/20/26', DateTime(2026, 6, 20)),
        ('hello', old),
        ('6/20/2026/7', old),
      ]) {
        expect(
          await _typed(tester, _Kind.date, old, text, paste: true),
          day,
          reason: text,
        );
      }
      // From wherever the focus is.
      await _typed(tester, _Kind.date, old, '//');
      await _paste(tester, '6/20/2026');
      expect(_host<DateTime>(tester).value, DateTime(2026, 6, 20));
      expect(_host<DateTime>(tester).told, hasLength(1));
      expect(_focused(), 'year');
    });
  });

  group('a time', () {
    const old = RawTimeOfDay(hour: 9, minute: 45);

    testWidgets('12 hours, over an old time and over none', (tester) async {
      for (final (text, hour, minute) in [
        ('6:30 PM', 18, 30),
        ('06:30 PM', 18, 30),
        ('0630p', 18, 30),
        ('6:30pm', 18, 30),
        ('6:30 p.m.', 18, 30),
        ('6.30 am', 6, 30),
        ('6:5PM', 18, 5),
        ('6\t30\tp', 18, 30),
        ('12:30 AM', 0, 30),
        ('12:30 PM', 12, 30),
        ('1:05 a', 1, 5),
      ]) {
        for (final value in [old, null]) {
          expect(
            await _typed(tester, _Kind.time, value, text),
            RawTimeOfDay(hour: hour, minute: minute),
            reason: '$text over $value',
          );
        }
      }
    });

    testWidgets('a whole word for AM or PM', (tester) async {
      for (final (text, locale, hour) in [
        // Greek's AM ends on the letter PM starts with.
        ('9:05 \u{3C0}.\u{3BC}.', 'el', 9),
        ('9:05 \u{3BC}.\u{3BC}.', 'el', 21),
        ('9:05 PG', 'ms', 9),
        ('9:05 P/M', 'ms', 21),
        ('9/05/P/M', 'ms', 21),
        ('\u{C624}\u{C804} 9:05', 'ko', 9),
        ('\u{C624}\u{D6C4} 9:05', 'ko', 21),
      ]) {
        for (final value in [old, null]) {
          expect(
            await _typed(
              tester,
              _Kind.time,
              value,
              text,
              locale: Locale(locale),
            ),
            RawTimeOfDay(hour: hour, minute: 5),
            reason: '$text over $value',
          );
        }
      }
    });

    testWidgets('the 24 hours of the day on a 12-hour clock', (tester) async {
      for (final (text, hour, minute) in [
        ('18:30', 18, 30),
        ('1830', 18, 30),
        ('13:05', 13, 5),
        ('20:30', 20, 30),
        ('23:59', 23, 59),
        ('00:30', 0, 30),
      ]) {
        for (final value in [old, null]) {
          expect(
            await _typed(tester, _Kind.time, value, text),
            RawTimeOfDay(hour: hour, minute: minute),
            reason: '$text over $value',
          );
        }
      }
    });

    testWidgets('24 hours', (tester) async {
      for (final (text, hour, minute) in [
        ('6:30', 6, 30),
        ('06:30', 6, 30),
        ('0630', 6, 30),
        ('18:30', 18, 30),
        ('20.5', 20, 5),
        ('00:00', 0, 0),
      ]) {
        for (final value in [old, null]) {
          expect(
            await _typed(tester, _Kind.time, value, text, h24: true),
            RawTimeOfDay(hour: hour, minute: minute),
            reason: '$text over $value',
          );
        }
      }
    });

    testWidgets('the app hears of no hour 0 on a 12-hour clock', (
      tester,
    ) async {
      await _typed(tester, _Kind.time, old, '05');
      expect(_host<RawTimeOfDay>(tester).told, [
        const RawTimeOfDay(hour: 5, minute: 45),
      ]);
    });

    testWidgets('pasted, it is taken whole or not at all', (tester) async {
      for (final (text, time) in [
        ('6:30 PM', const RawTimeOfDay(hour: 18, minute: 30)),
        ('18:30', const RawTimeOfDay(hour: 18, minute: 30)),
        ('6:75 PM', old),
        ('6/20/2026', old),
      ]) {
        expect(
          await _typed(tester, _Kind.time, old, text, paste: true),
          time,
          reason: text,
        );
      }
    });
  });

  group('a date with a time', () {
    final old = DateTime(2025, 3, 15, 9, 45);

    testWidgets('typing goes on from the year to the hour', (tester) async {
      for (final text in [
        '6/20/2026 6:30 PM',
        '06/20/2026, 06:30 PM',
        '062020260630p',
        '06202026\t0630p',
        '6\t20\t2026\t6\t30\tp',
        '6/20/2026 18:30',
        '6/20/26 6:30 PM',
      ]) {
        for (final value in [old, null]) {
          expect(
            await _typed(tester, _Kind.dateTime, value, text),
            DateTime(2026, 6, 20, 18, 30),
            reason: '$text over $value',
          );
        }
      }
    });

    testWidgets('a Backspace in an empty hour goes back to the year', (
      tester,
    ) async {
      await _typed<DateTime>(tester, _Kind.dateTime, null, '6/20/2027');
      expect(_focused(), 'hour');
      for (final part in ['year', 'year']) {
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pump();
        expect(_focused(), part);
      }
      await _type(tester, '2026 6:30p');
      expect(_host<DateTime>(tester).value, DateTime(2026, 6, 20, 18, 30));
    });

    testWidgets('pasted, both parts or neither', (tester) async {
      for (final (text, value) in [
        ('6/20/2026 6:30 PM', DateTime(2026, 6, 20, 18, 30)),
        ('6/20/2026, 18:30', DateTime(2026, 6, 20, 18, 30)),
        ('6/20/2026', DateTime(2026, 6, 20, 9, 45)),
        ('6/20/2026 6:75 PM', old),
        ('2026-06-20 18:30', old),
        ('26-06-20', old),
        ('6/20/26 6:30 PM', DateTime(2026, 6, 20, 18, 30)),
      ]) {
        expect(
          await _typed(tester, _Kind.dateTime, old, text, paste: true),
          value,
          reason: text,
        );
      }
    });
  });

  // Flutter takes the focus away with the window, and gives it back.
  testWidgets('going to another window ends no typing', (tester) async {
    void window(AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);
    addTearDown(() => window(AppLifecycleState.resumed));
    Future<void> lookAway() async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        window(state);
        await tester.pump();
        await tester.pump();
      }
    }

    await _typed(tester, _Kind.date, DateTime(2025, 3, 15), '6/20/20');
    await lookAway();
    expect(_focused(), 'year');
    expect(tester.testTextInput.hasAnyClients, isTrue);
    await _type(tester, '26');
    expect(_host<DateTime>(tester).value, DateTime(2026, 6, 20));

    // The reader comes back to something else: the field settles.
    await _typed(tester, _Kind.date, DateTime(2025, 3, 15), '6/20/2027');
    await _type(tester, '20');
    window(AppLifecycleState.inactive);
    await tester.pump();
    expect(_host<DateTime>(tester).value, DateTime(2027, 6, 20));
    final other = Focus.of(
      tester.element(find.byType(SizedBox).last),
      scopeOk: true,
    );
    other.requestFocus();
    window(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(_focused(), isNull);
    // A year of two digits, taken as such.
    expect(_host<DateTime>(tester).value, DateTime(2020, 6, 20));
  }, variant: TargetPlatformVariant.desktop());

  // An EditableText stays there while it has the focus.
  testWidgets('a field that scrolls out of a list keeps what is typed, the '
      'focus and the keyboard', (tester) async {
    await tester.pumpWidget(
      harness(
        ListView(
          primary: false,
          children: [
            for (final kind in [_Kind.date, _Kind.dateTime])
              SizedBox(height: 60, child: _Host<DateTime>(kind, null)),
            const SizedBox(height: 4000),
          ],
        ),
      ),
    );
    for (final field in [RawDateField, RawTimeField]) {
      await tester.tap(find.byType(field).last);
      await tester.pump();
      await _type(tester, '12');
      expect(find.text('12'), findsWidgets);
      for (final way in [-1200.0, 1200.0]) {
        await tester.drag(find.byType(ListView), Offset(0, way));
        await tester.pumpAndSettle();
        expect(_focused(), isNotNull);
        expect(tester.testTextInput.isVisible, isTrue);
      }
      expect(find.text('12'), findsWidgets);
    }
    // Without the focus it goes, as a text field does.
    await _leave(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(find.byType(RawDateField, skipOffstage: false), findsNothing);
  });
}
