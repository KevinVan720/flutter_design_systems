// testStatesRead on rows drawn here, in Roboto: one that can be read in every
// state, and one that loses its words in each of them.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/states_read.dart';

Future<void> _roboto() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final font = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  ).readAsBytesSync();
  await (FontLoader(
    'Roboto',
  )..addFont(Future.value(ByteData.sublistView(font)))).load();
}

const _ink = Color(0xFF101010);
const _paper = Color(0xFFFFFFFF);

Widget _app(Widget child) => WidgetsApp(
  color: _paper,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: ColoredBox(color: _paper, child: child),
);

/// Rows whose words take the paper's colour in [lost], with nothing under them.
class _Rows extends StatefulWidget {
  const _Rows({this.lost});

  final WidgetState? lost;

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  var _chosen = 'Review';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final row in const ['Draft', 'Review', 'Final'])
        RawButton(
          onPressed: () => setState(() => _chosen = row),
          builder: (context, states, _) {
            final isLost = widget.lost == WidgetState.selected
                ? row == _chosen
                : states.contains(widget.lost);
            final inverse = row == _chosen;
            return ColoredBox(
              color: inverse && !isLost ? _ink : _paper,
              child: SizedBox(
                height: 40,
                width: double.infinity,
                child: Text(
                  row,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 16,
                    color: inverse || isLost ? _paper : _ink,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );
}

/// A line whose words change at once with the focus and whose ground fades, both a
/// frame after the focus came.
class _Later extends StatefulWidget {
  const _Later();

  @override
  State<_Later> createState() => _LaterState();
}

class _LaterState extends State<_Later> {
  var _on = false;

  @override
  Widget build(BuildContext context) => Focus(
    onFocusChange: (on) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _on = on);
    }),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      color: _on ? _paper : _ink,
      height: 40,
      width: double.infinity,
      child: Text(
        'Review',
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 16,
          color: _on ? _ink : _paper,
        ),
      ),
    ),
  );
}

void main() {
  testStatesRead(
    loadFonts: _roboto,
    apps: const {'light': _app},
    parts: {'rows': _Rows.new, 'a line that fades': _Later.new},
  );

  for (final (lost, state) in const [
    (WidgetState.selected, 'at rest'),
    (WidgetState.focused, 'stop 1 of the keyboard, after Tab'),
    (WidgetState.hovered, 'with the pointer on "Draft"'),
    (WidgetState.pressed, 'with "Draft" held'),
  ]) {
    testWidgets('words lost while ${lost.name} are told', (tester) async {
      final unread = await unreadStates(
        tester,
        app: _app,
        part: () => _Rows(lost: lost),
      );
      expect(unread, isNotEmpty);
      expect(unread.first, startsWith('$state: words "'));
      expect(unread.first, contains('reads 1.00:1'));
    });
  }
}
