import 'package:flutter/foundation.dart';

import 'colors.dart';
import 'theme.dart';

// Not exported.

final Expando<WeThemeData> _care = Expando<WeThemeData>();

/// [data] in care mode, for someone who asks their system for more contrast:
/// its colours are [WeColors.care] and its words follow them. Asked for one it
/// gave, it gives that one back.
WeThemeData weCare(WeThemeData data) {
  final known = _care[data];
  if (known != null) return known;
  final now = data.colors.care;
  final care = now == data.colors ? data : data.copyWith(colors: now);
  _care[care] = care;
  return _care[data] = care;
}

final Expando<Map<TargetPlatform, WeThemeData>> _named =
    Expando<Map<TargetPlatform, WeThemeData>>();

/// [data] with the typefaces [platform] has.
WeThemeData weOnPlatform(WeThemeData data, TargetPlatform platform) {
  final text = data.textTheme;
  if (text.typeface.fontFamily != null &&
      text.codeTypeface.fontFamily != null) {
    return data;
  }
  return (_named[data] ??= {})[platform] ??= data.copyWith(
    textTheme: text.on(platform),
  );
}
