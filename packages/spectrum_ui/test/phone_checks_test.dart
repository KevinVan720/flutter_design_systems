// What ui_core_test asks of a look on a phone: pages and sheets over the
// keyboard, a long action sheet between the phone's bars, an iPhone's swipe
// back; and that a tooltip shows, whatever it holds, and is heard once.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/action_sheet.dart';
import 'package:ui_core_test/page_keyboard.dart';
import 'package:ui_core_test/swipe_back.dart';
import 'package:ui_core_test/tooltip.dart';

const _places = [
  SpectrumDestination(icon: SpectrumIcon(SpectrumIcons.home), label: 'Home'),
  SpectrumDestination(icon: SpectrumIcon(SpectrumIcons.file), label: 'Files'),
];

SpectrumScaffold _frame(Widget body, {required bool bar}) => SpectrumScaffold(
  destinations: _places,
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  showNavigation: bar,
  body: SafeArea(child: body),
);

void main() {
  testActionSheet(
    // A cross beside the title closes it.
    cancel: null,
    app: (home) => SpectrumApp(home: home),
    open: (context, rows) => showSpectrumActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) SpectrumSheetAction(row, onPressed: () {}),
      ],
    ),
  );

  testPageKeyboard(
    app: (home) => SpectrumApp(home: home),
    page: (body) => _frame(body, bar: false),
    overTabBar: (body) => _frame(body, bar: true),
    field: const SpectrumTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => SpectrumApp(home: home),
    open: (context, builder) => showSpectrumBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const SpectrumTextField(labelText: 'Comment'),
  );

  testSwipeBack(
    app: SpectrumApp.new,
    route: (builder) => SpectrumPageRoute<void>(builder: builder),
  );

  testTooltip(
    app: (home) => SpectrumApp(home: home),
    tooltip: (message, child) =>
        SpectrumTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        SpectrumTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => SpectrumTooltip(
      message: name,
      child: SpectrumActionButton.icon(
        icon: const SpectrumIcon(SpectrumIcons.edit),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
