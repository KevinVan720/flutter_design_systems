// testFieldHeight on fields drawn here: one whose button takes the field's height, and a tag input beside it. The button's
// shadow falls on the edge, its face leaves it free.
import 'dart:math' as math;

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
    onEdge: const {'text field with an end piece'},
    fields: {
      'text field': () => const _Field(),
      'text field with a button': () => const _Field(end: _Button()),
      'text field with an end piece': () =>
          const _Field(end: SizedBox(width: 40, child: _ink)),
      'tag input with a tag': () => const _Field(
        start: SizedBox(width: 40, height: 28, child: _ink),
        end: _Button(),
      ),
    },
  );
}

const _ink = ColoredBox(color: Color(0xFF3344AA), child: SizedBox.expand());

// 48 high under a finger and 36 under a pointer, with what stands in it no higher, and more where the letters are larger.
class _Field extends StatelessWidget {
  const _Field({this.start, this.end});

  final Widget? start;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final high = math.max(
      touch ? 48.0 : 36.0,
      MediaQuery.textScalerOf(context).scale(20) + 16,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFDDDDDD)),
      child: SizedBox(
        height: high,
        child: Row(
          children: [
            ?start,
            const Spacer(),
            if (end case final _Button button)
              // As far from the end as from the top.
              Padding(
                padding: EdgeInsetsDirectional.only(
                  end: (high - _Button.side) / 2,
                ),
                child: button,
              )
            else
              ?end,
          ],
        ),
      ),
    );
  }
}

// The area that can be pressed is 44 high, higher than a pointer's field.
class _Button extends StatelessWidget {
  const _Button();

  static const side = 20.0;

  @override
  Widget build(BuildContext context) => const RawTapTargetPadding(
    minSize: Size(side, 44),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFF3344AA),
        boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 24)],
      ),
      child: SizedBox.square(dimension: side),
    ),
  );
}
