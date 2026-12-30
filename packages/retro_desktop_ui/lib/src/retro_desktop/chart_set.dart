// The chart rows' shared stems: a line, a bar, an area and a pie (the donut) chart, each the one plot
// (`RetroDesktopChart`) in its kind, so a developer reaches for the chart by the name every look gives it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'chart.dart';
import 'component_themes.dart';

/// A line chart, for how something changes over time.
///
/// ```dart
/// const RetroDesktopLineChart(semanticLabel: 'Visits', series: [RetroDesktopChartSeries('Visits', [9, 15, 22, 12])], labels: ['Mon', 'Tue', 'Wed', 'Thu'])
/// ```
class RetroDesktopLineChart extends StatelessWidget {
  /// A chart of [series].
  const RetroDesktopLineChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The name for a screen reader.
  final String semanticLabel;

  /// The lines.
  final List<RetroDesktopChartSeries> series;

  /// The labels of the horizontal axis.
  final List<String> labels;

  /// Its height.
  final double height;

  /// Writes a value with its unit; null writes only the number.
  final String Function(double)? format;

  /// What a screen reader says about the chart; null makes a text from the
  /// values.
  final String? summary;

  /// Whether the values are still loading.
  final bool loading;

  /// Its style, over [RetroDesktopThemeData.chartTheme].
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// Whether everyone gets a button that shows the values as a table; a screen
  /// reader always has it.
  final bool showTableToggle;

  /// The heading of the first column in that table, such as "Month"; null
  /// leaves it empty.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.line,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A bar chart, for comparing amounts.
///
/// ```dart
/// const RetroDesktopBarChart(semanticLabel: 'Files', series: [RetroDesktopChartSeries('Documents', [4, 8, 6, 12])], labels: ['Mon', 'Tue', 'Wed', 'Thu'])
/// ```
class RetroDesktopBarChart extends StatelessWidget {
  /// A chart of [series].
  const RetroDesktopBarChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The name for a screen reader.
  final String semanticLabel;

  /// The series; with more than one, the bars of a label are beside each other.
  final List<RetroDesktopChartSeries> series;

  /// The labels of the horizontal axis.
  final List<String> labels;

  /// Its height.
  final double height;

  /// Writes a value with its unit; null writes only the number.
  final String Function(double)? format;

  /// What a screen reader says about the chart; null makes a text from the
  /// values.
  final String? summary;

  /// Whether the values are still loading.
  final bool loading;

  /// Its style, over [RetroDesktopThemeData.chartTheme].
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// Whether everyone gets a button that shows the values as a table; a screen
  /// reader always has it.
  final bool showTableToggle;

  /// The heading of the first column in that table, such as "Month"; null
  /// leaves it empty.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.bar,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A line chart with the area below the line filled, for an amount such as the
/// storage in use.
///
/// ```dart
/// const RetroDesktopAreaChart(semanticLabel: 'Disk used', series: [RetroDesktopChartSeries('Disk used', [12, 15, 21, 24, 30])], labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May'])
/// ```
class RetroDesktopAreaChart extends StatelessWidget {
  /// A chart of [series].
  const RetroDesktopAreaChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The name for a screen reader.
  final String semanticLabel;

  /// The series.
  final List<RetroDesktopChartSeries> series;

  /// The labels of the horizontal axis.
  final List<String> labels;

  /// Its height.
  final double height;

  /// Writes a value with its unit; null writes only the number.
  final String Function(double)? format;

  /// What a screen reader says about the chart; null makes a text from the
  /// values.
  final String? summary;

  /// Whether the values are still loading.
  final bool loading;

  /// Its style, over [RetroDesktopThemeData.chartTheme].
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// Whether everyone gets a button that shows the values as a table; a screen
  /// reader always has it.
  final bool showTableToggle;

  /// The heading of the first column in that table, such as "Month"; null
  /// leaves it empty.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.area,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// How a whole is divided, as a ring with the total in the middle.
///
/// ```dart
/// const RetroDesktopPieChart(semanticLabel: 'Storage', series: [RetroDesktopChartSeries('Storage', [52, 28, 20])], labels: ['Documents', 'Pictures', 'Other'])
/// ```
class RetroDesktopPieChart extends StatelessWidget {
  /// A ring of the first of [series].
  const RetroDesktopPieChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The name for a screen reader.
  final String semanticLabel;

  /// One series, with a value for each segment.
  final List<RetroDesktopChartSeries> series;

  /// The labels of the segments.
  final List<String> labels;

  /// Its height.
  final double height;

  /// Writes a value with its unit; null writes only the number.
  final String Function(double)? format;

  /// What a screen reader says about the chart; null makes a text from the
  /// values.
  final String? summary;

  /// Whether the values are still loading.
  final bool loading;

  /// Its style, over [RetroDesktopThemeData.chartTheme].
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// Whether everyone gets a button that shows the values as a table; a screen
  /// reader always has it.
  final bool showTableToggle;

  /// The heading of the first column in that table, such as "Month"; null
  /// leaves it empty.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.donut,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}
