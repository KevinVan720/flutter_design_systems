import 'package:backlit_ui/backlit_ui.dart';

void none() {}
void any(Object? value) {}

const places = [
  BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Today'),
  BacklitDestination(
    icon: BacklitIcon(BacklitIcons.folder),
    label: 'Projects',
    badge: '3',
  ),
  BacklitDestination(icon: BacklitIcon(BacklitIcons.chart), label: 'Reports'),
];
const view = [
  BacklitSegment(value: 1, label: 'List'),
  BacklitSegment(value: 2, label: 'Board'),
];
final first = DateTime(2020), last = DateTime(2032);
final today = DateTime(2026, 6, 16);

/// A part with a controller made for it and disposed with it.
class _Owned<C extends ChangeNotifier> extends StatefulWidget {
  const _Owned({required this.create, required this.builder});

  final C Function() create;
  final Widget Function(C controller) builder;

  @override
  State<_Owned<C>> createState() => _OwnedState<C>();
}

class _OwnedState<C extends ChangeNotifier> extends State<_Owned<C>> {
  late final C _controller = widget.create();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

/// Each part by its name, as an app writes it.
final Map<String, Widget Function()> everyPart = {
  ..._largeParts,
  'buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      BacklitButton.primary(onPressed: none, child: Text('Save')),
      BacklitButton(onPressed: none, child: Text('Add to today')),
      BacklitButton.text(onPressed: none, child: Text('Later')),
      BacklitButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'button group': () => const BacklitButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      BacklitButtonGroupItem(label: 'Smaller', onPressed: none),
      BacklitButtonGroupItem(label: 'Larger', onPressed: none),
    ],
  ),
  'toggle group': () => const BacklitToggleGroup<int>(
    semanticLabel: 'View',
    options: view,
    selected: {1},
    onSelectionChanged: any,
  ),
  'split button': () => const BacklitSplitButton.primary(
    label: 'Send',
    onPressed: none,
    actions: [BacklitSplitAction(label: 'Send later', onPressed: none)],
  ),
  'toolbar': () => const BacklitToolbar(
    semanticLabel: 'Text',
    children: [
      BacklitIconButton.plain(
        icon: BacklitIcon(BacklitIcons.edit),
        semanticLabel: 'Edit',
        onPressed: none,
      ),
      BacklitToolbarDivider(),
      BacklitIconButton.plain(
        icon: BacklitIcon(BacklitIcons.trash),
        semanticLabel: 'Delete',
        onPressed: none,
      ),
    ],
  ),
  'floating button': () => const BacklitFloatingActionButton(
    icon: BacklitIcon(BacklitIcons.add),
    label: Text('Write'),
    onPressed: none,
  ),
  'link': () =>
      const BacklitLink(onPressed: none, child: Text('How hours are counted')),
  'banner': () => const BacklitBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [BacklitButton(onPressed: none, child: Text('Choose a plan'))],
    onDismiss: none,
  ),
  'app bar': () => const BacklitAppBar(
    title: Text('Studio map'),
    actions: [
      BacklitIconButton.plain(
        icon: BacklitIcon(BacklitIcons.more),
        semanticLabel: 'More',
        onPressed: none,
      ),
    ],
  ),
  'breadcrumb': () => const BacklitBreadcrumb(
    crumbs: [
      BacklitCrumb(label: 'Projects', onPressed: none),
      BacklitCrumb(label: 'Old town walk', onPressed: none),
      BacklitCrumb(label: 'Studio map'),
    ],
  ),
  'menu bar': () => const BacklitMenuBar(
    semanticLabel: 'Menus',
    menus: [
      BacklitMenuEntry(
        label: 'File',
        children: [BacklitMenuEntry(label: 'New', onPressed: none)],
      ),
      BacklitMenuEntry(
        label: 'Edit',
        children: [BacklitMenuEntry(label: 'Undo', onPressed: none)],
      ),
    ],
  ),
  'pagination': () =>
      const BacklitPagination(page: 4, count: 24, onChanged: any),
  'page dots': () =>
      const BacklitPageDots(pageCount: 5, page: 1, onPageChanged: any),
  'steps': () => const BacklitStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    current: 1,
  ),
  'navigation bar': () => const BacklitNavigationBar(
    destinations: places,
    selectedIndex: 0,
    onDestinationSelected: any,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: BacklitNavigationRail(
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'sidebar': () => const SizedBox(
    height: 400,
    child: BacklitNavigationRail(
      extended: true,
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'checkbox group': () => BacklitCheckboxGroup<int>(
    legendText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: any,
  ),
  'search field': () => const BacklitSearchField(hintText: 'Search tasks'),
  'password field': () => const BacklitPasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const BacklitNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: any,
  ),
  'one-time code': () =>
      const BacklitOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'combobox': () => BacklitCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: any,
  ),
  'tag input': () => const BacklitTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: any,
  ),
  'file upload': () => const BacklitFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: none,
    onRemoved: any,
  ),
  'rating': () => const BacklitRating(value: 3, onChanged: any),
  'range slider': () => const BacklitRangeSlider(
    values: BacklitRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: any,
  ),
  'calendar': () => BacklitCalendar(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: any,
  ),
  'range calendar': () => BacklitCalendar.range(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedRange: BacklitDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: any,
  ),
  'date picker': () => BacklitDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'date range picker': () => BacklitDateRangePicker(
    labelText: 'Leave',
    value: BacklitDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'date field': () =>
      const BacklitDateField(labelText: 'Born', value: null, onChanged: any),
  'typed day': () => BacklitDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: any,
  ),
  'time field': () => const BacklitTimeField(
    labelText: 'Starts at',
    value: BacklitTimeOfDay(hour: 9, minute: 15),
    onChanged: any,
  ),
  'ruler': () => const BacklitRulerPicker(
    value: 64,
    semanticLabel: 'Weight',
    onChanged: any,
  ),
  'dial': () => const BacklitDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: any,
  ),
  'wheels': () => BacklitWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      BacklitWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      BacklitWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: any,
  ),
  'colour picker': () => const BacklitColorPicker(
    value: Color(0xFF3F8F8A),
    showAlpha: true,
    onChanged: any,
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      BacklitCheckbox(value: true, onChanged: any, label: Text('Email')),
      BacklitCheckbox(value: false, onChanged: any, label: Text('Post')),
      BacklitSwitch(value: false, onChanged: any, label: Text('Reminders')),
      BacklitSwitch(value: true, onChanged: any, label: Text('Sounds')),
    ],
  ),
  'radio group': () => BacklitRadioGroup<int>(
    legendText: 'Delivery',
    options: const [1, 2],
    labelOf: (way) => 'Way $way',
    groupValue: 1,
    onChanged: any,
  ),
  'segmented button': () => const BacklitSegmentedButton<int>(
    semanticLabel: 'View',
    segments: view,
    value: 1,
    onChanged: any,
  ),
  'chips': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      BacklitChip(label: Text('Saved'), selected: true, onSelected: any),
      BacklitChip(label: Text('Unread'), selected: false, onSelected: any),
    ],
  ),
  'slider': () =>
      const BacklitSlider(value: 0.4, semanticLabel: 'Volume', onChanged: any),
  'text field': () =>
      const BacklitTextField(labelText: 'Name', hintText: 'As on the passport'),
  'select': () => const BacklitSelect<String>(
    labelText: 'Paper',
    items: [
      BacklitSelectItem(value: 'A4', label: 'A4'),
      BacklitSelectItem(value: 'A3', label: 'A3'),
    ],
    value: 'A4',
    onChanged: any,
  ),
  'list group': () => const BacklitListGroup(
    divided: true,
    header: Text('Reminders'),
    children: [
      BacklitListTile(title: Text('Every day'), onTap: none),
      BacklitListTile(title: Text('Every week'), selected: true, onTap: none),
    ],
  ),
  'card': () => const BacklitCard(onTap: none, child: Text('Studio map')),
  'accordion': () => const BacklitAccordion<String>(
    children: [
      BacklitDisclosure(
        value: 'returns',
        title: Text('Can I send it back?'),
        child: Text('Within thirty days.'),
      ),
      BacklitDisclosure(
        value: 'repairs',
        title: Text('Do you repair it?'),
        child: Text('Bring it to the workshop.'),
      ),
    ],
  ),
  'reorderable list': () => BacklitReorderableList<String>(
    items: const ['Lisbon', 'Porto'],
    labelOf: (stop) => stop,
    shrinkWrap: true,
    onReorder: (_, _) {},
  ),
  'split view': () => const SizedBox(
    height: 120,
    child: BacklitSplitView(
      semanticLabel: 'Width of the list',
      minFirst: 60,
      minSecond: 60,
      first: Text('List'),
      second: Text('File'),
    ),
  ),
  'carousel': () => BacklitCarousel(
    itemCount: 3,
    height: 120,
    semanticLabel: 'Rooms',
    itemBuilder: (context, index) => BacklitCard(child: Text('Room $index')),
  ),
  'column chart': () => const BacklitBarChart(
    semanticLabel: 'Hours this week',
    categories: ['Mon', 'Tue', 'Wed'],
    series: [
      BacklitChartSeries(
        label: 'Hours',
        points: [
          BacklitChartPoint(0, 6),
          BacklitChartPoint(1, 7),
          BacklitChartPoint(2, 5),
        ],
      ),
    ],
  ),
  'heatmap': () => const BacklitHeatmap(
    semanticLabel: 'Visits',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9', '12', '15'],
    values: [
      [2, 8, 6],
      [4, null, 7],
    ],
  ),
  'stat': () => const BacklitStat(
    label: 'Revenue',
    value: '12 400',
    change: '12%',
    trend: BacklitStatTrend.up,
    comparison: 'vs last month',
  ),
  'timeline': () => const BacklitTimeline(
    entries: [
      BacklitTimelineEntry(title: Text('Packed'), time: Text('09:10')),
      BacklitTimelineEntry(
        title: Text('On its way'),
        status: BacklitTimelineStatus.current,
      ),
      BacklitTimelineEntry(
        title: Text('Delivered'),
        status: BacklitTimelineStatus.upcoming,
      ),
    ],
  ),
  'work': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      BacklitWorkMark(state: BacklitWorkState.working),
      BacklitSpinner(),
      SizedBox(
        width: 120,
        child: BacklitProgressBar(value: 0.4, semanticLabel: 'Sending'),
      ),
      BacklitSkeleton(width: 120, height: 20),
      BacklitTag(label: Text('Running'), active: true),
      BacklitBadge(label: '3'),
    ],
  ),
  'code': () => BacklitCodeBlock('flutter pub get', label: 'Terminal'),
  'sound': () => const BacklitSoundBars(
    levels: [0.2, 0.7, 0.4, 0.9, 0.5],
    position: Duration(seconds: 2),
    duration: Duration(seconds: 9),
    onSeek: any,
  ),
  'table': () => const BacklitTable(
    semanticLabel: 'Costs',
    columns: [
      BacklitTableColumn(label: Text('Item')),
      BacklitTableColumn(label: Text('Cost'), numeric: true),
    ],
    rows: [
      [Text('Paper'), Text('£4')],
      [Text('Ink'), Text('£7')],
    ],
  ),
  'data table': () => _Owned<BacklitDataTableController<(String, int)>>(
    create: () => BacklitDataTableController(
      rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
      rowKey: (item) => item.$1,
      columns: [
        BacklitDataColumn(
          id: 'item',
          label: 'Item',
          sortKey: (item) => item.$1,
        ),
        BacklitDataColumn(
          id: 'units',
          label: 'Units',
          numeric: true,
          sortKey: (item) => item.$2,
        ),
      ],
    ),
    builder: (stock) => BacklitDataTable(
      controller: stock,
      cellBuilder: (context, item, column) =>
          Text(column.id == 'item' ? item.$1 : '${item.$2}'),
    ),
  ),
  'tree': () => _Owned<BacklitTreeController<String>>(
    create: () => BacklitTreeController(
      roots: const ['Files'],
      childrenOf: (folder) =>
          folder == 'Files' ? const ['Notes', 'Maps'] : const [],
    ),
    builder: (folders) => BacklitTree(
      semanticLabel: 'Folders',
      controller: folders,
      labelOf: (folder) => folder,
    ),
  ),
  'swipe actions': () => const BacklitSwipeActions(
    endActions: [BacklitSwipeAction(label: 'Archive', onPressed: none)],
    child: BacklitListTile(title: Text('Route note'), onTap: none),
  ),
  'line chart': () => const BacklitLineChart(
    height: 180,
    semanticLabel: 'January, daily balance',
    categories: ['1', '2', '3'],
    series: [
      BacklitChartSeries(
        label: 'Balance',
        points: [
          BacklitChartPoint(0, 90),
          BacklitChartPoint(1, 100),
          BacklitChartPoint(2, 94),
        ],
      ),
    ],
  ),
  'donut chart': () => const BacklitDonutChart(
    size: 168,
    semanticLabel: 'Budget by category',
    slices: [
      BacklitPieSlice(label: 'Supplies', value: 50),
      BacklitPieSlice(label: 'Travel', value: 30),
      BacklitPieSlice(label: 'Fees', value: 20),
    ],
  ),
  'gauge': () => const BacklitGauge(
    value: 72,
    max: 100,
    label: Text('Storage'),
    semanticLabel: 'Storage',
    valueFormat: BacklitChartValueFormat(suffix: ' GB'),
  ),
  'meter': () => const BacklitMeter(
    value: 0.4,
    semanticLabel: 'Room capacity',
    semanticValue: '3 of 8 places',
  ),
  'description list': () => const BacklitDescriptionList(
    items: [
      BacklitDescription(term: Text('Room'), details: Text('Hall')),
      BacklitDescription(term: Text('Day'), details: Text('Monday')),
    ],
  ),
  'avatars': () => const BacklitAvatarGroup(
    max: 2,
    semanticLabel: 'Ana Lee, Jo Ray, Kim Yu',
    children: [
      BacklitAvatar(initials: 'AL', semanticLabel: 'Ana Lee'),
      BacklitAvatar(initials: 'JR', semanticLabel: 'Jo Ray'),
      BacklitAvatar(initials: 'KY', semanticLabel: 'Kim Yu'),
    ],
  ),
  'status view': () => const BacklitStatusView(
    tone: BacklitTone.danger,
    title: Text('Files unavailable'),
    message: Text('The connection was interrupted.'),
    actions: [BacklitButton(onPressed: none, child: Text('Retry'))],
  ),
  'chat bubbles': () => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      BacklitChatBubble(
        side: BacklitChatSide.incoming,
        text: 'Are we still on for tonight?',
        sender: 'Ana',
        time: DateTime(2026, 11, 12, 18, 1),
      ),
      BacklitChatBubble(
        side: BacklitChatSide.outgoing,
        text: 'Yes, see you at six',
        time: DateTime(2026, 11, 12, 18, 4),
        status: BacklitChatStatus.failed,
        onRetry: none,
      ),
    ],
  ),
  'key': () => const BacklitKbd('Esc'),
};

Widget _picture(BuildContext context) =>
    const ColoredBox(color: Color(0xFFB05A3C));

const _pictures = [
  RawViewerImage.builder(
    _picture,
    size: Size(1200, 800),
    title: 'The old studio',
  ),
  RawViewerImage.builder(
    _picture,
    size: Size(1200, 800),
    title: 'The new studio',
  ),
];

// The parts that hold a piece of work: the large ones.
final Map<String, Widget Function()> _largeParts = {
  'slide to confirm': () =>
      const BacklitSlideToConfirm(label: 'Slide to pay', onConfirm: none),
  'hold to confirm': () => const BacklitHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: none,
  ),
  'mentions': () => _Owned<RawMentionsController>(
    create: () => RawMentionsController(
      text: '@Ana Lee can look at it',
      mentions: const [RawMention(start: 0, text: '@Ana Lee')],
    ),
    builder: (note) => BacklitMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ana Lee')],
        ),
      ],
      child: BacklitTextField(labelText: 'Comment', controller: note),
    ),
  ),
  'suggested text': () => _Owned<TextEditingController>(
    create: () => TextEditingController(text: 'Thank you'),
    builder: (reply) => BacklitTextField(
      labelText: 'Reply',
      controller: reply,
      suggestion: ' for the photos.',
    ),
  ),
  'small picture': () => const SizedBox(
    width: 160,
    height: 110,
    child: BacklitThumbnail(images: _pictures, index: 0),
  ),
  'board': () => SizedBox(
    height: 420,
    child: BacklitBoard<String>(
      columns: const [
        RawBoardColumn(
          id: 'todo',
          label: 'To do',
          items: ['Write the text', 'Book a room'],
        ),
        RawBoardColumn(id: 'done', label: 'Done', items: ['Order paper']),
      ],
      labelOf: (item) => item,
      onMove: (move) {},
      itemBuilder: (context, item) => Text(item),
    ),
  ),
  'data table with more': () => _Owned<BacklitDataTableController<String>>(
    create: () => BacklitDataTableController(
      rows: const ['Ink', 'Paper'],
      rowKey: (item) => item,
      columns: const [BacklitDataColumn(id: 'item', label: 'Item')],
    )..toggleExpanded('Ink'),
    builder: (stock) => BacklitDataTable(
      controller: stock,
      cellBuilder: (context, item, column) => Text(item),
      detailBuilder: (context, item) => Text('$item is on its way.'),
    ),
  ),
  'meter of parts': () => const BacklitMeter.parts(
    [
      RawMeterPart('Photos', 84),
      RawMeterPart('Videos', 61),
      RawMeterPart('Other', 9),
    ],
    total: 256,
    freeLabel: 'Free',
    semanticLabel: 'Storage',
  ),
};
