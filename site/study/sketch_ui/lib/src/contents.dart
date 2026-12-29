part of '../stint_sketch.dart';

/// The notebook's contents, on the inside of its cover: the places, the projects
/// and the chats.
class _Contents extends StatelessWidget {
  const _Contents();

  /// The paper between its lines and the rings of the binding.
  static const _clear = 8.0;

  /// As wide as its longest name needs beside a count, within reason: a page
  /// takes what a window leaves it.
  static double widthOf(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final longest = [
      for (final name in [
        for (final project in c.projects) c.projectName(project.id),
        for (final talk in crew.chats) crew.titleOf(talk),
        w.allProjects,
      ])
        widthOfAll(context, [
          TextSpan(text: name),
        ], context.sketchTheme.textTheme.body),
    ].reduce(math.max);
    final large = MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);
    // The margins of the list and of a row, the mark, the gaps and a count.
    return (longest + 12 + 2 * _Line.inset + 26 + 12 + 10 + 26)
            .clamp(224.0 * large, 300.0 * large)
            .ceilToDouble() +
        _clear;
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final t = context.sketchTheme.textTheme, needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => StintRoom(
      padding: const EdgeInsetsDirectional.fromSTEB(
        _Line.inset,
        14,
        _Line.inset,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(text, style: t.section)),
          ),
          _ToEdge(
            child: _IconAct(icon: LucideIcons.plus, label: add, act: act),
          ),
        ],
      ),
    );
    return SizedBox(
      width: widthOf(context),
      child: SafeArea(
        right: false,
        minimum: const EdgeInsetsDirectional.only(end: _clear)
            .resolve(Directionality.of(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StintRoom(
              padding: const EdgeInsetsDirectional.fromSTEB(
                12 + _Line.inset,
                _Page.headTop,
                _Line.inset,
                8,
              ),
              child: SizedBox(
                height: _Page.headHeight,
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text('Stint', style: t.display),
                        ),
                      ),
                    ),
                    _ToEdge(
                      child: Builder(
                        builder: (anchor) => _IconAct(
                          icon: LucideIcons.plus,
                          label: w.startNew,
                          act: () => host.startNew(anchor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: _SearchLine(key: context.book.commandSpot),
            ),
            Expanded(
              // Tab walks what scrolls by itself, however far it has scrolled.
              child: FocusTraversalGroup(
                policy: StintPaneTraversalPolicy(
                  requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                      ?.requestFocusCallback,
                ),
                child: SingleChildScrollView(
                  primary: false,
                  child: StintRoom(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      10,
                      0,
                      12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final place in const [
                          Place.today,
                          Place.tasks,
                          Place.time,
                        ])
                          _Line(
                            w.nameOf(place),
                            lead: host.kit.sign(signOfPlace(place), size: 20),
                            selected: c.place == place,
                            count: place == Place.today ? needs : 0,
                            counted: w.questionCount(needs),
                            onPressed: () => host.go(place),
                          ),
                        heading(w.projects, w.newProject, host.newProject),
                        for (final project in c.projects)
                          _Line(
                            c.projectName(project.id),
                            lead: _ProjectMark(project.id, small: true),
                            selected:
                                c.place == Place.projects &&
                                c.openedProject == project.id,
                            count: crew.roomOf(project.id).unread,
                            counted: w.unreadCount(
                              crew.roomOf(project.id).unread,
                            ),
                            onPressed: () => host.openRoom(project.id),
                          ),
                        _Line(
                          w.allProjects,
                          lead: host.kit.sign(StudioSign.projects, size: 20),
                          selected:
                              c.place == Place.projects &&
                              c.openedProject == null,
                          onPressed: () => host.go(Place.projects),
                        ),
                        heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                        SketchAnimatedRows<Talk>(
                          items: crew.chats,
                          keyOf: (talk) => talk.id,
                          itemBuilder: (context, talk) {
                            final agent = switch (talk.only) {
                              final who? => agentOf(who),
                              null => null,
                            };
                            return _Line(
                              agent?.name ?? crew.titleOf(talk),
                              lead: TalkFace(talk, size: 26),
                              selected:
                                  c.place == Place.chats &&
                                  c.openedChat == talk.id,
                              count: talk.unread,
                              counted: w.unreadCount(talk.unread),
                              state: agent == null
                                  ? null
                                  : crew.stateOf(agent.id),
                              onPressed: () => host.openTalk(talk.id),
                            );
                          },
                        ),
                        if (c.place == Place.chats &&
                            (c.openedChat == null || c.openedChat == 'new'))
                          _Line(
                            w.newChat,
                            lead: host.kit.sign(StudioSign.write, size: 20),
                            selected: true,
                            onPressed: host.newChat,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 0, 10),
              child: _Line(
                c.personName('maya'),
                spoken: '${w.settings}, ${c.personName('maya')}',
                lead: const _Face('maya', size: 26),
                end: SketchIcon(
                  LucideIcons.settings2,
                  size: 18,
                  color: context.sketchTheme.colors.textMuted,
                ),
                selected: c.place == Place.settings,
                onPressed: () => host.go(Place.settings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The way to Search: what it does, and the keys that open it.
class _SearchLine extends StatelessWidget {
  const _SearchLine({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, w = context.words;
    return _Press(
      onPressed: context.book.openSearch,
      label: w.searchOrAsk,
      child: SketchFrame(
        seed: 0x5ea,
        decoration: SketchDecoration(
          fill: t.colors.surface,
          edge: t.colors.pencil,
          stroke: t.stroke,
          radii: _cornersOf(context),
        ),
        child: Container(
          // As high as the search of a page.
          constraints: BoxConstraints(minHeight: t.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: _Line.inset),
          child: Row(
            spacing: SketchSpacing.small,
            children: [
              Expanded(
                child: Text(
                  w.searchOrAsk,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodySmall,
                ),
              ),
              Text(
                stintShortcut(context, LogicalKeyboardKey.keyK),
                textDirection: TextDirection.ltr,
                style: t.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line of the contents.
class _Line extends StatelessWidget {
  const _Line(
    this.label, {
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

  static const inset = 10.0;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: selected,
      child: _Press(
        onPressed: onPressed,
        selected: selected,
        label: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(
            horizontal: inset,
            vertical: SketchSpacing.tight,
          ),
          child: Row(
            spacing: 10,
            children: [
              SizedBox(width: 26, child: Center(child: lead)),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.body,
                ),
              ),
              if (marked) SketchWorkMark(state: state!, size: 18),
              if (count > 0) _Count(count),
              ?end,
            ],
          ),
        ),
      ),
    );
  }
}
