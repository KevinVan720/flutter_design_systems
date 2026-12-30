// A chart's values as a table on request, as every chart of the look offers them.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart' show RetroDesktopDisclosure;
import 'frames.dart' show RetroDesktopWell;
import 'theme.dart';
import 'tokens.dart';

/// A chart that can show its values as a table below it.
class RetroDesktopChartWithTable extends StatefulWidget {
  /// A chart with its table.
  const RetroDesktopChartWithTable({
    super.key,
    required this.chart,
    required this.table,
    required this.toggle,
  });

  /// Builds the chart; it is given what opens the table.
  final Widget Function(VoidCallback showTable) chart;

  /// Builds the table.
  final Widget Function() table;

  /// Whether everyone gets a button that shows the table; a screen reader
  /// always has it.
  final bool toggle;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<Widget Function(VoidCallback)>.has('chart', chart),
      )
      ..add(ObjectFlagProperty<Widget Function()>.has('table', table))
      ..add(FlagProperty('toggle', value: toggle, ifTrue: 'toggle'));
  }

  @override
  State<RetroDesktopChartWithTable> createState() =>
      _RetroDesktopChartWithTableState();
}

class _RetroDesktopChartWithTableState
    extends State<RetroDesktopChartWithTable> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    // The chart stays the column's first child, open or closed, so a screen
    // reader's "Show data table" keeps its place on it.
    return RawChartBounds(
      minWidth: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.chart(() => setState(() => _open = true)),
          if (widget.toggle || _open) ...[
            const SizedBox(height: RetroDesktopSpacing.s8),
            RetroDesktopDisclosure(
              title: Text(
                RawWidgetsLocalizations.of(context).chartShowTableLabel,
              ),
              expanded: _open,
              onExpansionChanged: (open) => setState(() => _open = open),
              // The values in a well, as RetroDesktopTable sets its rows.
              child: RetroDesktopWell(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: widget.table(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A cell of that table.
Widget retroDesktopChartTableCell(
  BuildContext context,
  RawChartTableCellDetails cell,
) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  final figures = cell.column > 0;
  final style = cell.isHeader
      ? t.textTheme.chrome
      : figures
      ? t.textTheme.mono(12, 18)
      : t.textTheme.text(12, 18, weight: FontWeight.w700);
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: cell.isHeader ? c.outline : c.divider),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RetroDesktopSpacing.s8,
        vertical: RetroDesktopSpacing.s4,
      ),
      child: Text(
        cell.text,
        textAlign: figures ? TextAlign.end : TextAlign.start,
        style: style.copyWith(color: c.text),
      ),
    ),
  );
}
