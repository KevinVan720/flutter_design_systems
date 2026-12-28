import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class NamedRanges extends StatefulWidget {
  const NamedRanges({super.key});
  @override
  State<NamedRanges> createState() => _NamedRangesState();
}

class _NamedRangesState extends State<NamedRanges> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);
  static final ranges = [
    const RawNamedDateRange.today('Today'),
    RawNamedDateRange.lastDays(7, 'Last 7 days'),
    RawNamedDateRange.lastDays(30, 'Last 30 days'),
    const RawNamedDateRange.thisMonth('This month'),
    const RawNamedDateRange.lastMonth('Last month'),
  ];

  final period = RawCalendarController(
    firstDate: DateTime(2025),
    lastDate: today,
    currentDate: today,
    mode: RawCalendarMode.range,
  );
  @override
  void dispose() {
    period.dispose();
    super.dispose();
  }

  String shown(BuildContext context) {
    final start = period.selectedRange?.start;
    final end = period.selectedRange?.end;
    if (start == null || end == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2DateRangePicker(
            controller: period,
            months: 1,
            namedRanges: ranges,
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: period,
            builder: (context, _) => Text(shown(context)),
          ),
        ],
      ),
    ),
  );
}
