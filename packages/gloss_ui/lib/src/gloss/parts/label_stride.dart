// How crowded labels thin: a chart's steps along its foot, its figures up
// its scale.

/// Every how manyth of [n] labels to show in a row, so that they stand evenly:
/// as many as [fits] allows, reaching as far as they can. Null when not even
/// one fits.
int? glossLabelStride(int n, bool Function(int every) fits) {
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
