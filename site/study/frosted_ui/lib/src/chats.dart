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
      Text(w.chatDeleted(title)),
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
      w.nameOf(Place.chats),
      _measured760(
        chats.isEmpty
            ? FrostedEmptyState(
                title: Text(w.noChats),
                body: Text(w.noChatsHelp),
                actionLabel: Text(w.newChat),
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
        _IconAct(icon: LucideIcons.squarePen, label: w.newChat, act: newChat),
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
    final crew = context.crew, w = context.words, last = talk.last;
    final said = switch (last) {
      null => '',
      Message(who: 'maya', :final text) => w.said(w.you, w.text(text)),
      Message(:final who, :final text) when talk.members.length > 1 => w.said(
        crew.shortName(who),
        w.text(text),
      ),
      Message(:final text) => w.text(text),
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
            FrostedBadge(talk.unread, label: w.unreadCount(talk.unread))
          else if (talk.only case final who? when agentOf(who) != null)
            if (crew.stateOf(who) case final state
                when state != RawWorkState.waiting)
              FrostedWorkMark(
                state: state,
                size: 16,
                semanticLabel: w.agentState(state),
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
    final crew = context.crew, c = crew.c, w = c.words, talk = widget.talk;
    final only = talk.only, agent = only == null ? null : agentOf(only);
    return _Page(
      topBar: _TalkHead(
        mark: _TalkFace(talk, size: 40),
        title: crew.titleOf(talk),
        facts: [
          if (only != null)
            c.roleOf(only)
          else
            w.peopleCount(talk.members.length + 1),
          if (agent != null) w.agentState(crew.stateOf(agent.id)),
        ],
        onBack: widget.onBack,
        tabs: FrostedTabBar(
          semanticLabel: crew.titleOf(talk),
          selectedIndex: about ? 1 : 0,
          expand: context.isPhone,
          onChanged: (i) => setState(() => about = i == 1),
          tabs: [Text(w.chat), Text(w.aboutIt)],
        ),
        act: Builder(
          builder: (anchor) => _IconAct(
            icon: LucideIcons.ellipsis,
            label: w.more,
            act: () async {
              final chosen = await FrostedMenu.show<int>(
                anchor,
                semanticLabel: w.more,
                items: [
                  if (agent != null)
                    FrostedMenuItem(
                      0,
                      Text(
                        crew.isPaused(agent.id)
                            ? w.letWork(agent.name)
                            : w.pauseAgent(agent.name),
                      ),
                      leading: Icon(
                        crew.isPaused(agent.id)
                            ? LucideIcons.play
                            : LucideIcons.pause,
                      ),
                    ),
                  FrostedMenuItem(
                    1,
                    Text(w.deleteChat),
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
        child: Text(
          context.words.text(agent.about),
          style: context.type.bodyLarge,
        ),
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
    final crew = context.crew, w = context.words;
    return _Section(
      title: w.mayDo(agent.name),
      child: Column(
        children: [
          for (final (i, (what, rule)) in crew.rules[agent.id]!.indexed) ...[
            if (i > 0) const _Hairline(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(w.text(what), style: context.rowStyle)),
                  _PickOne<Rule>(
                    label: w.text(what),
                    value: rule,
                    options: [for (final r in Rule.values) (r, w.rule(r))],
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
    final crew = context.crew, w = context.words;
    return _Section(
      title: w.startsByItself,
      child: Column(
        children: [
          for (final (i, routine) in crew.routines[agent.id]!.indexed) ...[
            if (i > 0) const _Hairline(),
            FrostedSwitchRow(
              label: Text(w.text(routine.name)),
              note: Text(w.text(routine.when)),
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
      title: w.thisWeek,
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
    final crew = context.crew, w = context.words;
    return _Section(
      title: w.doneLately,
      child: FrostedAccordion<int>(
        multiple: true,
        collapsible: true,
        children: [
          for (final (i, past) in crew.pastOf(agent.id).indexed)
            FrostedDisclosure(
              value: i,
              title: Text(w.text(past.title)),
              meta: Text(
                [
                  if (past.project case final id?) crew.c.projectName(id),
                  w.text(past.when),
                ].join(w.dot),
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
                        Expanded(
                          child: Text(w.text(step), style: context.quietStyle),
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
                  label: Text(w.work),
                  value: Text(c.roleOf(only)),
                ),
                FrostedKeyValue(
                  label: Text(w.now),
                  value: Text(
                    task == null ? w.noTimerRunning : w.text(task.title),
                  ),
                  onPressed: task == null
                      ? null
                      : () => context.host.open(task),
                ),
                FrostedKeyValue(
                  label: Text(w.openTasks),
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
        title: Text(w.inThisChat),
        hairlines: true,
        rows: [
          for (final id in talk.members)
            FrostedListTile(
              leading: _Face(id),
              title: Text(c.personName(id)),
              meta: Text(c.roleOf(id)),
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
    final crew = context.crew, c = crew.c, w = c.words;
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
          title: Text(w.newChat),
          leading: widget.onBack == null
              ? null
              : _IconAct(
                  icon: LucideIcons.chevronLeftDir,
                  label: w.back,
                  act: widget.onBack,
                ),
        ),
        scroll: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRect(
                clipper: const _OverField(),
                child: SingleChildScrollView(
                  clipBehavior: Clip.none,
                  child: _TalkColumn(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 20,
                      children: [
                        FrostedMultiSelect<String>(
                          labelText: w.to,
                          hintText: w.toHint,
                          options: everybody,
                          displayStringForOption: c.personName,
                          values: to,
                          errorText: missing ? w.toMissing : null,
                          onChanged: (ids) => setState(() {
                            to = ids;
                            missing = false;
                          }),
                        ),
                        if (to.isEmpty)
                          for (final agent in agents) _AgentOffer(agent),
                        const SizedBox.shrink(),
                      ],
                    ),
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
                    ? w.writeAMessage
                    : w.messageTo(to.map(crew.shortName).join(w.listSeparator)),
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

/// Ends what scrolls over the field where the field begins. Its cards' shadows
/// at the sides stay whole.
class _OverField extends CustomClipper<Rect> {
  const _OverField();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-100, -100, size.width + 100, size.height);

  @override
  bool shouldReclip(_OverField old) => false;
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
              Text(context.words.text(agent.about), style: context.quietStyle),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final thing in agent.good)
                    FrostedButton.glass(
                      size: FrostedButtonSize.small,
                      onPressed: () => context.host.c.crew.askFor(agent, thing),
                      child: Text(context.words.text(thing.$2)),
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
