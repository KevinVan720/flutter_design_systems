import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'metrics.dart';
import 'theme.dart';

// Not exported.

final Expando<Map<(AntFormFactor, TargetPlatform, bool), AntThemeData>> _known =
    Expando();

/// [data] for one window: with the set of [formFactor], the fonts of [platform]
/// and, when [strong], the colours for high contrast.
AntThemeData antResolve(
  AntThemeData data, {
  required AntFormFactor formFactor,
  required TargetPlatform platform,
  required bool strong,
}) => (_known[data] ??= {})[(formFactor, platform, strong)] ??= _made(
  data,
  formFactor,
  platform,
  strong,
);

AntThemeData _made(
  AntThemeData data,
  AntFormFactor formFactor,
  TargetPlatform platform,
  bool strong,
) {
  final was = data.at(formFactor).tokens;
  var tokens = was.copyWith(textTheme: was.textTheme.on(platform));
  if (strong) {
    final colors = was.colors.strong;
    TextStyle inked(TextStyle style) => style.color == was.colors.text
        ? style.copyWith(color: colors.text)
        : style;
    tokens = tokens.copyWith(
      colors: colors,
      textTheme: tokens.textTheme.map(inked),
    );
  }
  final fixed = data.at(formFactor);
  return formFactor == AntFormFactor.mobile
      ? fixed.copyWith(mobile: tokens)
      : fixed.copyWith(desktop: tokens);
}
