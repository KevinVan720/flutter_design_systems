// All toasts have one width, a short one too.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => Fluent2App(home: home),
    show: (context, message, action) => showFluent2Toast(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    oneWidth: (window) => true,
  );
}
