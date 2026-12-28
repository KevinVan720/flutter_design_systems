// The check of a sheet's place passes a sheet that stands in the middle of a wide
// window and follows it, and names one that stays at the foot.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/sheet.dart';

import 'behaviour_harness.dart';

Widget _panel(RawBottomSheetDetails details, Widget child) => Align(
  alignment: Alignment.bottomCenter,
  heightFactor: 1,
  child: Container(
    // The same widgets in both forms, so that what is in them stays.
    width: details.isDialog ? 400 : double.infinity,
    color: const Color(0xFFFFFFFF),
    padding: const EdgeInsets.all(20),
    child: SingleChildScrollView(
      controller: details.scrollController,
      child: child,
    ),
  ),
);

void main() {
  void open(BuildContext context, WidgetBuilder builder, double? dialogFrom) =>
      Navigator.of(context).push(
        RawBottomSheetRoute<void>(
          dialogFrom: dialogFrom,
          builder: (context, details) => _panel(details, builder(context)),
        ),
      );

  testSheetPlace(
    app: harness,
    open: (context, builder) => open(context, builder, 600),
    openAtFoot: (context, builder) => open(context, builder, null),
    field: (controller, focus) => RawTextField(
      controller: controller,
      focusNode: focus,
      style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
      cursorColor: const Color(0xFF000000),
    ),
  );
}
