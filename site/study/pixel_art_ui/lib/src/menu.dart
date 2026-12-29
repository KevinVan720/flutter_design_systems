part of '../stint_pixel_art.dart';

/// The game's menu beside every page of a wide window: its places, its projects
/// and whom Maya writes to. A cursor stands before the one that is open. The
/// companions are in the status bar.
class _Menu extends StatelessWidget {
  const _Menu();

  /// As wide as its longest name needs beside a count, within reason: a page
  /// takes what a window leaves it.
  static double widthOf(BuildContext context) {
    final crew = context.crew, c = crew.c, grid = context.grid;
    final longest = [
      for (final name in [
        for (final project in c.projects) c.projectName(project.id),
        for (final talk in crew.chats) crew.titleOf(talk),
        c.words.allProjects,
      ])
        widthOfAll(context, [TextSpan(text: name)], context.px.textTheme.body),
    ].reduce(math.max);
    // Its margins, a row's own, the cursor, the mark, the gaps and a count.
    return grid.art(
      (grid.ceil(longest) + 7 + 2 + 7 + 16 + 10 + 14).clamp(118, 164),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final t = context.px, colors = t.colors, grid = context.grid;
    final needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => StintRoom(
      padding: EdgeInsetsDirectional.fromSTEB(
        grid.art(10),
        grid.art(7),
        grid.art(1),
        grid.art(1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: _set(
                text,
                t.textTheme.caption.copyWith(color: colors.textMuted),
                lines: 1,
              ),
            ),
          ),
          _IconAct(icon: PixelIcons.add, label: add, act: act, flat: true),
        ],
      ),
    );
    final people = [
      for (final talk in crew.chats)
        if (talk.only == null || agentOf(talk.only!) == null) talk,
    ];
    final spent = c.totalMinutes(mondayOf(studyToday));
    return SizedBox(
      width: widthOf(context),
      child: PixelPaint(
        painter: (canvas) => canvas
          ..rect(0, 0, canvas.width, canvas.height, colors.surface.face)
          ..startRect(canvas.width - 1, 0, 1, canvas.height, colors.edge),
        child: StintRoom(
          padding: EdgeInsetsDirectional.fromSTEB(
            grid.art(3),
            0,
            grid.art(4),
            grid.art(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  grid.art(10),
                  grid.art(9),
                  grid.art(1),
                  grid.art(7),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: PixelText(
                        'Stint',
                        fit: true,
                        style: t.textTheme.headline.copyWith(
                          color: colors.linkText,
                        ),
                      ),
                    ),
                    Builder(
                      builder: (anchor) => _IconAct(
                        icon: PixelIcons.add,
                        label: w.startNew,
                        act: () => host.startNew(anchor),
                      ),
                    ),
                  ],
                ),
              ),
              KeyedSubtree(
                key: context.game.commandSpot,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: grid.art(2)),
                  child: const _SearchLine(),
                ),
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
                    padding: EdgeInsets.symmetric(vertical: grid.art(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final place in const [
                          Place.today,
                          Place.tasks,
                          Place.time,
                        ])
                          _MenuRow(
                            w.nameOf(place),
                            lead: host.kit.sign(signOfPlace(place)),
                            selected: c.place == place,
                            count: place == Place.today ? needs : 0,
                            counted: w.questionCount(needs),
                            onPressed: () => host.go(place),
                          ),
                        heading(w.projects, w.newProject, host.newProject),
                        for (final project in c.projects)
                          _MenuRow(
                            c.projectName(project.id),
                            lead: _Emblem(project.id, art: 16),
                            selected:
                                c.place == Place.projects &&
                                c.openedProject == project.id,
                            count: crew.roomOf(project.id).unread,
                            counted: w.unreadCount(
                              crew.roomOf(project.id).unread,
                            ),
                            onPressed: () => host.openRoom(project.id),
                          ),
                        _MenuRow(
                          w.allProjects,
                          lead: host.kit.sign(StudioSign.projects),
                          selected:
                              c.place == Place.projects &&
                              c.openedProject == null,
                          onPressed: () => host.go(Place.projects),
                        ),
                        heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                        PixelAnimatedRows<Talk>(
                          items: people,
                          keyOf: (talk) => talk.id,
                          itemBuilder: (context, talk) => _MenuRow(
                            crew.titleOf(talk),
                            lead: TalkFace(talk, size: grid.art(16)),
                            selected:
                                c.place == Place.chats &&
                                c.openedChat == talk.id,
                            count: talk.unread,
                            counted: w.unreadCount(talk.unread),
                            onPressed: () => host.openTalk(talk.id),
                          ),
                        ),
                        if (c.place == Place.chats &&
                            (c.openedChat == null || c.openedChat == 'new'))
                          _MenuRow(
                            w.newChat,
                            lead: host.kit.sign(StudioSign.write),
                            selected: true,
                            onPressed: host.newChat,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const PixelDivider(),
              const PixelGapY(3),
              _MenuRow(
                c.personName('maya'),
                spoken:
                    '${w.settings}${w.listSeparator}${c.personName('maya')}',
                lead: _Face('maya', size: grid.art(16)),
                end: host.kit.sign(StudioSign.settings),
                selected: c.place == Place.settings,
                onPressed: () => host.go(Place.settings),
              ),
              // How much of the week's hours are in, as a game shows its strength.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  grid.art(8),
                  grid.art(3),
                  grid.art(8),
                  grid.art(1),
                ),
                child: Semantics(
                  label: w.ofTarget(spent, c.settings.weekTarget),
                  excludeSemantics: true,
                  child: PixelTooltip(
                    message: w.ofTarget(spent, c.settings.weekTarget),
                    child: PixelMeter(
                      value: (spent / math.max(1, c.settings.weekTarget)).clamp(
                        0,
                        1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The way to Search: what it does, and the keys that open it.
class _SearchLine extends StatelessWidget {
  const _SearchLine();

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, w = context.words, grid = context.grid;
    final quiet = t.textTheme.caption.copyWith(color: c.textMuted);
    return _Press(
      onPressed: context.game.openSearch,
      label: w.searchOrAsk,
      child: PixelPaint(
        // As high as the search of a page.
        minSize: const (0, 20),
        painter: (canvas) => canvas.well(colors: c, effects: t.relief),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: grid.art(5),
            vertical: grid.art(3),
          ),
          child: Row(
            children: [
              Expanded(child: _set(w.searchOrAsk, quiet, lines: 1)),
              const PixelGapX(3),
              PixelText(
                stintShortcut(context, LogicalKeyboardKey.keyK),
                textDirection: TextDirection.ltr,
                style: quiet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line of the menu: the cursor while it is open, a sign or a face, a name, and
/// how much is new.
class _MenuRow extends StatelessWidget {
  const _MenuRow(
    this.name, {
    required this.lead,
    required this.onPressed,
    this.selected = false,
    this.count = 0,
    this.counted,
    this.spoken,
    this.end,
  });

  final String name;
  final Widget lead;
  final bool selected;
  final int count;

  /// [count] in words, and the whole line where it says more than its name.
  final String? counted, spoken;
  final Widget? end;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, grid = context.grid;
    return StintOpenRow(
      open: selected,
      child: _Press(
        label: [
          spoken ?? name,
          if (count > 0) ?counted,
        ].join(context.words.listSeparator),
        selected: selected,
        onPressed: onPressed,
        child: PixelPaint(
          painter: (canvas) {
            if (!selected) return;
            canvas.bitmap(
              _Glyphs.cursor,
              canvas.rtl ? canvas.width - 7 : 2,
              (canvas.height - 7) ~/ 2,
              c.text,
              mirror: canvas.rtl,
            );
          },
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              grid.art(8),
              grid.art(1),
              grid.art(1),
              grid.art(1),
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: grid.art(16),
                  child: Center(child: lead),
                ),
                const PixelGapX(5),
                Expanded(child: _set(name, t.textTheme.body, lines: 1)),
                if (count > 0) ...[
                  const PixelGapX(3),
                  _Count(count),
                ] else if (end case final end?) ...[
                  const PixelGapX(3),
                  end,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
