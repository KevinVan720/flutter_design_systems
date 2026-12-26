import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

class ShowPrices extends StatefulWidget {
  const ShowPrices({super.key});
  @override
  State<ShowPrices> createState() => _ShowPricesState();
}

class _ShowPricesState extends State<ShowPrices> {
  // How many rooms there are at $0, $5, $10 and so on.
  static const rooms = [
    ...[0, 1, 1, 2, 3, 5, 6, 8, 7, 8, 6],
    ...[5, 5, 4, 3, 3, 2, 1, 1, 1, 0],
  ];

  var prices = const RawRangeValues(20, 60);

  bool inside(int i) => i * 5 >= prices.start && i * 5 <= prices.end;

  int get found {
    var sum = 0;
    for (final (i, count) in rooms.indexed) {
      if (inside(i)) sum += count;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final t = TermTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Large text on a phone: bars and slider get smaller together.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        for (final (i, count) in rooms.indexed)
                          TextSpan(
                            text: ' ▁▂▃▄▅▆▇█'[count],
                            style: TextStyle(
                              color: inside(i) ? t.accent : t.rule,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // A cell more at each end: a handle stands under its own bar.
                SizedBox(
                  width: context.termGrid.cols(rooms.length + 2),
                  child: TermRangeSlider(
                    values: prices,
                    max: 100,
                    divisions: 20,
                    startLabel: 'Minimum price',
                    endLabel: 'Maximum price',
                    onChanged: (next) => setState(() => prices = next),
                    semanticFormatterCallback: (price) => '\$${price.round()}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$found rooms, '
            '\$${prices.start.round()} to \$${prices.end.round()}',
          ),
        ],
      ),
    );
  }
}
