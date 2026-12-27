// The colours are those of Spectrum 2 in React Spectrum.
// Copyright Adobe, Apache License 2.0; changed into Dart.
// See THIRD_PARTY_NOTICES.

import 'package:flutter/painting.dart';

/// The one colour a part takes on a picture or a coloured ground, where greys
/// would not show.
///
/// {@category Theme}
enum SpectrumStaticColor {
  /// White, for a dark ground.
  white,

  /// Black, for a light one.
  black;

  /// The colour of the words on a piece filled with this one.
  Color get opposite =>
      this == white ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

  /// This colour at [step], from 25 (clear) to 1000 (solid).
  Color operator [](int step) {
    final share = this == white
        ? switch (step) {
            <= 25 => 0.0,
            <= 50 => 0.04,
            <= 75 => 0.07,
            <= 100 => 0.11,
            <= 200 => 0.14,
            <= 300 => 0.17,
            <= 400 => 0.21,
            <= 500 => 0.39,
            <= 600 => 0.51,
            <= 700 => 0.66,
            <= 800 => 0.85,
            <= 900 => 0.94,
            _ => 1.0,
          }
        : switch (step) {
            <= 25 => 0.0,
            <= 50 => 0.03,
            <= 75 => 0.05,
            <= 100 => 0.09,
            <= 200 => 0.12,
            <= 300 => 0.15,
            <= 400 => 0.22,
            <= 500 => 0.44,
            <= 600 => 0.56,
            <= 700 => 0.69,
            <= 800 => 0.84,
            <= 900 => 0.93,
            _ => 1.0,
          };
    return this == white
        ? Color.fromRGBO(255, 255, 255, share)
        : Color.fromRGBO(0, 0, 0, share);
  }
}
