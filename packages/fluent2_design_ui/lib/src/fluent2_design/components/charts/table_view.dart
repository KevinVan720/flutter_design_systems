import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../accordion/accordion.dart'
    show Fluent2Accordion, Fluent2AccordionItem;

/// A chart that can show its values as a table below it.
class Fluent2ChartTableFrame extends StatefulWidget {
  /// [chart] with [table] below it.
  const Fluent2ChartTableFrame({
    super.key,
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
    this.minHeight = 96,
  });

  /// Builds the chart, with a function that opens the table.
  final Widget Function(VoidCallback showTable) chart;

  /// Builds the table.
  final Widget Function() table;

  /// Whether there is a button to open the table.
  final bool toggle;

  /// The height of the chart; 0 when it has its own.
  final double height;

  /// The least height the chart shrinks to.
  final double minHeight;

  @override
  State<Fluent2ChartTableFrame> createState() => _Fluent2ChartTableFrameState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<Object>.has('chart', chart))
      ..add(ObjectFlagProperty<Object>.has('table', table))
      ..add(FlagProperty('toggle', value: toggle, ifTrue: 'toggle'))
      ..add(DoubleProperty('height', height, defaultValue: 0.0))
      ..add(DoubleProperty('minHeight', minHeight, defaultValue: 96.0));
  }
}

class _Fluent2ChartTableFrameState extends State<Fluent2ChartTableFrame> {
  var _open = false;

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    minPlotHeight: widget.minHeight,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(() => setState(() => _open = true))),
        if (widget.toggle || _open) ...[
          const SizedBox(height: Fluent2Spacing.s),
          Fluent2Accordion(
            expanded: {if (_open) 0},
            onExpansionChanged: (_, open) => setState(() => _open = open),
            items: [
              Fluent2AccordionItem(
                value: 0,
                title: RawWidgetsLocalizations.of(context).chartShowTableLabel,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: widget.table(),
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

/// A cell of the table.
Widget fluent2ChartTableCell(
  BuildContext context,
  RawChartTableCellDetails cell,
) {
  final t = context.fluent2Theme;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.colors.neutralStroke2)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: t.spacing.s,
        vertical: t.spacing.sNudge,
      ),
      child: Text(
        cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: cell.isHeader
            ? t.caption1Strong.c(t.textPrimary)
            : numeric
            ? t.body1.figuresIn(t).c(t.textPrimary)
            : t.body1.c(t.textPrimary),
      ),
    ),
  );
}
