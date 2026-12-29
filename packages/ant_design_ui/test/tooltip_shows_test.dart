import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  Widget button(String name) => AntTooltip(
    message: name,
    child: AntButton.icon(
      icon: const AntIcon(AntIcons.ellipsisOutlined),
      semanticLabel: name,
      onPressed: () {},
    ),
  );

  testTooltip(
    app: (home) => AntApp(home: home),
    tooltip: (message, child) => AntTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        AntTooltip(richMessage: Text(words), child: child),
    iconButton: button,
    menu: (name, item) => AntDropdown(
      items: [AntDropdownItem(label: item, onPressed: () {})],
      builder: (context, anchor) => AntTooltip(
        message: name,
        child: AntButton.icon(
          icon: const AntIcon(AntIcons.ellipsisOutlined),
          semanticLabel: name,
          onPressed: anchor.toggle,
        ),
      ),
    ),
  );
}
