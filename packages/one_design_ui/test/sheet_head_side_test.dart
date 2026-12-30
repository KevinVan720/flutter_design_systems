// A sheet's title stands over its content at the side the words begin on, left
// to right and right to left, and its close button as far from the other side.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a sheet\'s title stands over its words, ${direction.name}', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      late BuildContext page;
      await tester.pumpWidget(
        OneApp(
          builder: (context, child) =>
              Directionality(textDirection: direction, child: child!),
          home: Builder(
            builder: (context) {
              page = context;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      unawaited(
        showOneBottomSheet<void>(
          context: page,
          title: const Text('Filters'),
          builder: (_) => const Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('Project'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final title = tester.getRect(find.text('Filters'));
      final words = tester.getRect(find.text('Project'));
      final close = tester.getRect(
        find.bySemanticsLabel(RegExp('^(Close|Dismiss)')).last,
      );
      switch (direction) {
        case TextDirection.ltr:
          expect(title.left, words.left);
          expect(402 - close.right, lessThan(24));
        case TextDirection.rtl:
          expect(title.right, words.right);
          expect(close.left, lessThan(24));
      }
    });
  }
}
