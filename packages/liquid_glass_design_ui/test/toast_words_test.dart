// A toast is as wide as its words and its action need.
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => GlassApp(home: home),
    show: (context, message, action) => GlassToaster.show(
      context,
      RawToast(message: message, actionLabel: action, onAction: () {}),
    ),
  );
}
