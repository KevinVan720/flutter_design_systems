part of '../stint_clay.dart';

/// Everything there is to open, laid out beside the page: the one ball in the
/// accent, the places, the projects and the chats, each with what is new in it.
/// What is open lies on a piece of its own.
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
          _Key(LucideIcons.plus, label: add, onPressed: act, plain: true),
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
              middle: ClayTopBar.height / 2,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Stint',
                      maxLines: 1,
                      style: context.clayTheme.textTheme.headline,
                    ),
                  ),
                  context.table._startNew,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
            child: _SearchHollow(key: context.table.commandSpot),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ClaySpacing.hairline,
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
                      counted: w.questionCount(needs),
                      onPressed: () => host.go(place),
                    ),
                  heading(w.projects, w.newProject, host.newProject),
                  for (final project in c.projects)
                    _SideRow(
                      c.projectName(project.id),
                      mark: _Bead(_markOf(context, project.id).$2),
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
                  ClayAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    spacing: ClaySpacing.hairline,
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

/// A project's clay, no more than a pinch of it.
class _Bead extends StatelessWidget {
  const _Bead(this.tint);

  final ClayTint tint;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 16,
    child: ClaySurface(
      decoration: ClaySurfaceDecoration.raised(
        context.clayTheme.colors,
        color: context.clayTheme.colors.tint(tint),
        radius: 8,
      ),
    ),
  );
}

/// The way to Search: a hollow, as the fields are, with the keys that open it.
class _SearchHollow extends StatelessWidget {
  const _SearchHollow({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clayTheme.colors, w = context.words;
    final text = context.kit.text(context);
    return RawButton(
      onPressed: context.table.openSearch,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => AnimatedClaySurface(
        decoration: ClaySurfaceDecoration.well(c, radius: 22).copyWith(
          color: states.contains(WidgetState.hovered)
              ? Color.lerp(c.well, c.clay, .4)
              : null,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
        ),
        child: ConstrainedBox(
          // As high as the search of a page.
          constraints: BoxConstraints(
            minHeight: context.clayTheme.controlHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: ClaySpacing.small,
            ),
            child: Row(
              spacing: ClaySpacing.small,
              children: [
                Icon(LucideIcons.search, size: 18, color: c.textSecondary),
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
    this.counted,
    this.state,
    this.end,
    this.spoken,
  });

  final String label;
  final Widget mark;
  final bool open;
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
    final c = context.clayTheme.colors, text = context.kit.text(context);
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: open,
      child: RawButton(
        onPressed: onPressed,
        selected: open,
        semanticSelected: open,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) {
          final near =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          final risen = ClaySurfaceDecoration.raised(c, radius: 20);
          return AnimatedClaySurface(
            decoration: open
                ? risen.copyWith(
                    press: states.contains(WidgetState.pressed) ? .6 : 0,
                    focus: states.contains(WidgetState.focused) ? 1 : 0,
                    focusColor: c.focus,
                  )
                : risen.copyWith(
                    elevation: 0,
                    shadowOpacity: 0,
                    shadeOpacity: 0,
                    lightOpacity: 0,
                    // Without a body it has no outline either.
                    side: BorderSide.none,
                    color: near
                        ? Color.lerp(c.background, c.clay, .6)
                        : c.background.withValues(alpha: 0),
                    focus: states.contains(WidgetState.focused) ? 1 : 0,
                    focusColor: c.focus,
                  ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: ClaySpacing.tight,
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        color: open ? c.accentText : c.textSecondary,
                      ),
                      child: SizedBox(width: 28, child: Center(child: mark)),
                    ),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (open ? text.name : text.row).copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                        ),
                      ),
                    ),
                    if (marked) ClayWorkMark(state: state!, size: 18),
                    if (count > 0) ClayBadge(count: count, semanticLabel: ''),
                    ?end,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
