part of '../stint_backlit.dart';

/// Everything there is to open, on the wall beside the page: the places, the
/// projects and the chats, each with what is new in it. What is open stands on a
/// panel; no lamp burns behind it, for it neither runs nor waits.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final kit = context.kit, needs = crew.needs.length;
    final text = kit.text(context);
    Widget heading(String title, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 18, 0, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: text.quiet),
            ),
          ),
          _Key(BacklitIcons.add, label: add, onPressed: act),
        ],
      ),
    );
    return SizedBox(
      // With it a page at 1440 fills its room, and keeps its place when a task
      // opens beside the list.
      width: 296 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(32, 0, 20, 0),
            // On the page title's line, the middle of its bar.
            child: StintSideName(
              middle: _Bar.height / 2,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Stint',
                      maxLines: 1,
                      style: context.lit.textTheme.headline.copyWith(
                        fontSize: 26,
                        height: 32 / 26,
                      ),
                    ),
                  ),
                  context.wall._startNew,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
            child: _SearchOpening(key: context.wall.commandSpot),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  for (final place in const [
                    Place.today,
                    Place.tasks,
                    Place.time,
                  ])
                    _SideRow(
                      w.nameOf(place),
                      mark: kit.sign(signOfPlace(place), size: 20),
                      open: c.place == place,
                      count: place == Place.today ? needs : 0,
                      waits: true,
                      counted: w.questionCount(needs),
                      onPressed: () => host.go(place),
                    ),
                  heading(w.projects, w.newProject, host.newProject),
                  for (final project in c.projects)
                    _SideRow(
                      c.projectName(project.id),
                      mark: BacklitIcon(_signOf(context, project.id), size: 18),
                      open:
                          c.place == Place.projects &&
                          c.openedProject == project.id,
                      count: crew.roomOf(project.id).unread,
                      counted: w.unreadCount(crew.roomOf(project.id).unread),
                      onPressed: () => host.openRoom(project.id),
                    ),
                  _SideRow(
                    w.allProjects,
                    mark: kit.sign(StudioSign.projects, size: 18),
                    open: c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                  BacklitAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    spacing: 4,
                    itemBuilder: (context, talk) {
                      final agent = switch (talk.only) {
                        final who? => agentOf(who),
                        null => null,
                      };
                      return _SideRow(
                        agent?.name ?? crew.titleOf(talk),
                        mark: TalkFace(talk, size: 24),
                        open: c.place == Place.chats && c.openedChat == talk.id,
                        count: talk.unread,
                        counted: w.unreadCount(talk.unread),
                        state: agent == null ? null : crew.stateOf(agent.id),
                        onPressed: () => host.openTalk(talk.id),
                      );
                    },
                  ),
                  if (c.place == Place.chats &&
                      (c.openedChat == null || c.openedChat == 'new'))
                    _SideRow(
                      w.newChat,
                      mark: kit.sign(StudioSign.write, size: 18),
                      open: true,
                      onPressed: host.newChat,
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: _SideRow(
              c.personName('maya'),
              spoken: '${w.settings}, ${c.personName('maya')}',
              mark: const _Face('maya', size: 28),
              open: c.place == Place.settings,
              end: kit.sign(StudioSign.settings, size: 18, color: text.faint),
              onPressed: () => host.go(Place.settings),
            ),
          ),
        ],
      ),
    );
  }
}

/// The way to Search: an opening, as the fields are, with the keys that open it.
class _SearchOpening extends StatelessWidget {
  const _SearchOpening({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.lit.colors, w = context.words;
    final text = context.kit.text(context);
    return RawButton(
      onPressed: context.wall.openSearch,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => BacklitSurface(
        effects: context.lit.effects,
        states: states,
        face: BacklitFace.opening(fill: c.open, radius: 15),
        child: ConstrainedBox(
          // As high as the search of a page.
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).inputOn() == RawInput.touch
                ? 44
                : 42,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              spacing: 10,
              children: [
                BacklitIcon(BacklitIcons.search, size: 18, color: c.inkMuted),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.quiet,
                  ),
                ),
                Text(
                  stintShortcut(context, LogicalKeyboardKey.keyK),
                  textDirection: TextDirection.ltr,
                  style: text.small,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One of them: its mark, its name, and at the end what an agent is at and how
/// much is new.
class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
    required this.mark,
    required this.open,
    required this.onPressed,
    this.count = 0,
    this.waits = false,
    this.counted,
    this.state,
    this.end,
    this.spoken,
  });

  final String label;
  final Widget mark;
  final bool open;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words. [waits]: it asks for Maya.
  final int count;
  final bool waits;
  final String? counted;

  /// What an agent is at.
  final RawWorkState? state;
  final Widget? end;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final c = context.lit.colors, text = context.kit.text(context);
    // One at work has a lamp behind it.
    final marked = switch (state) {
      RawWorkState.needsYou || RawWorkState.paused => true,
      _ => false,
    };
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          spacing: 10,
          children: [
            IconTheme.merge(
              data: IconThemeData(color: open ? c.ink : c.inkMuted),
              child: SizedBox(width: 28, child: Center(child: mark)),
            ),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.row.copyWith(fontSize: 15, height: 20 / 15),
              ),
            ),
            if (marked)
              BacklitWorkMark(style: context.unlit, state: state!, size: 18),
            if (count > 0) _Count(count, waits: waits),
            ?end,
          ],
        ),
      ),
    );
    return RawButton(
      onPressed: onPressed,
      selected: open,
      semanticSelected: open,
      semanticLabel: [
        spoken ?? label,
        if (count > 0) ?counted,
        if (marked || state == RawWorkState.working)
          context.words.agentState(state!),
      ].join(context.words.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) => _Pressed(
        states,
        child: BacklitSurface(
          isWall: true,
          states: states,
          effects: context.lit.effects,
          face: BacklitFace(
            fill: open ? c.raised : c.panel,
            radius: 14,
            gap: 6,
            touch: .5,
            opacity:
                open ||
                    states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused)
                ? 1
                : 0,
          ),
          child: row,
        ),
      ),
    );
  }
}
