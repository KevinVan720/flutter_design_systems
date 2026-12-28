// All toasts have one width, a short one too.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => FrostedApp(home: home),
    show: (context, message, action) => showFrostedSnackBar(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    oneWidth: (window) => true,
  );
}
