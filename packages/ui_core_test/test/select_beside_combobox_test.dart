// testSelectBesideCombobox on a design system drawn here: a bar at the chosen row's
// start and one quiet fill under the pointer's row or the keys'.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    select: (options, value) => RawSelect<String>(
      options: options,
      value: value,
      onChanged: (_) {},
      semanticLabel: 'Fruit',
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      presentation: RawSelectPresentation.popover(
        surfaceBuilder: (context, info, menu) =>
            _surface(context, menu.buildList(context)),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        onPressed: field.toggle,
        semanticLabel: 'Fruit',
        builder: (context, states, _) => _Field(child: Text(field.label ?? '')),
      ),
      optionBuilder: _row,
    ),
    combobox: (options, value) => RawCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
      semanticLabel: 'Fruit',
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      surfaceBuilder: _hung,
      fieldBuilder: (context, field) => _Field(
        child: _Words(field.controller, field.focusNode, field.submit),
      ),
      optionBuilder: _row,
    ),
    tagInput: (options) => RawTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
      semanticLabel: 'Fruit',
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      surfaceBuilder: _hung,
      tagBuilder: (context, value, tag) => Text(value),
      fieldBuilder: (context, field) => _Field(
        child: _Words(field.controller, field.focusNode, field.submit),
      ),
      optionBuilder: _row,
    ),
  );
}

Widget _row(BuildContext context, String option, Set<WidgetState> states) =>
    ColoredBox(
      color:
          states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)
          ? const Color(0xFFE0E4EA)
          : const Color(0xFFFFFFFF),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            Container(
              width: 4,
              color: states.contains(WidgetState.selected)
                  ? const Color(0xFF1040C0)
                  : null,
            ),
            const SizedBox(width: 8),
            Text(option),
          ],
        ),
      ),
    );

Widget _surface(BuildContext context, Widget list) =>
    ColoredBox(color: const Color(0xFFFFFFFF), child: list);

// As far from its field as a select's list, over it and under it.
Widget _hung(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: _surface(context, list),
);

class _Field extends StatelessWidget {
  const _Field({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    alignment: AlignmentDirectional.centerStart,
    decoration: BoxDecoration(border: Border.all()),
    child: child,
  );
}

class _Words extends StatelessWidget {
  const _Words(this.controller, this.focusNode, this.submit);

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback submit;

  @override
  Widget build(BuildContext context) => EditableText(
    controller: controller,
    focusNode: focusNode,
    style: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    cursorColor: const Color(0xFF101010),
    backgroundCursorColor: const Color(0xFF808080),
    onSubmitted: (_) => submit(),
  );
}
