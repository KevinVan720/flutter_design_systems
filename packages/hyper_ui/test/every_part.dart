import 'package:hyper_ui/hyper_ui.dart';

void _none() {}
void _any(Object? value) {}

const _places = [
  HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
  HyperDestination(
    icon: HyperIcon(HyperIcons.checklist),
    label: 'Tasks',
    badge: '3',
  ),
  HyperDestination(icon: HyperIcon(HyperIcons.settings), label: 'Settings'),
];

/// One of every part, by its name.
final Map<String, Widget Function()> everyPart = {
  'button': () =>
      const HyperButton(onPressed: _none, child: Text('Move the date')),
  'main button': () => const HyperButton.primary(
    onPressed: _none,
    icon: HyperIcon(HyperIcons.play),
    child: Text('Start the timer'),
  ),
  'text button': () =>
      const HyperButton.text(onPressed: _none, child: Text('Show all')),
  'deleting button': () => const HyperButton(
    isDestructiveAction: true,
    onPressed: _none,
    child: Text('Delete'),
  ),
  'small button': () => const HyperButton.primary(
    size: HyperButtonSize.small,
    onPressed: _none,
    child: Text('Save'),
  ),
  'icon button': () => const HyperIconButton(
    icon: HyperIcon(HyperIcons.star),
    semanticLabel: 'Star',
    onPressed: _none,
  ),
  'chosen icon button': () => const HyperIconButton(
    icon: HyperIcon(HyperIcons.star),
    semanticLabel: 'Star',
    isSelected: true,
    onPressed: _none,
  ),
  'floating button': () => const HyperFloatingActionButton(
    icon: HyperIcon(HyperIcons.add),
    semanticLabel: 'New task',
    onPressed: _none,
  ),
  'link': () => const HyperLink(onPressed: _none, child: Text('Read more')),
  'text field': () => const HyperTextField(
    labelText: 'Name',
    helperText: 'As it stands on the plan.',
  ),
  'wrong field': () => const HyperTextField(
    labelText: 'Email',
    errorText: 'This address is not complete.',
  ),
  'search field': () =>
      const HyperSearchField(hintText: 'Search tasks', showCancel: true),
  'checkbox': () => const HyperCheckbox(
    value: true,
    onChanged: _any,
    label: Text('Send by mail'),
  ),
  'radio': () => const HyperRadio<int>(
    value: 1,
    groupValue: 1,
    onChanged: _any,
    label: Text('Every week'),
  ),
  'radio group': () => HyperRadioGroup<String>(
    legendText: 'Size',
    options: const ['Small', 'Large'],
    groupValue: 'Small',
    labelOf: (size) => size,
    onChanged: _any,
  ),
  'switch': () =>
      const HyperSwitch(value: true, onChanged: _any, label: Text('Reminders')),
  'slider': () =>
      const HyperSlider(value: 0.4, onChanged: _any, semanticLabel: 'Volume'),
  'segments': () => const HyperSegmentedButton<int>(
    semanticLabel: 'Range',
    segments: [
      HyperSegment(value: 1, label: 'Day'),
      HyperSegment(value: 2, label: 'Week'),
    ],
    value: 1,
    onChanged: _any,
  ),
  'tabs': () => const HyperTabBar(
    semanticLabel: 'Task',
    tabs: [
      HyperTab(label: 'Details'),
      HyperTab(label: 'Notes', badge: '2'),
    ],
    selectedIndex: 0,
    onChanged: _any,
  ),
  'chip': () => const HyperChip(
    label: Text('Planning'),
    selected: true,
    onSelected: _any,
  ),
  'card': () => const HyperCard(onTap: _none, child: Text('This week')),
  'rows': () => const HyperListGroup(
    header: Text('Reminders'),
    footer: Text('Sent at nine in the morning.'),
    children: [
      HyperListTile(
        leading: HyperTile(
          icon: HyperIcon(HyperIcons.bell),
          color: Color(0xFFFF6700),
        ),
        title: Text('Every day'),
        subtitle: Text('The evening before'),
        trailing: Text('18:00'),
        showArrow: true,
        onTap: _none,
      ),
      HyperListTile(
        leading: HyperAvatar(initials: 'SO'),
        title: Text('Sam Okafor'),
        onTap: _none,
      ),
    ],
  ),
  'select': () => const HyperSelect<int>(
    labelText: 'Project',
    items: [
      HyperSelectItem(value: 1, label: 'Open studio'),
      HyperSelectItem(value: 2, label: 'Field guide'),
    ],
    value: 1,
    onChanged: _any,
  ),
  'progress bar': () =>
      const HyperProgressBar(value: 0.6, semanticLabel: 'Upload'),
  'running bar': () =>
      const HyperProgressBar(value: null, semanticLabel: 'Loading'),
  'spinner': () => const HyperSpinner(semanticLabel: 'Loading'),
  'bar': () => const HyperNavigationBar(
    destinations: _places,
    selectedIndex: 0,
    onDestinationSelected: _any,
  ),
  'app bar': () => const HyperAppBar(
    title: Text('Task details'),
    actions: [
      HyperIconButton.plain(
        icon: HyperIcon(HyperIcons.more),
        semanticLabel: 'More',
        onPressed: _none,
      ),
    ],
  ),
  'breadcrumb': () => const HyperBreadcrumb(
    crumbs: [
      HyperCrumb(label: 'Projects', onPressed: _none),
      HyperCrumb(label: 'Open studio'),
    ],
  ),
  'section header': () => const HyperSectionHeader(
    title: Text('This week'),
    trailing: Text('12 of 40'),
  ),
  'tooltip': () => const HyperTooltip(
    message: 'Share',
    child: HyperIconButton.plain(
      icon: HyperIcon(HyperIcons.share),
      semanticLabel: 'Share',
      onPressed: _none,
    ),
  ),
};

/// What opens over the page, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showHyperDialog<void>(
    context: context,
    builder: (context) => HyperDialog(
      title: const Text('Delete this task?'),
      content: const Text('Its time entries stay in the timesheet.'),
      actions: [
        HyperButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        HyperButton.primary(
          onPressed: () => Navigator.pop(context),
          child: const Text('Delete'),
        ),
      ],
    ),
  ),
  'sheet': (context) => showHyperBottomSheet<void>(
    context: context,
    title: const Text('Sort'),
    builder: (context) => const HyperListGroup(
      children: [
        HyperListTile(title: Text('By day'), onTap: _none),
        HyperListTile(title: Text('By name'), onTap: _none),
      ],
    ),
  ),
  'side sheet': (context) => showHyperSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    builder: (context) => const HyperListGroup(
      children: [HyperListTile(title: Text('Open studio'), onTap: _none)],
    ),
  ),
};
