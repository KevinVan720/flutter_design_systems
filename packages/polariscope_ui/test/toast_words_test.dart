// A toast is as wide as its words and its action need.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => PolariscopeApp(home: home),
    show: (context, message, action) => showPolariscopeToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
  );
}
