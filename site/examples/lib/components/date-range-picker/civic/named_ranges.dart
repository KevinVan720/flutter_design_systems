import 'package:civic_ui/civic_ui.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _date(DateTime day) =>
    '${day.day} ${_months[day.month - 1]} ${day.year}';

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

  RawDateRange? period;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicDateRangePicker(
        labelText: 'Which days should the report cover?',
        value: period,
        firstDate: DateTime(2025),
        lastDate: today,
        currentDate: today,
        namedRanges: ranges,
        onChanged: (range) => setState(() => period = range),
      ),
      Text(switch (period) {
        null => 'No dates chosen',
        RawDateRange(:final start, end: null) => 'From ${_date(start)}',
        RawDateRange(:final start, :final end?) =>
          'From ${_date(start)} to ${_date(end)}',
      }),
    ],
  );
}
