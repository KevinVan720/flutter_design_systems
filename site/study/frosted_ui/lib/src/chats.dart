part of '../stint_frosted.dart';

extension _Chats on _WorkspaceState {
  /// The talks that belong to no project: with an agent, a teammate or a few.
  Widget chatsPlace() => _opens(
    navigator: chatNavigator,
    opened: () => c.openedChat,
    close: () => c.openChat(null),
    // Beside the side list, which has the chats, the place starts a new one.
    list: () => beside ? const _NewChat() : _chatList(),
    page: (id, back) => switch (c.crew.chatOf(id)) {
      final talk? => _ChatPage(talk, onBack: back),
      null => _NewChat(onBack: back),
    },
  );

  /// Starts a chat: whom it is for comes first.
  Future<void> newChat() async {
    await go(Place.chats);
    if (mounted && c.place == Place.chats) c.openChat('new');
  }

  /// Opens the chat with [who], or a new one.
  Future<void> message(String who) async {
    if (!await mayLeave() || !mounted) return;
    c.navigate(Place.chats);
    c.crew.chatWith([who]);
  }

  /// Takes a chat out of the list, with a notice that puts it back.
  void deleteChat(Talk talk) {
    final crew = c.crew, title = crew.titleOf(talk);
    final at = crew.removeChat(talk);
    FrostedToast.show(
      context,
      Text('Chat with $title deleted'),
      actionLabel: Text(w.undo),
      onAction: () => crew.restoreChat(talk, at),
    );
  }

  Widget _chatList() {
    final crew = c.crew;
    final chats = [
      for (final talk in crew.chats)
        if (talk.messages.isNotEmpty) talk,
    ];
    return page(
      w.place(Place.chats),
      _measured760(
        chats.isEmpty
            ? FrostedEmptyState(
                title: const Text('No chats yet'),
                body: const Text('Write to an agent or a teammate.'),
                actionLabel: const Text('New chat'),
                actionIcon: const Icon(LucideIcons.squarePen),
                onAction: newChat,
              )
            : FrostedListSection(
                hairlines: true,
                rows: [
                  for (final talk in chats)
                    FrostedSwipeActions(
                      key: ObjectKey(talk),
                      trailing: [
                        FrostedSwipeAction(
                          label: Text(w.delete),
                          icon: const Icon(LucideIcons.trash2),
                          tone: FrostedSwipeTone.destructive,
                          onPressed: () => deleteChat(talk),
                        ),
                      ],
                      child: _ChatRow(talk),
                    ),
                ],
              ),
      ),
      actions: [
        _IconAct(icon: LucideIcons.squarePen, label: 'New chat', act: newChat),
        command,
      ],
    );
  }
}

/// A chat in the list: with whom, what was said last, and when.
class _ChatRow extends StatelessWidget {
  const _ChatRow(this.talk);
  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, last = talk.last;
    final said = switch (last) {
      null => '',
      Message(who: 'maya', :final text) => 'You: $text',
      Message(:final who, :final text) when talk.members.length > 1 =>
        '${crew.shortName(who)}: $text',
      Message(:final text) => text,
    };
    return FrostedListTile(
      leading: _TalkFace(talk),
      title: Text(crew.titleOf(talk)),
      titleLines: 1,
      meta: Text(
        said.replaceAll('\n', ' '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          if (last != null)
            Text(crew.stamp(last.at), style: context.type.labelSmall),
          if (talk.unread > 0)
            FrostedBadge(
              talk.unread,
              label: crew.c.words.unreadCount(talk.unread),
            )
          else if (talk.only case final who? when agentOf(who) != null)
            if (crew.stateOf(who) case final state
                when state != RawWorkState.waiting)
              FrostedWorkMark(
                state: state,
                size: 16,
                semanticLabel: _stateWords(state),
              ),
        ],
      ),
      onPressed: () => crew.c.openChat(talk.id),
    );
  }
}

/// A chat, and whom it is with.
class _ChatPage extends StatefulWidget {
  const _ChatPage(this.talk, {this.onBack});
  final Talk talk;
  final VoidCallback? onBack;

  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  bool about = false;

  @override
  void initState() {
    super.initState();
    final host = context.host;
    about = host.about != null && host.about == widget.talk.only;
    host.about = null;
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, talk = widget.talk;
    final only = talk.only, agent = only == null ? null : agentOf(only);
    return _Page(
      topBar: _TalkHead(
        mark: _TalkFace(talk, size: 40),
        title: crew.titleOf(talk),
        facts: [
          if (agent != null)
            '${agent.job} · ${_stateWords(crew.stateOf(agent.id))}'
          else if (only != null)
            c.roleOf(only)
          else
            '${talk.members.length + 1} people',
        ],
        onBack: widget.onBack,
        tabs: FrostedTabBar(
          semanticLabel: crew.titleOf(talk),
          selectedIndex: about ? 1 : 0,
          expand: context.isPhone,
          onChanged: (i) => setState(() => about = i == 1),
          tabs: const [Text('Chat'), Text('About')],
        ),
        act: Builder(
          builder: (anchor) => _IconAct(
            icon: LucideIcons.ellipsis,
            label: c.words.actions,
            act: () async {
              final chosen = await FrostedMenu.show<int>(
                anchor,
                semanticLabel: c.words.actions,
                items: [
                  if (agent != null)
                    FrostedMenuItem(
                      0,
                      Text(
                        crew.isPaused(agent.id)
                            ? 'Let ${agent.name} work'
                            : 'Pause ${agent.name}',
                      ),
                      leading: Icon(
                        crew.isPaused(agent.id)
                            ? LucideIcons.play
                            : LucideIcons.pause,
                      ),
                    ),
                  FrostedMenuItem(
                    1,
                    const Text('Delete chat'),
                    leading: const Icon(LucideIcons.trash2),
                    isDestructiveAction: true,
                  ),
                ],
              );
              if (!context.mounted) return;
              if (chosen == 0) crew.pause(agent!.id);
              if (chosen == 1) context.host.deleteChat(talk);
            },
          ),
        ),
      ),
      scroll: about,
      body: !about
          ? _TalkView(talk, key: ObjectKey(talk))
          : agent != null
          ? _AgentAbout(agent)
          : _PeopleAbout(talk),
    );
  }
}

/// Two columns where the page is wide enough, else one.
class _TwoColumns extends StatelessWidget {
  const _TwoColumns(this.first, this.second);
  final List<Widget> first, second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = context.isPhone ? 14.0 : 20.0;
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children,
      );
      if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 760) {
        return column([...first, ...second]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [
          Expanded(child: column(first)),
          Expanded(child: column(second)),
        ],
      );
    },
  );
}

/// An agent as a teammate: what it may do by itself, when it starts on its
/// own, its week and what it did.
class _AgentAbout extends StatelessWidget {
  const _AgentAbout(this.agent);
  final Agent agent;

  @override
  Widget build(BuildContext context) => _TwoColumns(
    [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(agent.about, style: context.type.bodyLarge),
      ),
      _AgentRules(agent),
      _AgentRoutines(agent),
    ],
    [_WeekSection(agent.id), _AgentPast(agent)],
  );
}

class _AgentRules extends StatelessWidget {
  const _AgentRules(this.agent);
  final Agent agent;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew;
    return _Section(
      title: 'What ${agent.name} may do',
      child: Column(
        children: [
          for (final (i, (what, rule)) in crew.rules[agent.id]!.indexed) ...[
            if (i > 0) const _Hairline(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(what, style: context.rowStyle)),
                  _PickOne<Rule>(
                    label: what,
                    value: rule,
                    options: const [
                      (Rule.always, 'Always'),
                      (Rule.ask, 'Ask me first'),
                      (Rule.never, 'Never'),
                    ],
                    onChanged: (rule) => crew.setRule(agent.id, i, rule),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AgentRoutines extends StatelessWidget {
  const _AgentRoutines(this.agent);
  final Agent agent;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew;
    return _Section(
      title: 'Starts by itself',
      child: Column(
        children: [
          for (final (i, routine) in crew.routines[agent.id]!.indexed) ...[
            if (i > 0) const _Hairline(),
            FrostedSwitchRow(
              label: Text(routine.name),
              note: Text(routine.when),
              value: routine.on,
              onChanged: (on) => crew.setRoutine(agent.id, i, on: on),
            ),
          ],
        ],
      ),
    );
  }
}

/// A teammate's week, split by project.
class _WeekSection extends StatelessWidget {
  const _WeekSection(this.who);
  final String who;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = crew.c.words;
    return _Section(
      title: 'This week',
      trailing: Text(
        w.duration(crew.weekOf(who)),
        style: context.type.bodyLarge,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: _WeekBy(who),
      ),
    );
  }
}

/// [who]'s week in one bar, each project a part of it.
class _WeekBy extends StatelessWidget {
  const _WeekBy(this.who);
  final String who;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c;
    return FrostedTrack(
      size: FrostedTrackSize.small,
      label: '${c.personName(who)}, ${c.words.hoursThisWeek}',
      legend: true,
      formatValue: (minutes) => c.words.duration(minutes.round()),
      bands: [
        for (final (id, minutes) in crew.byProject(who))
          FrostedBand(
            minutes,
            hue: _signOf(context, id).$2,
            name: c.projectName(id),
          ),
      ],
    );
  }
}

/// What an agent did lately; a press shows the steps.
class _AgentPast extends StatelessWidget {
  const _AgentPast(this.agent);
  final Agent agent;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew;
    return _Section(
      title: 'Done lately',
      child: FrostedAccordion<int>(
        multiple: true,
        collapsible: true,
        children: [
          for (final (i, past) in crew.pastOf(agent.id).indexed)
            FrostedDisclosure(
              value: i,
              title: Text(past.title),
              meta: Text(
                [
                  if (past.project case final id?) crew.c.projectName(id),
                  past.when,
                ].join(' · '),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  for (final step in past.steps)
                    Row(
                      spacing: 8,
                      children: [
                        Icon(
                          LucideIcons.check,
                          size: 14,
                          color: context.ink.textTertiary,
                        ),
                        Expanded(child: Text(step, style: context.quietStyle)),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The people of a chat: what they do, what they are on and their week.
class _PeopleAbout extends StatelessWidget {
  const _PeopleAbout(this.talk);
  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final only = talk.only;
    if (only != null) {
      final task = c.currentTask(only);
      return _TwoColumns(
        [
          _Section(
            title: c.personName(only),
            child: FrostedDescriptionList(
              children: [
                FrostedKeyValue(
                  label: const Text('Work'),
                  value: Text(c.roleOf(only)),
                ),
                FrostedKeyValue(
                  label: const Text('Now'),
                  value: Text(
                    task == null ? w.noTimerRunning : w.text(task.title),
                  ),
                  onPressed: task == null
                      ? null
                      : () => context.host.open(task),
                ),
                FrostedKeyValue(
                  label: const Text('Open tasks'),
                  value: Text(
                    w.number(
                      c.openTasks.where((t) => t.assignee == only).length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        [_WeekSection(only)],
      );
    }
    return _measured760(
      FrostedListSection(
        title: const Text('In this chat'),
        hairlines: true,
        rows: [
          for (final id in talk.members)
            FrostedListTile(
              leading: _Face(id),
              title: Text(c.personName(id)),
              meta: Text(agentOf(id)?.job ?? c.roleOf(id)),
              onPressed: () => context.host.message(id),
            ),
        ],
      ),
    );
  }
}

/// A new chat: whom it is for, what the agents are good at, and the first
/// message.
class _NewChat extends StatefulWidget {
  const _NewChat({this.onBack});
  final VoidCallback? onBack;

  @override
  State<_NewChat> createState() => _NewChatState();
}

class _NewChatState extends State<_NewChat> {
  final field = RawMentionsController();
  final focus = FocusNode();
  List<String> to = [];
  bool missing = false;

  @override
  void dispose() {
    field.dispose();
    focus.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    // A name in the text says whom it is for, too.
    final named = [
      for (final mention in field.mentions)
        if (mention.value case final String who) who,
    ];
    final members = to.isEmpty ? named : to;
    if (members.isEmpty) {
      setState(() => missing = true);
      return;
    }
    context.host.c.crew.chatWith(members, text: text);
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c;
    final everybody = [
      for (final agent in agents) agent.id,
      for (final person in team)
        if (person.id != 'maya') person.id,
    ];
    return RawRoutePresentationScope(
      presentation: widget.onBack == null
          ? RawRoutePresentation.root
          : RawRoutePresentation.pushed,
      child: _Page(
        topBar: FrostedAppBar(
          title: const Text('New chat'),
          leading: widget.onBack == null
              ? null
              : _IconAct(
                  icon: LucideIcons.chevronLeftDir,
                  label: c.words.back,
                  act: widget.onBack,
                ),
        ),
        scroll: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                clipBehavior: Clip.none,
                child: _TalkColumn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [
                      FrostedMultiSelect<String>(
                        labelText: 'To',
                        hintText: 'An agent, a teammate or several',
                        options: everybody,
                        displayStringForOption: c.personName,
                        values: to,
                        errorText: missing ? 'Choose whom it is for' : null,
                        onChanged: (ids) => setState(() {
                          to = ids;
                          missing = false;
                        }),
                      ),
                      if (to.isEmpty)
                        for (final agent in agents) _AgentOffer(agent),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _TalkColumn(
              child: _Writing(
                field: field,
                focus: focus,
                hint: to.isEmpty
                    ? 'Write a message'
                    : 'Message ${to.map(crew.shortName).join(', ')}',
                onSend: _send,
              ),
            ),
            SizedBox(height: FrostedBreakpoints.isWide(context) ? 20 : 8),
          ],
        ),
      ),
    );
  }
}

/// An agent, and three things to ask it for: a press starts the chat.
class _AgentOffer extends StatelessWidget {
  const _AgentOffer(this.agent);
  final Agent agent;

  @override
  Widget build(BuildContext context) => FrostedCard(
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        _Face(agent.id, size: 40),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(agent.name, style: context.type.titleMedium),
              Text(agent.about, style: context.quietStyle),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final thing in agent.good)
                    FrostedButton.glass(
                      size: FrostedButtonSize.small,
                      onPressed: () =>
                          context.host.c.crew.chatWith([agent.id], text: thing),
                      child: Text(thing),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
