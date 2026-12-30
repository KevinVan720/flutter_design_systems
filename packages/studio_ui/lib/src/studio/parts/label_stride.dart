// How crowded labels thin: a chart's steps along its foot, its figures up
// its scale.

/// Which of [n] labels to show so that they don't touch: 1 for every one, 2 for
/// every second and so on. It is the least for which [fits] is true, made
/// larger as long as it shows as many, so that the last label stands near the
/// end. Null when not even the first fits.
int? studioLabelStride(int n, bool Function(int every) fits) {
  for (var every = 1; every <= (n < 1 ? 1 : n); every++) {
    if (!fits(every)) continue;
    // Kept: the first, then every [every]th up to the last.
    final kept = (n - 1) ~/ every + 1;
    if (kept > 1) {
      for (var wide = (n - 1) ~/ (kept - 1); wide > every; wide--) {
        if (fits(wide)) return wide;
      }
    }
    return every;
  }
  return null;
}
