import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/button/button.dart';
import '../theme.dart';

/// The sizes of the buttons in a [FrostedActRow], from small to large.
enum FrostedActSize {
  /// A small button, as in the header of a card.
  small,

  /// The usual button.
  regular,

  /// A button as wide as a sheet or a dialog.
  wide,
}

/// A control other than a [FrostedButton] that can be in a row of buttons. For
/// Frosted's own components.
abstract interface class FrostedSizedAct {
  /// The size of this control on its own.
  FrostedActSize get actSize;
}

/// A row of buttons, in which all have the size of the largest one. For
/// Frosted's own components; use a [FrostedButtonRow] on a page.
class FrostedActRow extends InheritedWidget {
  /// Makes every button in [child] at least [size].
  const FrostedActRow({required this.size, required super.child, super.key});

  /// The size of the buttons.
  final FrostedActSize size;

  /// The size of the row round [context]; null outside of one.
  static FrostedActSize? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedActRow>()?.size;

  /// The size of [act] on its own.
  static FrostedActSize ask(Widget act) => switch (act) {
    FrostedButton(size: FrostedButtonSize.small) => FrostedActSize.small,
    FrostedButton(expand: true) => FrostedActSize.wide,
    FrostedButton() => FrostedActSize.regular,
    FrostedSizedAct(:final actSize) => actSize,
    _ => FrostedActSize.small,
  };

  /// The buttons in [acts], each with the size of the largest one.
  static List<Widget> wrap(List<Widget> acts) {
    var size = FrostedActSize.small;
    for (final act in acts) {
      final asked = ask(act);
      if (asked.index > size.index) size = asked;
    }
    return [for (final act in acts) FrostedActRow(size: size, child: act)];
  }

  /// The size of a button that asks for [asked] in the row round [context]: the
  /// larger of the two.
  static FrostedActSize shown(BuildContext context, FrostedActSize asked) {
    final row = of(context);
    return row == null || row.index <= asked.index ? asked : row;
  }

  @override
  bool updateShouldNotify(FrostedActRow oldWidget) => oldWidget.size != size;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<FrostedActSize>('size', size));
  }
}

/// The buttons of a sheet or a dialog: side by side when they all fit, or else
/// below each other with the last one at the top.
///
/// Give [acts] in reading order, the one that cancels first. For Frosted's own
/// components.
class FrostedActBar extends StatefulWidget {
  /// A row or a column of [acts].
  const FrostedActBar(this.acts, {super.key});

  /// The buttons: first the one that cancels, last the one that confirms.
  final List<Widget> acts;

  @override
  State<FrostedActBar> createState() => _FrostedActBarState();
}

// The bar keeps no state of its own (its layout picks row or stack); it stays
// a StatefulWidget as 5.1 published it.
class _FrostedActBarState extends State<FrostedActBar> {
  @override
  Widget build(BuildContext context) {
    final gap = FrostedBreakpoints.gap(context);
    return _RowOrStack(
      builder: (context, stacked) => RawActionBar(
        expanded: true,
        spacing: gap,
        overflowSpacing: gap,
        children: stacked
            ? [
                for (final act in widget.acts)
                  FrostedActRow(size: FrostedActSize.wide, child: act),
              ]
            : FrostedActRow.wrap(widget.acts),
      ),
    );
  }
}

/// Builds the buttons as a row, and as a column when the row is too wide. It
/// measures the row again when the width or the buttons change.
class _RowOrStack extends AbstractLayoutBuilder<bool> {
  const _RowOrStack({required this.builder});

  /// Builds the buttons, as a column or not.
  @override
  final Widget Function(BuildContext context, bool stacked) builder;

  @override
  _RenderRowOrStack createRenderObject(BuildContext context) =>
      _RenderRowOrStack();

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRowOrStack renderObject,
  ) => renderObject.askAgain();
}

class _RenderRowOrStack extends RenderProxyBox
    with
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<bool, RenderBox>
    implements RawPaintsNothing {
  bool _stacked = false;

  /// The space and the width of the row when it was last measured; null
  /// measures it again.
  (double, double)? _asked;

  void askAgain() => _asked = null;

  @override
  bool get layoutInfo => _stacked;

  double get _width => child?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  @override
  void performLayout() {
    final room = constraints.maxWidth;
    runLayoutCallback();
    // A layout that changes neither (an act's frost forming under a pointer)
    // leaves the answer be: asking builds the row again, and what animates to
    // a new shape in it would start over, and lay this out, for ever.
    if (_asked != (room, _width)) {
      if (_stacked) {
        _stacked = false;
        runLayoutCallback();
      }
      if (_width > room + precisionErrorTolerance) {
        _stacked = true;
        runLayoutCallback();
      }
      _asked = (room, _width);
    }
    super.performLayout();
  }
}
