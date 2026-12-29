// Where a sheet stands: a tray at a phone's foot, a modal in the middle of a wide
// window.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetPlace(
    app: (home) => SpectrumApp(home: home),
    open: (context, builder) => showSpectrumBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showSpectrumBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      dialogFrom: null,
      builder: builder,
    ),
    field: (controller, focus) => SpectrumTextField(
      labelText: 'Note',
      controller: controller,
      focusNode: focus,
    ),
  );

  testActionSheetPlace(
    app: (home) => SpectrumApp(home: home),
    open: (context, rows) => showSpectrumActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) SpectrumSheetAction(row, onPressed: () {}),
      ],
    ),
    openAtFoot: (context, rows) => showSpectrumActionSheet(
      context: context,
      title: const Text('Move to'),
      dialogFrom: null,
      actions: [
        for (final row in rows) SpectrumSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
