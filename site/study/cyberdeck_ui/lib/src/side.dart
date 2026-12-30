part of '../stint_cyberdeck.dart';

/// Stint's mark: a block of the fill cut at its corners with a wire's plug on
/// it, the name in condensed capitals beside it.
class _StintMark extends StatelessWidget {
  const _StintMark();

  @override
  Widget build(BuildContext context) {
    final look = context.look, c = context.colors;
    return Semantics(
      label: 'Stint',
      excludeSemantics: true,
      // The mark where the places' signs start, the name where their words do.
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 20),
        child: Row(
          spacing: 8,
          children: [
            SizedBox.square(
              dimension: 24,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.fill,
                  shape: _cut(context, 6),
                ),
                child: Icon(LucideIcons.timer, size: 14, color: c.onFill),
              ),
            ),
            Flexible(
              child: Text(
                context.capitals('Stint'),
                style: look.textTheme.title,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Search, in words with its keys.
class _SearchKey extends StatelessWidget {
  const _SearchKey({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final w = context.words, type = context.look.textTheme;
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => _Pips(
        states,
        child: _Plate(
          color: context.colors.well,
          edge: states.contains(WidgetState.hovered)
              ? context.colors.text
              : context.colors.edge,
          child: SizedBox(
            height: context.look.controlHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                spacing: 8,
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 18,
                    color: context.colors.textMuted,
                  ),
                  Expanded(
                    child: Text(
                      w.searchOrAsk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.secondary,
                    ),
                  ),
                  if (!largeText(context))
                    Text(
                      keys,
                      textDirection: TextDirection.ltr,
                      style: type.secondary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What stands at the foot of a wide window's side: the way to every project
/// and every chat, and Maya's own place.
class _Links extends StatelessWidget {
  const _Links(this.host);

  final _WorkspaceState host;

  /// What the head, the two keys and the places leave of the window's height; null
  /// where that is too little for a list.
  static double? _roomOf(BuildContext context) {
    final scale = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
    final room =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical -
        (184 + 5 * (50 + 26 * (scale - 1)));
    return room < 170 * scale ? null : room;
  }

  @override
  Widget build(BuildContext context) {
    final c = host.c, crew = host.crew, w = c.words;
    final room = _roomOf(context);
    final links = [
      _LinksHead(w.projects),
      for (final project in c.projects)
        _Link(
          sign: _ProjectTile(project.id, size: 22),
          name: c.projectName(project.id),
          unread: crew.roomOf(project.id).unread,
          isOpen: c.place == Place.projects && c.openedProject == project.id,
          onPressed: () => host.openRoom(project.id),
        ),
      const SizedBox(height: 10),
      _LinksHead(w.nameOf(Place.chats)),
      for (final talk in crew.chats)
        _Link(
          key: ValueKey(talk.id),
          sign: TalkFace(talk, size: 22),
          name: switch (talk.only) {
            final who? => crew.shortName(who),
            null => crew.titleOf(talk),
          },
          unread: talk.unread,
          isOpen: c.place == Place.chats && c.openedChat == talk.id,
          onPressed: () => host.openTalk(talk.id),
        ),
    ];
    final own = StintRowSemantics(
      label: [w.settings, c.personName('maya')].join(w.listSeparator),
      onTap: () => host.go(Place.settings),
      child: CyberdeckListTile(
        // Its picture where the places' signs start, its name where their words do.
        leading: const StintSideAvatar(
          start: 4,
          width: 20,
          child: _Face('maya', size: 24),
        ),
        title: Text(c.personName('maya')),
        subtitle: Text(w.settings),
        selected: c.place == Place.settings,
        showRule: false,
        onTap: () => host.go(Place.settings),
      ),
    );
    // They follow the places as far as there is room for them.
    return room == null
        ? own
        : SizedBox(
            height: room,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: links,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                own,
              ],
            ),
          );
  }
}

class _LinksHead extends StatelessWidget {
  const _LinksHead(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 4),
    child: Semantics(
      header: true,
      child: Text(
        context.capitals(title),
        semanticsLabel: title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.look.textTheme.caption,
      ),
    ),
  );
}

/// The way to a project or a chat.
class _Link extends StatelessWidget {
  const _Link({
    super.key,
    required this.sign,
    required this.name,
    required this.unread,
    required this.isOpen,
    required this.onPressed,
  });

  final Widget sign;
  final String name;
  final int unread;
  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, w = context.words;
    return StintOpenRow(
      open: isOpen,
      child: RawButton(
        onPressed: onPressed,
        selected: isOpen,
        semanticLabel: [
          name,
          if (unread > 0) w.unreadCount(unread),
        ].join(w.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => _Lit(
          states,
          row: true,
          on: isOpen ? c.fill : null,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.fill.withValues(alpha: isOpen ? 1 : 0),
              shape: _cut(context, 6),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 34),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(19, 4, 10, 4),
                child: Row(
                  spacing: 11,
                  children: [
                    MediaQuery.withNoTextScaling(child: sign),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.look.textTheme.body.copyWith(
                          color: isOpen ? c.onFill : null,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (unread > 0)
                      Text(
                        w.number(unread),
                        style: context.look.textTheme.tag.copyWith(
                          color: isOpen ? c.onFill : c.mark,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
