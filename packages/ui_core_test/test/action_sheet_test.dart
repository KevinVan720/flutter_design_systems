// testActionSheet and testMenuSheet on ui_core's bare sheet and scrolling body: a
// design system that adds nothing passes.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/action_sheet.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

Widget _button(String words, VoidCallback onPressed) => RawButton(
  onPressed: onPressed,
  builder: (context, states, _) =>
      Padding(padding: const EdgeInsets.all(12), child: Text(words)),
);

Future<void> _open(
  BuildContext context,
  List<String> rows, {
  required bool cancel,
}) => Navigator.of(context).push(
  RawBottomSheetRoute<void>(
    useSafeArea: true,
    builder: (context, details) => ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: SafeArea(
        top: false,
        child: RawScrollingBody(
          controller: details.scrollController,
          minChildHeight: 60,
          top: const Text('Move to'),
          bottom: cancel ? _button('Cancel', details.close) : null,
          child: Column(
            children: [for (final row in rows) _button(row, details.close)],
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testActionSheet(
    app: _app,
    open: (context, rows) => unawaited(_open(context, rows, cancel: true)),
  );

  testMenuSheet(
    app: _app,
    control: (rows) => Builder(
      builder: (context) =>
          _button('Move', () => unawaited(_open(context, rows, cancel: false))),
    ),
  );
}
