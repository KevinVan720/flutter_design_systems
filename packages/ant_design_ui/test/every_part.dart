import 'package:ant_design_ui/ant_design_ui.dart';

void none() {}
void any(Object? value) {}

const List<Widget> _tasks = [
  AntListItem(title: Text('Proof the studio map'), onPressed: none),
  AntListItem(
    title: Text('Budget review'),
    description: Text('Open studio'),
    leading: AntIcon(AntIcons.folderOutlined),
    extra: Text('2 h'),
    onPressed: none,
  ),
  AntListItem(title: Text('Archive'), enabled: false, onPressed: none),
];

const List<AntMenuItem<String>> _places = [
  AntMenuItem(
    value: 'today',
    label: 'Today',
    icon: AntIcon(AntIcons.calendarOutlined),
  ),
  AntMenuItem(
    value: 'projects',
    label: 'Projects',
    icon: AntIcon(AntIcons.folderOutlined),
    children: [
      AntMenuItem(value: 'film', label: 'Harbour film'),
      AntMenuItem(value: 'guide', label: 'Museum guide'),
    ],
  ),
  AntMenuItem.group(
    label: 'Studio',
    children: [
      AntMenuItem(value: 'people', label: 'People'),
      AntMenuItem(value: 'settings', label: 'Settings', enabled: false),
    ],
  ),
];

/// Every part by its name, as an app would have it on a page.
final Map<String, Widget Function()> everyPart = {
  for (final type in AntButtonType.values)
    '${type.name} button': () => AntButton(
      type: type,
      onPressed: none,
      icon: const AntIcon(AntIcons.plusOutlined),
      child: const Text('New task'),
    ),
  'dangerous button': () => const AntButton(
    type: AntButtonType.primary,
    danger: true,
    onPressed: none,
    child: Text('Delete'),
  ),
  'loading button': () =>
      const AntButton(loading: true, onPressed: none, child: Text('Publish')),
  'icon button': () => const AntButton.icon(
    onPressed: none,
    icon: AntIcon(AntIcons.editOutlined),
    semanticLabel: 'Edit',
  ),
  'input': () => const AntInput(
    labelText: 'Name',
    hintText: 'As on the passport',
    helperText: 'Only the team reads it',
  ),
  'input in error': () => const AntInput(
    labelText: 'Email',
    required: true,
    errorText: 'Add the part after the @',
  ),
  for (final variant in AntFieldVariant.values)
    '${variant.name} input': () => AntInput(
      semanticLabel: 'Budget',
      variant: variant,
      prefix: const AntIcon(AntIcons.userOutlined),
      suffix: const Text('EUR'),
    ),
  'text area': () => const AntInput(
    labelText: 'Notes',
    minLines: 3,
    maxLines: 6,
    maxLength: 200,
    showCount: true,
  ),
  'search': () => const AntSearch(hintText: 'Search tasks'),
  'search with a button': () =>
      const AntSearch(hintText: 'Search tasks', enterButton: true),
  'select': () => const AntSelect<String>(
    labelText: 'Stage',
    value: 'Design',
    onChanged: any,
    options: [
      AntSelectOption(value: 'Research', label: 'Research'),
      AntSelectOption(value: 'Design', label: 'Design'),
    ],
  ),
  'form': () => const AntForm(
    children: [
      AntInput(labelText: 'Title'),
      AntInput(labelText: 'Client', helperText: 'Shown on the invoice'),
      AntSelect<String>(
        labelText: 'Stage',
        hintText: 'Choose a stage',
        value: null,
        onChanged: any,
        options: [AntSelectOption(value: 'Design', label: 'Design')],
      ),
    ],
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      AntCheckbox(value: true, onChanged: any, label: Text('Email')),
      AntCheckbox(value: false, onChanged: any, label: Text('Post')),
      AntSwitch(value: false, onChanged: any, semanticLabel: 'Reminders'),
      AntSwitch(
        value: true,
        onChanged: any,
        semanticLabel: 'Sounds',
        checkedChild: Text('On'),
        uncheckedChild: Text('Off'),
      ),
    ],
  ),
  'radio group': () => AntRadioGroup<String>(
    options: const ['Daily', 'Weekly', 'Monthly'],
    labelOf: (value) => value,
    groupValue: 'Weekly',
    onChanged: any,
  ),
  'segmented': () => const AntSegmented<String>(
    value: 'Week',
    onChanged: any,
    segments: [
      AntSegment(value: 'Day', label: 'Day'),
      AntSegment(value: 'Week', label: 'Week'),
      AntSegment(value: 'Month', label: 'Month'),
    ],
  ),
  for (final type in AntTabsType.values)
    '${type.name} tabs': () => AntTabs(
      type: type,
      selectedIndex: 0,
      onChanged: any,
      tabs: const [
        AntTab(label: 'Overview'),
        AntTab(label: 'Files', icon: AntIcon(AntIcons.folderOutlined)),
        AntTab(label: 'Comments'),
      ],
    ),
  'menu': () =>
      const AntMenu<String>(items: _places, value: 'film', onChanged: any),
  'dark menu': () => const AntMenu<String>(
    items: _places,
    value: 'today',
    dark: true,
    onChanged: any,
  ),
  'collapsed menu': () => const AntMenu<String>(
    items: _places,
    value: 'today',
    collapsed: true,
    onChanged: any,
  ),
  'menu along the top': () => const AntMenu<String>(
    items: _places,
    value: 'today',
    mode: AntMenuMode.horizontal,
    onChanged: any,
  ),
  'dropdown': () => AntDropdown(
    builder: (context, list) =>
        AntButton(onPressed: list.toggle, child: const Text('More')),
    items: const [
      AntDropdownItem(label: 'Copy', onPressed: none),
      AntDropdownItem.divider(),
      AntDropdownItem(label: 'Delete', danger: true, onPressed: none),
    ],
  ),
  'card': () => const AntCard(
    title: Text('Harbour film'),
    extra: Text('Open'),
    actions: [
      AntButton.icon(
        type: AntButtonType.text,
        onPressed: none,
        icon: AntIcon(AntIcons.editOutlined),
        semanticLabel: 'Edit',
      ),
    ],
    child: Text('Six minutes, for the museum'),
  ),
  'card that opens': () => const AntCard(
    onPressed: none,
    child: Text('Six minutes, for the museum'),
  ),
  'list': () => const AntList(
    header: Text('Today'),
    footer: Text('Three tasks'),
    children: _tasks,
  ),
  'list in a box': () =>
      const AntList(bordered: true, inset: true, children: _tasks),
  'tags': () => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final variant in AntTagVariant.values) ...[
        for (final status in AntStatus.values)
          AntTag(status: status, variant: variant, child: const Text('Late')),
        for (final hue in AntHue.values)
          AntTag(hue: hue, variant: variant, child: const Text('Film')),
      ],
      const AntTag(onClose: none, child: Text('Draft')),
      const AntCheckableTag(checked: true, onChanged: any, child: Text('Mine')),
      const AntCheckableTag(checked: false, onChanged: any, child: Text('All')),
    ],
  ),
  'badges': () => Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      const AntBadge(count: 120, child: AntIcon(AntIcons.homeOutlined)),
      const AntBadge.dot(child: AntIcon(AntIcons.homeOutlined)),
      for (final status in AntStatus.values)
        AntBadge.status(status: status, label: Text(status.name)),
    ],
  ),
  'spinner': () => const AntSpin(),
  'nav bar': () => const AntNavBar(
    title: Text('Tasks'),
    actions: [
      AntNavBarAction(
        icon: AntIcon(AntIcons.plusOutlined),
        semanticLabel: 'New',
        onPressed: none,
      ),
    ],
  ),
  'tab bar': () => const AntTabBar(
    selectedIndex: 0,
    onChanged: any,
    items: [
      AntTabBarItem(label: 'Today', icon: AntIcon(AntIcons.homeOutlined)),
      AntTabBarItem(
        label: 'Tasks',
        icon: AntIcon(AntIcons.checkCircleFilled),
        badge: AntBadge(count: 5),
      ),
      AntTabBarItem(label: 'Chats', icon: AntIcon(AntIcons.userOutlined)),
    ],
  ),
  'picker': () => AntPicker(
    semanticLabel: 'Hour',
    selection: const [1],
    onChanged: any,
    columns: [AntPickerColumn(itemCount: 24, itemLabel: (hour) => '$hour')],
  ),
  'swiped row': () => const AntSwipeAction(
    endActions: [
      AntSwipeButton(label: 'Done', primary: true, onPressed: none),
      AntSwipeButton(label: 'Delete', danger: true, onPressed: none),
    ],
    child: AntListItem(title: Text('Budget review'), onPressed: none),
  ),
};

/// Each part that opens over the page, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'modal': (context) => showAntModal<void>(
    context: context,
    builder: (context) => AntModal(
      title: const Text('Share the film'),
      actions: [
        AntButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const AntButton(
          type: AntButtonType.primary,
          onPressed: none,
          child: Text('Share'),
        ),
      ],
      child: const Text('Everyone with the link can watch it.'),
    ),
  ),
  'question': (context) => showAntConfirm(
    context: context,
    title: const Text('Delete the film?'),
    content: const Text('Its comments and versions go with it.'),
    okLabel: 'Delete',
    danger: true,
  ),
  'action sheet': (context) => showAntActionSheet(
    context: context,
    extra: const Text('Harbour film'),
    actions: const [
      AntAction('Duplicate', onPressed: none),
      AntAction('Delete', danger: true, onPressed: none),
    ],
  ),
  'popup': (context) => showAntPopup<void>(
    context: context,
    semanticLabel: 'Filters',
    builder: (context) => const Padding(
      padding: EdgeInsets.all(24),
      child: AntSearch(hintText: 'Search tasks'),
    ),
  ),
  'picker panel': (context) => showAntPicker(
    context: context,
    title: const Text('Stage'),
    selection: const [1],
    columns: [
      AntPickerColumn(
        itemCount: 3,
        itemLabel: (i) => const ['Research', 'Design', 'Review'][i],
      ),
    ],
  ),
};
