/// How many of [count] options go on a line of at most [most], so that no line
/// has only one.
int ledgerPerLine(int count, int most) {
  if (count <= most) return count < 1 ? 1 : count;
  for (var n = most; n >= 2; n--) {
    final rest = count % n;
    if (rest == 0 || rest >= 2) return n;
  }
  return 1;
}
