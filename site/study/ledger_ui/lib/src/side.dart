part of '../stint_ledger.dart';

/// The book's contents, beside every page of a wide window: its names stand on
/// one edge, and where something is new a leader runs to how much.
class _Contents extends StatelessWidget {
  const _Contents();

  static const _inset = LedgerSpacing.s12;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.book;
    final t = context.ledgerTheme, needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(_inset, 20, 4, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                _capitals(context, text),
                semanticsLabel: text,
                style: t.label.copyWith(color: t.textSecondary),
              ),
            ),
          ),
          _IconAct(
            icon: LucideIcons.plus,
            label: add,
            act: act,
            small: true,
            past: 2,
          ),
        ],
      ),
    );
    return Container(
      width: 248 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
      decoration: BoxDecoration(
        color: t.sideBarFill,
        border: BorderDirectional(end: BorderSide(color: t.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            // The name stands on the line of the page's title.
            padding: const EdgeInsetsDirectional.fromSTEB(24, 43, 16, 12),
            child: Row(
              spacing: LedgerSpacing.s12,
              children: [
                const ExcludeSemantics(child: LedgerBrandMark(size: 24)),
                Expanded(child: Text('Stint', maxLines: 1, style: t.wordmark)),
                Builder(
                  builder: (anchor) => _IconAct(
                    icon: LucideIcons.plus,
                    label: w.startNew,
                    act: () => host.startNew(anchor),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _SearchLine(key: host.commandSpot),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final place in const [
                    Place.today,
                    Place.tasks,
                    Place.time,
                  ])
                    _ContentsLine(
                      w.nameOf(place),
                      selected: c.place == place,
                      count: place == Place.today ? needs : 0,
                      counted: w.questionCount(needs),
                      onPressed: () => host.go(place),
                    ),
                  heading(w.projects, w.newProject, host.newProject),
                  for (final project in c.projects)
                    _ContentsLine(
                      c.projectName(project.id),
                      selected:
                          c.place == Place.projects &&
                          c.openedProject == project.id,
                      count: crew.roomOf(project.id).unread,
                      counted: w.unreadCount(crew.roomOf(project.id).unread),
                      onPressed: () => host.openRoom(project.id),
                    ),
                  _ContentsLine(
                    w.allProjects,
                    quiet: true,
                    selected:
                        c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                  LedgerAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    itemBuilder: (context, talk) {
                      final agent = switch (talk.only) {
                        final who? => agentOf(who),
                        null => null,
                      };
                      return _ContentsLine(
                        agent?.name ?? crew.titleOf(talk),
                        agent: agent != null,
                        selected:
                            c.place == Place.chats && c.openedChat == talk.id,
                        count: talk.unread,
                        counted: w.unreadCount(talk.unread),
                        state: agent == null ? null : crew.stateOf(agent.id),
                        onPressed: () => host.openTalk(talk.id),
                      );
                    },
                  ),
                  if (c.place == Place.chats &&
                      (c.openedChat == null || c.openedChat == 'new'))
                    _ContentsLine(
                      w.newChat,
                      selected: true,
                      onPressed: host.newChat,
                    ),
                ],
              ),
            ),
          ),
          const _Rule(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _ContentsLine(
              c.personName('maya'),
              spoken: '${w.settings}, ${c.personName('maya')}',
              end: Icon(
                LucideIcons.settings2,
                size: LedgerIconSize.i16,
                color: t.textSecondary,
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

/// The way to Search: what it does, on a line to write on, and the keys that
/// open it.
class _SearchLine extends StatelessWidget {
  const _SearchLine({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, w = context.words;
    return LedgerPressable(
      onTap: context.book.openSearch,
      semanticLabel: w.searchOrAsk,
      // With the keyboard's focus its two lines stand in the place of its own.
      ringInsets: const EdgeInsets.only(bottom: 8),
      child: Builder(
        builder: (context) => Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: _Contents._inset),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color:
                    LedgerPressStates.of(context).contains(WidgetState.focused)
                    ? t.borderStrong.withValues(alpha: 0)
                    : t.borderStrong,
              ),
            ),
          ),
          child: Row(
            spacing: LedgerSpacing.s8,
            children: [
              Icon(
                LucideIcons.search,
                size: LedgerIconSize.i16,
                color: t.textSecondary,
              ),
              Expanded(
                child: Text(
                  w.searchOrAsk,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.navLink.copyWith(
                    height: 1.3,
                    color: t.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Text(
                stintShortcut(context, LogicalKeyboardKey.keyK),
                textDirection: TextDirection.ltr,
                style: t.meta.copyWith(color: t.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContentsLine extends StatelessWidget {
  const _ContentsLine(
    this.label, {
    required this.selected,
    required this.onPressed,
    this.count = 0,
    this.counted,
    this.state,
    this.end,
    this.spoken,
    this.quiet = false,
    this.agent = false,
  });

  final String label;
  final bool selected, quiet;

  /// Whether it is an agent, whose name is written in its ink.
  final bool agent;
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
    final t = context.ledgerTheme;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    // Round ends, or the corner a style gives the side bar's links.
    final step =
        t.components.navBar?.corners?.resolve({
          if (selected) WidgetState.selected,
        })?.topStart ??
        RawCorner.full;
    final corners = BorderRadius.circular(
      math.min(18, t.shapeScheme.corners.radius(step)),
    );
    // The keyboard's two lines stand under the name, as in an open list.
    final name = Builder(
      builder: (context) => LedgerOptionLabel(
        Text(label),
        states: LedgerPressStates.of(context)
            .intersection(const {WidgetState.focused}),
        style: t.navLink.copyWith(
          height: 1.3,
          color: agent
              ? _agentInk(t)
              : quiet && !selected
              ? t.textSecondary
              : t.textPrimary,
        ),
      ),
    );
    return StintOpenRow(
      open: selected,
      child: LedgerPressable(
        onTap: onPressed,
        selected: selected,
        borderRadius: corners,
        rulesFocus: false,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: _Contents._inset,
            vertical: LedgerSpacing.s6,
          ),
          decoration: selected
              ? BoxDecoration(
                  color: t.selectedFill,
                  borderRadius: corners,
                  border: Border.all(color: t.selectedRing),
                )
              : BoxDecoration(
                  borderRadius: corners,
                  border: Border.all(
                    color: t.selectedRing.withValues(alpha: 0),
                  ),
                ),
          child: count == 0 && !marked
              ? Row(
                  children: [
                    Expanded(child: name),
                    ?end,
                  ],
                )
              : LedgerLeaderLine(
                  centred: true,
                  start: name,
                  end: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: LedgerSpacing.s6,
                    children: [
                      if (marked) LedgerWorkMark(state: state!, size: 16),
                      if (count > 0)
                        LedgerCounter(
                          count,
                          format: context.words.number,
                          style: t.amount.copyWith(color: t.accentText),
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
