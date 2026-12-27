// Every locale × field (a date, a time on the locale's clock and on 24 hours,
// a date with a time) × old value: typed key by key and pasted, with the
// locale's separators and with none, and for each order of the parts also with
// a slash, spaces and Tab between, the numbers padded and not. What is typed
// is what the app gets.
@Tags(['sweep'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core/src/internal/segments.dart';

import 'behaviour_harness.dart';

enum _Field { date, time, time24, dateTime }

/// What is typed between two segments.
enum _Between { own, slash, spaces, tab, none }

Object? _value;
int _told = 0;

Widget _segment(BuildContext context, RawDateSegmentDetails details) =>
    Text(details.text);

Widget _field(_Field field, Object? old) {
  void tell(Object? value) {
    _value = value;
    _told++;
  }

  return switch (field) {
    _Field.date => RawDateField(
      value: old as DateTime?,
      onChanged: tell,
      autofocus: true,
      segmentBuilder: _segment,
    ),
    _Field.dateTime => RawDateTimeField(
      value: old as DateTime?,
      onChanged: tell,
      autofocus: true,
      alwaysUse24HourFormat: false,
      segmentBuilder: _segment,
    ),
    _ => RawTimeField(
      value: old as RawTimeOfDay?,
      onChanged: tell,
      autofocus: true,
      alwaysUse24HourFormat: field == _Field.time24,
      segmentBuilder: _segment,
    ),
  };
}

/// [parts] as someone types them for [when]: a tab is the Tab key.
String _text(
  List<PatternPart> parts,
  DateTime when,
  RawWidgetsLocalizations l, {
  required _Between between,
  required bool padded,
}) {
  final out = StringBuffer();
  for (final (i, part) in parts.indexed) {
    if (part.literal case final literal?) {
      // The text after the last segment (Korean's last dot) may stay away.
      if (i == parts.length - 1 && between != _Between.own) continue;
      out.write(switch (between) {
        _Between.own => literal,
        _Between.slash => '/',
        _Between.spaces => ' - ',
        _Between.tab => '\t',
        _Between.none => '',
      });
      continue;
    }
    final hour12 = when.hour % 12;
    out.write(switch (part.letter) {
      'y' => '${when.year}',
      'M' || 'L' => '${when.month}'.padLeft(padded ? 2 : 1, '0'),
      'd' => '${when.day}'.padLeft(padded ? 2 : 1, '0'),
      'h' => '${hour12 == 0 ? 12 : hour12}'.padLeft(padded ? 2 : 1, '0'),
      'K' => '$hour12'.padLeft(padded ? 2 : 1, '0'),
      'H' => '${when.hour}'.padLeft(padded ? 2 : 1, '0'),
      'k' => '${when.hour == 0 ? 24 : when.hour}'.padLeft(padded ? 2 : 1, '0'),
      'm' => '${when.minute}'.padLeft(2, '0'),
      's' => '${when.second}'.padLeft(2, '0'),
      'a' =>
        when.hour < 12
            ? l.anteMeridiemAbbreviation
            : l.postMeridiemAbbreviation,
      final letter => throw StateError('no typing for $letter'),
    });
  }
  return out.toString();
}

void main() {
  final days = [
    DateTime(2026, 6, 20),
    DateTime(2028, 2, 29),
    DateTime(2026, 3, 31),
    DateTime(2030, 12, 1),
  ];
  final oldDays = [null, DateTime(2026, 4, 30, 9, 45)];
  const times = [(18, 30), (9, 5), (0, 0), (12, 59)];

  final seen = <String>{};
  for (final locale in RawWidgetsLocalizations.supportedLocales) {
    final words = RawWidgetsLocalizations.forLocale(locale);
    // An order of the parts not typed in yet.
    final isNew = seen.add(
      '${words.dateFieldPattern} ${words.timeFieldPattern()}',
    );
    for (final field in _Field.values) {
      testWidgets('${locale.toLanguageTag()} ${field.name}', (tester) async {
        late RawWidgetsLocalizations l;
        Widget app(Object? old) => harness(
          Localizations(
            locale: locale,
            delegates: const [
              RawWidgetsLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            child: Builder(
              builder: (context) {
                l = RawWidgetsLocalizations.of(context);
                return Column(
                  children: [
                    _field(field, old),
                    const Focus(child: SizedBox(width: 9, height: 9)),
                  ],
                );
              },
            ),
          ),
        );
        await tester.pumpWidget(app(null));
        final date = parsePattern(l.dateFieldPattern);
        final time = parsePattern(
          l.timeFieldPattern(alwaysUse24HourFormat: field == _Field.time24),
        );
        final parts = switch (field) {
          _Field.date => date,
          _Field.dateTime => [
            ...date,
            // The date's last dot and the space are one text.
            if (date.last.literal == null) const PatternPart.literal(' '),
            ...time,
          ],
          _ => time,
        };
        final whens = [
          if (field == _Field.date || field == _Field.dateTime)
            for (final (i, day) in days.indexed)
              DateTime(
                day.year,
                day.month,
                day.day,
                field == _Field.date ? 0 : times[i].$1,
                field == _Field.date ? 0 : times[i].$2,
              )
          else
            for (final (hour, minute) in times)
              DateTime(2026, 1, 1, hour, minute),
        ];

        Object? shown(DateTime? when) => switch (field) {
          _ when when == null => null,
          _Field.date => DateTime(when!.year, when.month, when.day),
          _Field.dateTime => when,
          _ => RawTimeOfDay.fromDateTime(when!),
        };

        for (final when in whens) {
          for (final old in oldDays) {
            for (final between in _Between.values) {
              final everywhere = switch (between) {
                _Between.own || _Between.none => true,
                _ => false,
              };
              if (!isNew && !everywhere) continue;
              for (final padded in [true, false]) {
                if (between == _Between.none && !padded) continue;
                final text = _text(
                  parts,
                  when,
                  l,
                  between: between,
                  padded: padded,
                );
                for (final paste in [false, true]) {
                  if (paste && between != _Between.own) continue;
                  _value = shown(old);
                  _told = 0;
                  await tester.pumpWidget(const SizedBox());
                  await tester.pumpWidget(app(shown(old)));
                  await tester.pump();
                  if (paste) {
                    final idle =
                        tester.testTextInput.editingState!['text'] as String;
                    tester.testTextInput.updateEditingValue(
                      TextEditingValue(text: '$idle$text'),
                    );
                    await tester.pump();
                  } else {
                    for (final character in text.split('')) {
                      if (character == '\t') {
                        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                      } else {
                        await tester.sendKeyEvent(
                          LogicalKeyboardKey.space,
                          character: character,
                        );
                      }
                    }
                    await tester.pump();
                  }
                  final reason =
                      '${paste ? 'pasted' : 'typed'} "$text" over $old';
                  expect(_value, shown(when), reason: reason);
                  if (paste) {
                    expect(_told, lessThanOrEqualTo(2), reason: reason);
                  }
                }
              }
            }
          }
        }
      });
    }
  }
}
