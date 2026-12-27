// What every design system's pages, sheets and menus must do on a phone: clear of its keyboard and its bars, back under a finger; and tooltips.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawAboveKeyboard;
import 'package:ui_core_test/action_sheet.dart';
import 'package:ui_core_test/page_keyboard.dart';
import 'package:ui_core_test/swipe_back.dart';
import 'package:ui_core_test/tooltip.dart';

import 'roboto.dart';

void main() {
  setUpAll(loadRoboto);

  Widget app(Widget home) => GlassApp(
    debugShowCheckedModeBanner: false,
    home: DefaultTextStyle.merge(
      style: const TextStyle(fontFamily: roboto),
      child: home,
    ),
  );

  // The package has no frame of a page: the app makes room for the keyboard, as its docs say, and lays the bar over the page.
  Widget page(Widget body) => RawAboveKeyboard(child: body);
  for (final field in <Widget>[
    const GlassTextField(),
    GlassComposer(onSend: (_) {}),
  ]) {
    group('${field.runtimeType}:', () {
      testPageKeyboard(
        app: app,
        page: page,
        overTabBar: (body) => _OverTabBar(child: body),
        field: field,
      );
    });
  }

  testSheetKeyboard(
    app: (home) => app(_Opens(child: home)),
    open: (context, builder) => _Opens.of(context).show(
      (child, open, close) => GlassSheet(
        open: open,
        onOpenChanged: (_) => close(),
        content: (context) => SingleChildScrollView(child: builder(context)),
        child: child,
      ),
    ),
    field: const GlassTextField(),
  );

  testSwipeBack(
    app: GlassApp.new,
    route: (builder) => GlassPageRoute<void>(builder: builder),
    // It is an iPhone's look on every phone; where Android's own gesture is on, that comes first.
    onAndroid: true,
  );

  testActionSheet(
    app: (home) => app(_Opens(child: home)),
    open: (context, rows) => _Opens.of(context).show(
      (child, open, close) => Stack(
        alignment: const Alignment(0, .6),
        children: [
          child,
          GlassConfirmationDialog(
            open: open,
            onOpenChanged: (_) => close(),
            title: 'Move to',
            actions: [
              for (final row in rows)
                GlassAlertAction(label: row, onPressed: () {}),
            ],
            child: const SizedBox(width: 120, height: 44),
          ),
        ],
      ),
    ),
    // iOS shows none on a phone: a tap beside it puts it away.
    cancel: null,
  );

  testMenuSheet(
    app: app,
    control: (rows) => GlassMenu(
      semanticLabel: 'Move to',
      items: [
        for (final row in rows) GlassMenuItem(label: row, onSelected: () {}),
      ],
      child: const SizedBox(width: 120, height: 44),
    ),
  );

  testTooltip(
    app: app,
    tooltip: (message, child) => GlassTooltip(message: message, child: child),
    iconButton: (name) => GlassTooltip(
      message: name,
      child: GlassButton(
        semanticLabel: name,
        onPressed: () {},
        child: const SizedBox.square(dimension: 20),
      ),
    ),
  );
}

// A page with a tab bar over its foot: the page's body stands over the bar, and over the keyboard once that is higher.
class _OverTabBar extends StatefulWidget {
  const _OverTabBar({required this.child});

  final Widget child;

  @override
  State<_OverTabBar> createState() => _OverTabBarState();
}

class _OverTabBarState extends State<_OverTabBar> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: RawAboveKeyboard(child: widget.child)),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: GlassTabBar(
          index: _tab,
          onChanged: (index) => setState(() => _tab = index),
          tabs: const [
            GlassTab(icon: SizedBox.square(dimension: 24), label: 'Books'),
            GlassTab(icon: SizedBox.square(dimension: 24), label: 'Shops'),
          ],
        ),
      ),
    ],
  );
}

typedef _Make = Widget Function(Widget child, bool open, VoidCallback close);

// Puts something that is opened by a flag round its child.
class _Opens extends StatefulWidget {
  const _Opens({required this.child});

  final Widget child;

  static _OpensState of(BuildContext context) =>
      context.findAncestorStateOfType<_OpensState>()!;

  @override
  State<_Opens> createState() => _OpensState();
}

class _OpensState extends State<_Opens> {
  _Make? _make;
  bool _open = false;

  void show(_Make make) {
    setState(() => _make = make);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => setState(() => _open = true),
    );
  }

  @override
  Widget build(BuildContext context) =>
      _make?.call(widget.child, _open, () => setState(() => _open = false)) ??
      widget.child;
}
