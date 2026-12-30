// testFieldHeight on fields drawn here: one whose button takes the field's height, and a tag input beside it.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/field_height.dart';

void main() {
  testFieldHeight(
    loadFonts: () async {},
    app: (child) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => child,
    ),
    fields: {
      'text field': () => const _Field(),
      'text field with a button': () => const _Field(end: _Button()),
      'tag input with a tag': () =>
          const _Field(start: SizedBox(width: 40, height: 28), end: _Button()),
    },
  );
}

// 48 high under a finger and 36 under a pointer, with what stands in it no higher.
class _Field extends StatelessWidget {
  const _Field({this.start, this.end});

  final Widget? start;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: touch ? 48 : 36),
      child: Row(
        children: [
          for (final part in [start, end])
            if (part != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: touch ? 48 : 36),
                child: part,
              ),
        ],
      ),
    );
  }
}

// Its target is 44, higher than a pointer's field.
class _Button extends StatelessWidget {
  const _Button();

  @override
  Widget build(BuildContext context) => const RawTapTargetPadding(
    minSize: Size.square(44),
    child: SizedBox.square(dimension: 20),
  );
}
