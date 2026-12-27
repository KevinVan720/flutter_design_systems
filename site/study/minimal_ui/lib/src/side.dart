part of '../stint_minimal.dart';

/// The list beside every page of a wide window, set like a table of contents:
/// names alone on one edge, and at the end how much is new there.
class _SideList extends StatelessWidget {
  const _SideList();

  static const _inset = MinimalSpacing.s12;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final t = context.minimalTheme, needs = crew.needs.length;
    final search = context.minimal;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(_inset, 20, 0, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: t.caption.copyWith(color: t.mutedForeground),
              ),
            ),
          ),
          _IconAct(icon: LucideIcons.plus, label: add, act: act, small: true),
        ],
      ),
    );
    return Container(
      width: 224 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
      decoration: BoxDecoration(
        color: t.background,
        border: BorderDirectional(end: t.rule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 8, 12),
            // On the page title's line, the middle of its bar.
            child: StintSideName(
              middle: MinimalChromeMetrics.barHeight / 2,
              child: Row(
                children: [
                  Expanded(child: Text('Stint', maxLines: 1, style: t.h2)),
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
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _SearchLine(key: search.commandSpot),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final place in const [
                    Place.today,
                    Place.tasks,
                    Place.time,
                  ])
                    _SideRow(
                      w.nameOf(place),
                      selected: c.place == place,
                      count: place == Place.today ? needs : 0,
                      counted: w.questionCount(needs),
                      onPressed: () => host.go(place),
                    ),
                  heading(w.projects, w.newProject, host.newProject),
                  for (final project in c.projects)
                    _SideRow(
                      c.projectName(project.id),
                      selected:
                          c.place == Place.projects &&
                          c.openedProject == project.id,
                      count: crew.roomOf(project.id).unread,
                      counted: w.unreadCount(crew.roomOf(project.id).unread),
                      onPressed: () => host.openRoom(project.id),
                    ),
                  _SideRow(
                    w.allProjects,
                    quiet: true,
                    selected:
                        c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                  MinimalAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    itemBuilder: (context, talk) {
                      final agent = switch (talk.only) {
                        final who? => agentOf(who),
                        null => null,
                      };
                      return _SideRow(
                        agent?.name ?? crew.titleOf(talk),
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
                    _SideRow(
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
            padding: const EdgeInsets.all(8),
            child: _SideRow(
              c.personName('maya'),
              spoken: '${w.settings}, ${c.personName('maya')}',
              end: Icon(
                LucideIcons.settings2,
                size: 16,
                color: t.mutedForeground,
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

/// The way to Search: what it does, and the keys that open it.
class _SearchLine extends StatelessWidget {
  const _SearchLine({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, w = context.words;
    return MinimalPressable(
      onPressed: context.minimal.openSearch,
      semanticLabel: w.searchOrAsk,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: _SideList._inset),
          decoration: BoxDecoration(
            border: Border.all(color: t.borderStrong),
            borderRadius: BorderRadius.circular(t.shapeScheme.corners.small),
          ),
          child: Row(
            spacing: MinimalSpacing.s8,
            children: [
              Expanded(
                child: Text(
                  w.searchOrAsk,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.body.copyWith(color: t.mutedForeground),
                ),
              ),
              if (!context.isPhone)
                Text(
                  stintShortcut(context, LogicalKeyboardKey.keyK),
                  textDirection: TextDirection.ltr,
                  style: t.mono.copyWith(color: t.mutedForeground),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
    required this.selected,
    required this.onPressed,
    this.count = 0,
    this.counted,
    this.state,
    this.end,
    this.spoken,
    this.quiet = false,
  });

  final String label;
  final bool selected, quiet;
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
    final t = context.minimalTheme;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return MinimalPressable(
      onPressed: onPressed,
      selected: selected,
      radius: t.shapeScheme.corners.small,
      semanticLabel: [
        spoken ?? label,
        if (count > 0) ?counted,
        if (marked) context.words.agentState(state!),
      ].join(context.words.listSeparator),
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 34),
          padding: const EdgeInsets.symmetric(
            horizontal: _SideList._inset,
            vertical: MinimalSpacing.s4,
          ),
          decoration: selected
              ? BoxDecoration(
                  color: t.muted,
                  borderRadius: BorderRadius.circular(
                    t.shapeScheme.corners.small,
                  ),
                )
              : null,
          child: Row(
            spacing: MinimalSpacing.s8,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.body.copyWith(
                    color: quiet && !selected
                        ? t.mutedForeground
                        : t.foreground,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (marked) MinimalStatusIcon.work(state!, size: 14),
              if (count > 0)
                MinimalCounter(
                  count,
                  format: context.words.number,
                  textStyle: t.mono.copyWith(
                    color: t.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ?end,
            ],
          ),
        ),
      ),
    );
  }
}
