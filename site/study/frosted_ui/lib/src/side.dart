part of '../stint_frosted.dart';

/// The list beside every page of a wide window: the places, the projects'
/// rooms, the chats, and a button that starts something new.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final t = context.frostedTheme;
    final needs = crew.needs.length;
    Widget place(Place place, {int count = 0, String? counted}) => _SideRow(
      label: w.place(place),
      lead: Icon(_placeIcons[place]),
      selected: c.place == place,
      count: count,
      counted: counted,
      onPressed: () => host.go(place),
    );
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 16, 4, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: context.type.labelSmall),
            ),
          ),
          FrostedIconButton(
            const Icon(LucideIcons.plus),
            size: FrostedIconButtonSize.small,
            semanticLabel: add,
            onPressed: act,
          ),
        ],
      ),
    );
    return Container(
      width: 256,
      color: t.glass.sidebar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 14, 16),
            // On the page title's line: the bar's row stands 32 down, as tall
            // as its 44 acts.
            child: StintSideName(
              middle: 32 + 44 / 2,
              child: Row(
                spacing: 10,
                children: [
                  const Icon(LucideIcons.layers3, size: 21),
                  Expanded(
                    child: Text(
                      'Stint',
                      maxLines: 1,
                      style: context.type.titleLarge,
                    ),
                  ),
                  Builder(
                    builder: (anchor) => FrostedButton(
                      size: FrostedButtonSize.small,
                      icon: const Icon(LucideIcons.plus),
                      onPressed: () => host.startNew(anchor),
                      child: const Text('New'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: KeyedSubtree(
              key: host.commandSpot,
              child: FrostedSearchLink(
                hintText: 'Search or ask',
                onPressed: host.commands,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  place(
                    Place.today,
                    count: needs,
                    counted: needs == 1 ? '1 question' : '$needs questions',
                  ),
                  place(Place.tasks),
                  place(Place.time),
                  heading(w.projects, 'New project', host.newProject),
                  for (final project in c.projects)
                    _SideRow(
                      label: c.projectName(project.id),
                      lead: Icon(_signOf(context, project.id).$1),
                      selected:
                          c.place == Place.projects &&
                          c.openedProject == project.id,
                      count: crew.roomOf(project.id).unread,
                      counted: w.unreadCount(crew.roomOf(project.id).unread),
                      onPressed: () => host.openRoom(project.id),
                    ),
                  _SideRow(
                    label: 'All projects',
                    lead: const Icon(LucideIcons.layoutGrid),
                    selected:
                        c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.place(Place.chats), 'New chat', host.newChat),
                  FrostedAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    itemBuilder: (context, talk) => _ChatSideRow(talk),
                  ),
                  if (c.place == Place.chats &&
                      (c.openedChat == null || c.openedChat == 'new'))
                    _SideRow(
                      label: 'New chat',
                      lead: const Icon(LucideIcons.squarePen),
                      selected: true,
                      onPressed: host.newChat,
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          const _Hairline(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: _SideRow(
              label: c.personName('maya'),
              spoken: '${w.settings}, ${c.personName('maya')}',
              lead: const _Face('maya', size: 28),
              end: Icon(
                LucideIcons.settings,
                size: 18,
                color: context.ink.textSecondary,
              ),
              selected: c.place == Place.settings,
              onPressed: () => host.go(Place.settings),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatSideRow extends StatelessWidget {
  const _ChatSideRow(this.talk);
  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, only = talk.only;
    final agent = only == null ? null : agentOf(only);
    return _SideRow(
      label: agent?.name ?? crew.titleOf(talk),
      lead: _TalkFace(talk, size: 24),
      selected: c.place == Place.chats && c.openedChat == talk.id,
      count: talk.unread,
      counted: c.words.unreadCount(talk.unread),
      state: agent == null ? null : crew.stateOf(agent.id),
      onPressed: () => context.host.openTalk(talk.id),
    );
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow({
    required this.label,
    required this.lead,
    required this.selected,
    required this.onPressed,
    this.count = 0,
    this.counted,
    this.state,
    this.end,
    this.spoken,
  });

  final String label;
  final Widget lead;
  final bool selected;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// What an agent is at.
  final RawWorkState? state;
  final Widget? end;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final ink = selected
        ? t.colorScheme.textPrimary
        : t.colorScheme.textSecondary;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RawButton(
        onPressed: onPressed,
        selected: selected,
        semanticSelected: selected,
        excludeSemantics: true,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) _stateWords(state!),
        ].join(', '),
        // Drawn at once, and the chosen one the same under the pointer: a
        // white face easing into a clear dark one passes through grey.
        builder: (context, states, _) => FrostedFocusRing(
          shown: states.contains(WidgetState.focused),
          radius: 20,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: selected
                  ? t.glass.navCurrent
                  : states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)
                  ? t.glass.tint
                  : null,
              border: Border.all(
                color: selected ? t.glass.rim : const Color(0x00000000),
              ),
            ),
            child: Row(
              spacing: 10,
              children: [
                SizedBox(
                  width: 24,
                  child: Center(
                    child: IconTheme(
                      data: IconThemeData(size: 19, color: ink),
                      child: lead,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyMedium.copyWith(
                      color: ink,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (marked) FrostedWorkMark(state: state!, size: 16),
                if (count > 0)
                  FrostedCounter.number(
                    count,
                    textStyle: context.type.labelMedium.copyWith(
                      color: t.colorScheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ?end,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension _StartsNew on _WorkspaceState {
  /// The way to begin a chat, a project, a task or an entry.
  Future<void> startNew(BuildContext anchor) async {
    final chosen = await FrostedMenu.show<int>(
      anchor,
      semanticLabel: 'New',
      items: [
        for (final (i, (icon, label)) in const [
          (LucideIcons.messageSquare, 'Chat'),
          (LucideIcons.folderPlus, 'Project'),
          (LucideIcons.listChecks, 'Task'),
          (LucideIcons.clock3, 'Time entry'),
        ].indexed)
          FrostedMenuItem(i, Text(label), leading: Icon(icon)),
      ],
    );
    if (!mounted) return;
    switch (chosen) {
      case 0:
        await newChat();
      case 1:
        await newProject();
      case 2:
        await create();
      case 3:
        await addTime();
    }
  }

  /// Opens a project's room.
  Future<void> openRoom(String project) async {
    if (await mayLeave() && mounted) c.showProject(project);
  }

  Future<void> openTalk(String id) async {
    if (!await mayLeave() || !mounted) return;
    c.navigate(Place.chats);
    c.openChat(id);
  }

  Future<void> newProject() async {
    final id = await FrostedSheet.show<String>(
      context,
      title: 'New project',
      builder: (_) => [_ProjectForm(c.crew)],
    );
    if (mounted && id != null) {
      FrostedToast.show(context, Text('${c.projectName(id)} is set up'));
    }
  }

  /// Changes a project's dates, budget, people and brief.
  Future<void> editProject(String project) async {
    final plan = c.planOf(project), members = c.crew.roomOf(project).members;
    final saved = await FrostedSheet.show<String>(
      context,
      title: c.projectName(project),
      builder: (_) => [_ProjectForm(c.crew, project: project)],
    );
    if (!mounted || saved == null) return;
    FrostedToast.show(
      context,
      Text(w.saved),
      actionLabel: Text(w.undo),
      onAction: () {
        c.crew.roomOf(project).members = members;
        c.setPlan(plan);
      },
    );
  }
}

/// The form of a project. It comes back with the project's id.
class _ProjectForm extends StatefulWidget {
  const _ProjectForm(this.crew, {this.project});
  final StintCrew crew;

  /// The project to change; null for a new one.
  final String? project;

  @override
  State<_ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<_ProjectForm> {
  StintController get c => widget.crew.c;

  bool get isNew => widget.project == null;
  late final ProjectPlan? old = isNew ? null : c.planOf(widget.project!);

  String name = '', newClient = '';
  late String brief = old == null ? '' : c.briefOf(old!.project);
  late final briefText = TextEditingController(text: brief);
  String? client;
  bool otherClient = false, plan = true, sent = false;
  late RawDateRange dates = RawDateRange(
    old?.start ?? DateTime(2026, 11, 23),
    old?.end ?? DateTime(2026, 12, 18),
  );
  late final budgetText = TextEditingController(
    text: old == null ? '' : c.words.number(old!.budget ~/ 60),
  );
  int? get hours {
    final hours = c.words.parseMinutes(budgetText.text.trim());
    return hours == null || hours < 1 || hours > 9999 ? null : hours;
  }

  /// A new project takes the next sign nobody has yet.
  late final sign =
      (c.projects.length - projects.length) % _projectSigns.length;
  late List<String> members = old == null
      ? ['maya']
      : [...old!.members, ...widget.crew.agentsOn(old!.project)];

  @override
  void dispose() {
    briefText.dispose();
    budgetText.dispose();
    super.dispose();
  }

  /// The hues the studio's own projects leave free, one for each new one.
  late final hue = 3 + (c.projects.length - projects.length) % 5;

  String? get _nameError => name.trim().isEmpty ? 'Give it a name' : null;
  String? get _budgetError => hours == null ? c.words.budgetError : null;
  String? get _clientError => otherClient
      ? (newClient.trim().isEmpty ? 'Whom is it for?' : null)
      : (client == null ? 'Choose whom it is for' : null);

  void _save() {
    if (_budgetError != null) {
      setState(() => sent = true);
      return;
    }
    final old = this.old!;
    c.setPlan(
      old.copyWith(
        start: dates.start,
        end: dates.end ?? dates.start,
        budget: hours! * 60,
        // Untouched, it keeps its four languages.
        brief: brief == c.briefOf(old.project)
            ? null
            : TranslatedText.asEntered(brief.trim()),
      ),
    );
    widget.crew.setMembers(old.project, members);
    Navigator.pop(context, old.project);
  }

  void _create() {
    if (_nameError != null || _clientError != null || _budgetError != null) {
      setState(() => sent = true);
      return;
    }
    final id = widget.crew.addProject(
      name: name,
      client: otherClient ? null : client,
      newClient: newClient,
      start: dates.start,
      end: dates.end ?? dates.start,
      budget: hours! * 60,
      members: members,
      brief: brief,
      sign: sign,
      hue: hue,
      plan: plan,
    );
    Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final w = c.words, crew = widget.crew;
    const other = 'other';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (isNew) ...[
          FrostedTextField(
            labelText: 'Name',
            hintText: 'River walk leaflet',
            autofocus: true,
            errorText: sent ? _nameError : null,
            onChanged: (v) => setState(() => name = v),
          ),
          FrostedSelect<String>(
            labelText: 'Client',
            hintText: 'Choose',
            value: otherClient ? other : client,
            errorText: sent && !otherClient ? _clientError : null,
            options: [
              for (final own in c.clients)
                FrostedSelectOption(own.id, Text(c.clientName(own.id))),
              const FrostedSelectOption(other, Text('New client')),
            ],
            onChanged: (v) => setState(() {
              otherClient = v == other;
              client = otherClient ? null : v;
            }),
          ),
          if (otherClient)
            FrostedTextField(
              labelText: 'New client’s name',
              errorText: sent ? _clientError : null,
              onChanged: (v) => setState(() => newClient = v),
            ),
        ],
        FrostedDateRangeField(
          labelText: w.dates,
          value: dates,
          firstDate: isNew ? DateTime(2026, 11) : DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          currentDate: studyToday,
          onChanged: (v) => setState(() => dates = v),
        ),
        FrostedInputGroup(
          controller: budgetText,
          labelText: w.budget,
          suffix: Text(w.hoursUnit),
          keyboardType: TextInputType.number,
          errorText: sent ? _budgetError : null,
          onChanged: (_) => setState(() {}),
        ),
        FrostedMultiSelect<String>(
          labelText: 'Who is on it',
          hintText: 'Add a person or an agent',
          options: [
            for (final person in team) person.id,
            for (final agent in agents) agent.id,
          ],
          displayStringForOption: c.personName,
          values: members,
          onChanged: (v) => setState(() => members = v),
        ),
        Semantics(
          container: true,
          child: FrostedTextArea(
            labelText: w.brief,
            controller: briefText,
            hintText: 'What it is about, in a few sentences',
            minLines: 2,
            maxLines: 5,
            onChanged: (v) => brief = v,
          ),
        ),
        if (isNew)
          FrostedSwitchRow(
            label: Text('Let ${crew.shortName('pin')} draft a plan'),
            note: const Text('Five first tasks, for you to keep or change'),
            value: plan,
            onChanged: (v) => setState(() => plan = v),
          ),
        _Actions([
          (w.cancel, () => Navigator.pop(context)),
          isNew ? ('Create project', _create) : (w.save, _save),
        ], primaryLast: true),
      ],
    );
  }
}
