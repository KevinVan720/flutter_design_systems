import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Which of Ant Design's two sets of parts a window shows: the computer's
/// (Ant Design) or the phone's (Ant Design Mobile). They differ in sizes,
/// corners, colours and in how they answer a press.
///
/// {@category Theme}
enum AntFormFactor {
  /// The computer's: buttons 32 high, words of 14, answers to a pointer.
  desktop,

  /// The phone's: buttons 40 high, rows with words of 17, answers to a
  /// finger.
  mobile;

  /// The width from which a window shows the computer's parts.
  static const double breakpoint = 600;

  /// The set for the window round [context]: [mobile] under [breakpoint].
  static AntFormFactor of(BuildContext context) =>
      MediaQuery.sizeOf(context).width < breakpoint ? mobile : desktop;
}

/// How close together the computer's parts stand. The phone's know one
/// density.
///
/// {@category Theme}
enum AntDensity {
  /// Buttons 32 high, words of 14.
  standard,

  /// Buttons 28 high, words of 12, and less room everywhere: for tools that
  /// show much at once.
  compact,
}

/// The three sizes of a button, a field and other controls.
///
/// {@category Theme}
enum AntSize {
  /// 24 high on a computer.
  small,

  /// 32 high on a computer: the usual one.
  middle,

  /// 40 high on a computer.
  large,
}

/// The heights of the controls and the steps of room between things.
///
/// {@category Theme}
@immutable
class AntMetrics with Diagnosticable {
  /// Every value given.
  const AntMetrics({
    required this.controlHeight,
    required this.controlHeightSmall,
    required this.controlHeightLarge,
    required this.edge,
    required this.xxs,
    required this.xs,
    required this.sm,
    required this.base,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
  });

  /// The computer's, from the height of a control at [density]
  /// [AntDensity.standard].
  factory AntMetrics.desktop({
    double controlHeight = 32,
    AntDensity density = AntDensity.standard,
  }) {
    final compact = density == AntDensity.compact;
    final height = compact ? controlHeight - 4 : controlHeight;
    return AntMetrics(
      controlHeight: height,
      controlHeightSmall: height * 0.75,
      controlHeightLarge: height * 1.25,
      edge: compact ? 12 : 16,
      xxs: 4,
      xs: compact ? 4 : 8,
      sm: compact ? 8 : 12,
      base: compact ? 8 : 16,
      md: compact ? 16 : 20,
      lg: compact ? 16 : 24,
      xl: 32,
      xxl: 48,
    );
  }

  /// The phone's.
  static const AntMetrics mobile = AntMetrics(
    controlHeight: 39.8,
    controlHeightSmall: 29,
    controlHeightLarge: 49.2,
    edge: 13,
    xxs: 4,
    xs: 8,
    sm: 12,
    base: 12,
    md: 16,
    lg: 20,
    xl: 32,
    xxl: 48,
  );

  /// How high a control is.
  final double controlHeight;

  /// How high a small one is.
  final double controlHeightSmall;

  /// How high a large one is.
  final double controlHeightLarge;

  /// The room between a button's edge and its words: 16, compact 12.
  final double edge;

  /// The least room: 4.
  final double xxs;

  /// Between an icon and its words: 8, compact 4.
  final double xs;

  /// 12, compact 8.
  final double sm;

  /// The usual room: 16, compact 8.
  final double base;

  /// 20, compact 16.
  final double md;

  /// The room inside a card: 24, compact 16.
  final double lg;

  /// 32.
  final double xl;

  /// 48.
  final double xxl;

  /// How high a control of [size] is.
  double height(AntSize size) => switch (size) {
    AntSize.small => controlHeightSmall,
    AntSize.middle => controlHeight,
    AntSize.large => controlHeightLarge,
  };

  List<double> get _all => [
    controlHeight,
    controlHeightSmall,
    controlHeightLarge,
    edge,
    xxs,
    xs,
    sm,
    base,
    md,
    lg,
    xl,
    xxl,
  ];

  @override
  bool operator ==(Object other) =>
      other is AntMetrics && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('controlHeight', controlHeight))
      ..add(DoubleProperty('base', base));
  }
}
