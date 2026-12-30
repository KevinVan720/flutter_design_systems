// The chart rows every look names alike: a line, a bar and an area chart, each NeumorphicChart with its kind fixed, so a
// developer reaches for the class by what it draws.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'chart.dart';
import 'component_themes.dart';

/// A line chart. The pointer, a finger or the arrow keys pick a point and show the values there. If there are several
/// series, their names are below the chart.
///
/// ```dart
/// NeumorphicLineChart(semanticLabel: 'Hours slept', series: const [NeumorphicChartSeries('Sleep', [7, 6.5, 8])], labels: const ['Mon', 'Tue', 'Wed'])
/// ```
class NeumorphicLineChart extends StatelessWidget {
  /// A line chart of [series].
  const NeumorphicLineChart({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.band,
    this.summary,
    this.height = 180,
    this.format,
    this.loading = false,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(height > 0);

  /// The style; it overrides [NeumorphicThemeData.cardStyle]. It is for the recessed area round the chart.
  final NeumorphicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The series, drawn on the same scale.
  final List<NeumorphicChartSeries> series;

  /// The labels of the horizontal axis, one for each value.
  final List<String> labels;

  /// A range of values to mark behind the series, such as a target; null marks none.
  final NeumorphicChartBand? band;

  /// A sentence on what the data shows, for a screen reader; null makes one from the values.
  final String? summary;

  /// The height of the chart without its labels.
  final double height;

  /// Writes a value with its unit; null writes the number in the user's language.
  final String Function(double value)? format;

  /// Whether the values are still loading. A placeholder then shows.
  final bool loading;

  /// Whether a section below the chart shows its values as a table. A screen reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => NeumorphicChart(
    style: style,
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    band: band,
    summary: summary,
    height: height,
    format: format,
    loading: loading,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<NeumorphicChartSeries>('series', series))
      ..add(
        IterableProperty<String>(
          'labels',
          labels,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicChartBand>(
          'band',
          band,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(DiagnosticsProperty<bool>('loading', loading, defaultValue: false))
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

/// A bar chart, with the bars of all series side by side in each category. The pointer, a finger or the arrow keys pick
/// a category and show its values.
///
/// ```dart
/// NeumorphicBarChart(semanticLabel: 'Visits', series: const [NeumorphicChartSeries('Visits', [12, 18, 9])], labels: const ['Mon', 'Tue', 'Wed'])
/// ```
class NeumorphicBarChart extends StatelessWidget {
  /// A bar chart of [series].
  const NeumorphicBarChart({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.band,
    this.summary,
    this.height = 180,
    this.format,
    this.loading = false,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(height > 0);

  /// The style; it overrides [NeumorphicThemeData.cardStyle]. It is for the recessed area round the chart.
  final NeumorphicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The series, drawn on the same scale.
  final List<NeumorphicChartSeries> series;

  /// The labels of the horizontal axis, one for each value.
  final List<String> labels;

  /// A range of values to mark behind the series, such as a target; null marks none.
  final NeumorphicChartBand? band;

  /// A sentence on what the data shows, for a screen reader; null makes one from the values.
  final String? summary;

  /// The height of the chart without its labels.
  final double height;

  /// Writes a value with its unit; null writes the number in the user's language.
  final String Function(double value)? format;

  /// Whether the values are still loading. A placeholder then shows.
  final bool loading;

  /// Whether a section below the chart shows its values as a table. A screen reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => NeumorphicChart(
    style: style,
    semanticLabel: semanticLabel,
    series: series,
    kind: NeumorphicChartKind.bar,
    labels: labels,
    band: band,
    summary: summary,
    height: height,
    format: format,
    loading: loading,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<NeumorphicChartSeries>('series', series))
      ..add(
        IterableProperty<String>(
          'labels',
          labels,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicChartBand>(
          'band',
          band,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(DiagnosticsProperty<bool>('loading', loading, defaultValue: false))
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

/// An area chart: a line chart with the area below each line filled. The y scale starts at zero.
///
/// ```dart
/// NeumorphicAreaChart(semanticLabel: 'Energy used', series: const [NeumorphicChartSeries('kWh', [3.2, 4.1, 2.8])], labels: const ['Mon', 'Tue', 'Wed'])
/// ```
class NeumorphicAreaChart extends StatelessWidget {
  /// An area chart of [series].
  const NeumorphicAreaChart({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.band,
    this.summary,
    this.height = 180,
    this.format,
    this.loading = false,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(height > 0);

  /// The style; it overrides [NeumorphicThemeData.cardStyle]. It is for the recessed area round the chart.
  final NeumorphicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The series, drawn on the same scale.
  final List<NeumorphicChartSeries> series;

  /// The labels of the horizontal axis, one for each value.
  final List<String> labels;

  /// A range of values to mark behind the series, such as a target; null marks none.
  final NeumorphicChartBand? band;

  /// A sentence on what the data shows, for a screen reader; null makes one from the values.
  final String? summary;

  /// The height of the chart without its labels.
  final double height;

  /// Writes a value with its unit; null writes the number in the user's language.
  final String Function(double value)? format;

  /// Whether the values are still loading. A placeholder then shows.
  final bool loading;

  /// Whether a section below the chart shows its values as a table. A screen reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => NeumorphicChart(
    style: style,
    semanticLabel: semanticLabel,
    series: series,
    kind: NeumorphicChartKind.area,
    labels: labels,
    band: band,
    summary: summary,
    height: height,
    format: format,
    loading: loading,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<NeumorphicChartSeries>('series', series))
      ..add(
        IterableProperty<String>(
          'labels',
          labels,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicChartBand>(
          'band',
          band,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(DiagnosticsProperty<bool>('loading', loading, defaultValue: false))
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
