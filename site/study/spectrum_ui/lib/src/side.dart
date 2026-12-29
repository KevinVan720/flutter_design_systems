part of '../stint_spectrum.dart';

/// Everything there is to open, on the grey beside the sheets: New, the places,
/// the projects and the chats, each with what is new in it.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final kit = context.kit, needs = crew.needs.length;
    Widget heading(String text) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 24, 0, 6),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: context.type.ui.s.copyWith(color: context.colors.detail),
        ),
      ),
    );
    return SizedBox(
      // Its names have room to grow with the text.
      width:
          256 +
          88 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0, 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Builder(
                builder: (anchor) => SpectrumButton(
                  variant: SpectrumButtonVariant.accent,
                  icon: const SpectrumIcon(SpectrumIcons.add),
                  onPressed: () => host.startNew(anchor),
                  child: Text(w.startNew),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  for (final place in const [
                    Place.today,
                    Place.tasks,
                    Place.time,
                  ])
                    _SideRow(
                      w.nameOf(place),
                      sign: kit.sign(signOfPlace(place)),
                      isOpen: c.place == place,
                      count: place == Place.today ? needs : 0,
                      counted: w.questionCount(needs),
                      onPressed: () => host.go(place),
                    ),
                  heading(w.projects),
                  for (final project in c.projects)
                    _SideRow(
                      c.projectName(project.id),
                      sign: SpectrumIcon(_projectIcon(context, project.id)),
                      isOpen:
                          c.place == Place.projects &&
                          c.openedProject == project.id,
                      count: crew.roomOf(project.id).unread,
                      counted: w.unreadCount(crew.roomOf(project.id).unread),
                      onPressed: () => host.openRoom(project.id),
                    ),
                  _SideRow(
                    w.allProjects,
                    sign: kit.sign(StudioSign.projects),
                    isOpen:
                        c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.nameOf(Place.chats)),
                  SpectrumAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    spacing: 6,
                    itemBuilder: (context, talk) {
                      final agent = switch (talk.only) {
                        final who? => agentOf(who),
                        null => null,
                      };
                      return _SideRow(
                        agent?.name ?? crew.titleOf(talk),
                        sign: kit.sign(StudioSign.chats),
                        isOpen:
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
                      sign: kit.sign(StudioSign.write),
                      isOpen: true,
                      onPressed: host.newChat,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One of them: its sign, its name, and at the end what an agent is at and how
/// much is new.
class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
    required this.sign,
    required this.isOpen,
    required this.onPressed,
    this.count = 0,
    this.counted,
    this.state,
  });

  final String label;
  final Widget sign;
  final bool isOpen;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// What an agent is at.
  final RawWorkState? state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, words = context.type.ui.m;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: isOpen,
      child: RawButton(
        onPressed: onPressed,
        selected: isOpen,
        semanticSelected: isOpen,
        semanticLabel: [
          label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) {
          final hovered = states.contains(WidgetState.hovered);
          final ink = isOpen || hovered || states.contains(WidgetState.pressed)
              ? c.body
              : c.subdued;
          return SpectrumSurface(
            face: SpectrumFace(
              fill: c.layer1.withValues(alpha: 0),
              radius: context.look.corners.control,
              focus: states.contains(WidgetState.focused),
              focusGap: -2,
            ),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 8, 6),
                    child: Row(
                      spacing: 8,
                      children: [
                        IconTheme.merge(
                          data: IconThemeData(size: 20, color: ink),
                          child: sign,
                        ),
                        Expanded(
                          child: Text(
                            label,
                            style: words.copyWith(
                              color: ink,
                              fontWeight: isOpen ? FontWeight.w700 : null,
                              fontVariations: isOpen
                                  ? const [FontVariation.weight(700)]
                                  : null,
                            ),
                          ),
                        ),
                        if (marked) SpectrumWorkMark(state: state!, size: 16),
                        if (count > 0)
                          SpectrumNotificationBadge(
                            count: count,
                            semanticLabel: '',
                          ),
                      ],
                    ),
                  ),
                ),
                if (isOpen || hovered)
                  PositionedDirectional(
                    start: 4,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: c.gray[isOpen ? 800 : 400],
                      ),
                      child: const SizedBox(width: 2, height: 18),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
