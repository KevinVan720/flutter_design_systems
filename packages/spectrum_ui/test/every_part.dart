import 'package:spectrum_ui/spectrum_ui.dart';

void none() {}
void any(Object? value) {}

/// Each part by its name, as an app writes it.
final Map<String, Widget Function()> everyPart = {
  'buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      SpectrumButton(
        onPressed: none,
        variant: SpectrumButtonVariant.accent,
        child: Text('Publish'),
      ),
      SpectrumButton(onPressed: none, child: Text('Save')),
      SpectrumButton(
        onPressed: none,
        variant: SpectrumButtonVariant.secondary,
        child: Text('Later'),
      ),
      SpectrumButton(
        onPressed: none,
        variant: SpectrumButtonVariant.negative,
        child: Text('Delete'),
      ),
      SpectrumButton(
        onPressed: none,
        fillStyle: SpectrumFillStyle.outline,
        icon: SpectrumIcon(SpectrumIcons.add),
        child: Text('New project'),
      ),
      SpectrumButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'action buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      SpectrumActionButton(onPressed: none, child: Text('Edit')),
      SpectrumActionButton(onPressed: none, quiet: true, child: Text('Copy')),
      SpectrumActionButton.icon(
        onPressed: none,
        icon: SpectrumIcon(SpectrumIcons.edit),
        semanticLabel: 'Edit',
      ),
      SpectrumToggleButton(
        isSelected: true,
        onChanged: any,
        child: Text('Pinned'),
      ),
      SpectrumCloseButton(onPressed: none),
    ],
  ),
  'action button group': () => const SpectrumActionButtonGroup(
    density: SpectrumGroupDensity.compact,
    children: [
      SpectrumActionButton(onPressed: none, child: Text('Cut')),
      SpectrumActionButton(onPressed: none, child: Text('Copy')),
    ],
  ),
  'toggle button group': () => const SpectrumToggleButtonGroup<int>(
    semanticLabel: 'Text',
    options: [
      SpectrumToggleOption(value: 1, label: 'Bold'),
      SpectrumToggleOption(value: 2, label: 'Italic'),
    ],
    selected: {1},
    onSelectionChanged: any,
  ),
  'text field': () => const SpectrumTextField(
    labelText: 'Name',
    hintText: 'As on the passport',
  ),
  'text field in error': () => const SpectrumTextField(
    labelText: 'Email',
    required: true,
    errorText: 'Add the part after the @',
  ),
  'text area': () => const SpectrumTextField(
    labelText: 'Notes',
    helperText: 'Only the team reads them',
    minLines: 3,
    maxLines: null,
  ),
  'search field': () => const SpectrumSearchField(hintText: 'Search tasks'),
  'picker': () => const SpectrumPicker<String>(
    labelText: 'Paper',
    items: [
      SpectrumPickerItem(value: 'A4', label: 'A4'),
      SpectrumPickerItem(value: 'A3', label: 'A3'),
    ],
    value: 'A4',
    onChanged: any,
  ),
  'quiet picker': () => const SpectrumPicker<String>(
    semanticLabel: 'Sort by',
    quiet: true,
    items: [
      SpectrumPickerItem(value: 'name', label: 'Name'),
      SpectrumPickerItem(value: 'date', label: 'Date changed'),
    ],
    value: 'name',
    onChanged: any,
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      SpectrumCheckbox(value: true, onChanged: any, label: Text('Email')),
      SpectrumCheckbox(value: false, onChanged: any, label: Text('Post')),
      SpectrumSwitch(value: false, onChanged: any, label: Text('Reminders')),
      SpectrumSwitch(value: true, onChanged: any, label: Text('Sounds')),
    ],
  ),
  'checkbox group': () => SpectrumCheckboxGroup<int>(
    labelText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: any,
  ),
  'radio group': () => SpectrumRadioGroup<int>(
    labelText: 'Delivery',
    options: const [1, 2],
    labelOf: (way) => 'Way $way',
    groupValue: 1,
    onChanged: any,
  ),
  'segmented control': () => const SpectrumSegmentedControl<int>(
    semanticLabel: 'View',
    segments: [
      SpectrumSegment(value: 1, label: 'List'),
      SpectrumSegment(value: 2, label: 'Board'),
    ],
    value: 1,
    onChanged: any,
  ),
  'tabs': () => const SpectrumTabs(
    tabs: [
      SpectrumTab(label: 'Tasks'),
      SpectrumTab(label: 'Files'),
      SpectrumTab(label: 'Comments'),
    ],
    selectedIndex: 0,
    onChanged: any,
  ),
  'tabs in a column': () => const SpectrumTabs(
    direction: Axis.vertical,
    tabs: [
      SpectrumTab(label: 'Tasks'),
      SpectrumTab(label: 'Files'),
    ],
    selectedIndex: 0,
    onChanged: any,
  ),
  'card': () => const SpectrumCard(
    title: Text('Harbour film'),
    description: Text('Six minutes, for the museum'),
    onPressed: none,
  ),
  'chosen card': () => const SpectrumCard(
    preview: ColoredBox(color: Color(0xFF8AA9D6)),
    title: Text('Harbour film'),
    isSelected: true,
    onSelectedChanged: any,
  ),
  'list': () => const SpectrumList(
    children: [
      SpectrumListTile(title: Text('Research'), onPressed: none),
      SpectrumListTile(
        title: Text('Design'),
        description: Text('Three files'),
        leading: SpectrumIcon(SpectrumIcons.folder),
        onPressed: none,
      ),
      SpectrumListTile(
        title: Text('Review'),
        isSelected: true,
        onSelectedChanged: any,
      ),
    ],
  ),
  'progress': () => const Column(
    spacing: 12,
    children: [
      SpectrumProgressBar(value: 0.4, labelText: 'Uploading'),
      SpectrumProgressCircle(value: 0.4, semanticLabel: 'Uploading'),
      SpectrumProgressCircle(),
    ],
  ),
  'links': () => const Wrap(
    spacing: 16,
    children: [
      SpectrumLink(onPressed: none, child: Text('Read the guide')),
      SpectrumLink(
        onPressed: none,
        quiet: true,
        secondary: true,
        child: Text('All projects'),
      ),
    ],
  ),
  'badges': () => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final fill in SpectrumBadgeFill.values)
        for (final tone in SpectrumTone.values)
          SpectrumBadge(tone: tone, fillStyle: fill, child: const Text('Late')),
      const SpectrumStatusLight(
        tone: SpectrumTone.positive,
        child: Text('On time'),
      ),
      const SpectrumStatusLight(child: Text('Paused')),
      const SpectrumNotificationBadge(
        count: 12,
        child: SpectrumIcon(SpectrumIcons.bell),
      ),
    ],
  ),
  'avatars': () => const SpectrumAvatarGroup(
    max: 2,
    size: 32,
    labelText: 'Four people',
    children: [
      SpectrumAvatar(initials: 'AL', size: 32),
      SpectrumAvatar(initials: 'MK', size: 32, hue: SpectrumHue.purple),
      SpectrumAvatar(size: 32),
      SpectrumAvatar(size: 32),
    ],
  ),
  'tags': () => const SpectrumTagGroup(
    labelText: 'Kinds',
    helperText: 'Used by the search',
    children: [
      SpectrumTag(label: Text('Film'), selected: true, onSelected: any),
      SpectrumTag(label: Text('Print'), selected: false, onSelected: any),
      SpectrumTag(label: Text('Web'), onRemoved: none),
      SpectrumTag(label: Text('Map'), selected: true, onRemoved: none),
      SpectrumTag(label: Text('Sound')),
    ],
  ),
  'meter': () => const SpectrumMeter(
    labelText: 'Storage',
    value: 0.82,
    high: 0.8,
    optimum: 0,
  ),
  'tooltip': () => const SpectrumTooltip(
    message: 'Change the words',
    child: SpectrumActionButton.icon(
      onPressed: none,
      icon: SpectrumIcon(SpectrumIcons.edit),
      semanticLabel: 'Edit',
    ),
  ),
  'number field': () => const SpectrumNumberField(
    labelText: 'Hours',
    value: 12,
    suffix: Text('h'),
    onChanged: any,
  ),
  'combo box': () => const SpectrumComboBox<String>(
    labelText: 'City',
    options: ['Lisbon', 'Lyon', 'Turin'],
    value: 'Lyon',
    onSelected: any,
  ),
  'password field': () => const SpectrumPasswordField(labelText: 'Password'),
  'inline alerts': () => Column(
    spacing: 12,
    children: [
      for (final fill in SpectrumAlertFill.values)
        for (final tone in SpectrumTone.values)
          SpectrumInlineAlert(
            tone: tone,
            fillStyle: fill,
            title: const Text('Your trial ends on Friday'),
            message: const Text('Choose a plan to keep the reports.'),
            onDismiss: tone == SpectrumTone.neutral ? none : null,
          ),
    ],
  ),
  'keys and dividers': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      SpectrumKbd(label: '⌘K'),
      SpectrumDivider(),
      SpectrumDivider(size: SpectrumDividerSize.l),
    ],
  ),
};

/// Each part that opens over the page, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showSpectrumDialog<void>(
    context: context,
    builder: (context) => SpectrumDialog(
      title: const Text('Share the film'),
      content: const Text('Everyone with the link can watch it.'),
      actions: [
        SpectrumButton(
          onPressed: () => Navigator.pop(context),
          variant: SpectrumButtonVariant.secondary,
          child: const Text('Cancel'),
        ),
        const SpectrumButton(
          onPressed: none,
          variant: SpectrumButtonVariant.accent,
          child: Text('Share'),
        ),
      ],
    ),
  ),
  'alert': (context) => showSpectrumAlert(
    context: context,
    builder: (context) => const SpectrumAlertDialog(
      variant: SpectrumAlertVariant.destructive,
      title: Text('Delete the film?'),
      content: Text('Its comments and versions go with it.'),
      cancelLabel: 'Cancel',
      actionLabel: 'Delete',
    ),
  ),
};
