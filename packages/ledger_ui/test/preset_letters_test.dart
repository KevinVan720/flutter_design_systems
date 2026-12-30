// Every word of a preset is set in a font the package has. A style that named
// its package twice was drawn in the platform's own letters.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import '../example/lib/presets/ledger_presets.dart';

void main() {
  late final Set<String> fonts;
  setUpAll(() async {
    fonts = {
      for (final font in json.decode(
        await rootBundle.loadString('FontManifest.json'),
      ) as List<dynamic>)
        switch ((font as Map<String, dynamic>)['family'] as String) {
          final f when f.startsWith('packages/') => f,
          final f => 'packages/ledger_ui/$f',
        },
    };
  });

  for (final preset in ledgerPresets) {
    testWidgets(preset.name, (tester) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          theme: preset.style(preset.colors(Brightness.light)),
          home: Column(
            children: [
              LedgerChip(const Text('Planning'), onTap: () {}),
              LedgerChip(const Text('Review'), selected: true, onTap: () {}),
              LedgerSegmentedControl(
                options: const ['Low', 'Normal'],
                value: 'Normal',
                onChanged: (_) {},
              ),
              LedgerButton(const Text('Create'), onPressed: () {}),
              const LedgerTextField(labelText: 'Title'),
              const LedgerTag(Text('Fieldwork')),
            ],
          ),
        ),
      );
      final words = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((text) => text.text as TextSpan)
          .where((span) => (span.text ?? '').trim().isNotEmpty);
      expect(words.length, greaterThan(5));
      expect({
        for (final span in words)
          if (!fonts.contains(span.style?.fontFamily))
            span.text: span.style?.fontFamily,
      }, isEmpty);
    });
  }
}
