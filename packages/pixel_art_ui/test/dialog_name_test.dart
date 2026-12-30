import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  for (final (name, heard) in [
    (null, 'Delete book?'),
    ('Delete the book Emma?', 'Delete the book Emma?'),
  ]) {
    testWidgets(
      'a dialog is named ${name == null ? 'by its title' : 'as it is told'}',
      (tester) async {
        final handle = tester.ensureSemantics();
        late BuildContext page;
        await tester.pumpWidget(
          PixelApp(
            home: Builder(
              builder: (context) {
                page = context;
                return const SizedBox();
              },
            ),
          ),
        );
        unawaited(
          showPixelDialog<void>(
            context: page,
            builder: (context) => PixelDialog(
              title: const Text('Delete book?'),
              semanticLabel: name,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final names = find.semantics.byPredicate(
          (node) => node.flagsCollection.namesRoute && node.label.isNotEmpty,
        );
        expect(names, findsOne);
        expect(names.evaluate().single.label, heard);
        handle.dispose();
      },
    );
  }
}
