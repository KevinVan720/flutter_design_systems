part of '../stint_carbon.dart';

/// Carbon's side navigation: the places, and under Projects and Chats every one
/// of them with what is new in it.
class _Side extends StatelessWidget {
  const _Side();

  static double widthOf(BuildContext context) =>
      CarbonSideNavigation.width *
      MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, crew = context.crew, c = crew.c;
    final w = c.words, colors = context.colors;
    Widget place(Place place, {bool isOpen = true}) => _SideLink(
      icon: _icons[signOfPlace(place)],
      name: w.nameOf(place),
      count: host.waitingIn(place),
      said: host.waitingIn(place) == 0 ? null : host.waitingWords(place),
      isOpen: isOpen && c.place == place,
      onPressed: () => host.go(place),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: BorderDirectional(
          end: BorderSide(color: colors.borderSubtle00),
        ),
      ),
      child: SizedBox(
        width: widthOf(context),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: w.goTo,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                place(Place.today),
                place(Place.tasks),
                place(Place.time),
                place(Place.projects, isOpen: c.openedProject == null),
                for (final project in c.projects)
                  _SideLink(
                    name: c.projectName(project.id),
                    count: crew.roomOf(project.id).unread,
                    said: switch (crew.roomOf(project.id).unread) {
                      0 => null,
                      final unread => w.unreadCount(unread),
                    },
                    isOpen:
                        c.place == Place.projects &&
                        c.openedProject == project.id,
                    onPressed: () => host.openRoom(project.id),
                  ),
                place(
                  Place.chats,
                  isOpen: !crew.chats.any((talk) => talk.id == c.openedChat),
                ),
                for (final talk in crew.chats)
                  _SideLink(
                    key: ValueKey(talk.id),
                    name: switch (talk.only) {
                      final who? => crew.shortName(who),
                      null => crew.titleOf(talk),
                    },
                    agent: switch (talk.only) {
                      final who? => agentOf(who)?.id,
                      null => null,
                    },
                    count: talk.unread,
                    said: talk.unread == 0 ? null : w.unreadCount(talk.unread),
                    isOpen: c.place == Place.chats && c.openedChat == talk.id,
                    onPressed: () => host.openTalk(talk.id),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of the side navigation: a place with its icon, or without one what
/// belongs to the place over it.
class _SideLink extends StatelessWidget {
  const _SideLink({
    super.key,
    this.icon,
    required this.name,
    required this.count,
    this.said,
    this.agent,
    required this.isOpen,
    required this.onPressed,
  });

  final IconData? icon;
  final String name;

  /// How much is new there, and the same in words.
  final int count;
  final String? said;
  final String? agent;
  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.type, w = context.words;
    return StintOpenRow(
      open: isOpen,
      child: RawButton(
        onPressed: onPressed,
        selected: isOpen,
        semanticSelected: isOpen,
        semanticLabel: [name, ?said].join(w.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) {
          final lit =
              isOpen ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = lit ? c.textPrimary : c.textSecondary;
          final fill = isOpen
              ? c.backgroundSelected
              : states.contains(WidgetState.pressed)
              ? c.backgroundActive
              : states.contains(WidgetState.hovered)
              ? c.backgroundHover
              : const Color(0x00000000);
          return CarbonFocusBorder(
            shown: states.contains(WidgetState.focused),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                border: BorderDirectional(
                  start: BorderSide(
                    width: 3,
                    color: isOpen
                        ? c.borderInteractive
                        : const Color(0x00000000),
                  ),
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    CarbonSideNavigation.itemHeight,
                    RawTapTargets.of(context).sizeOn().height,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: icon == null
                            ? null
                            : Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: CarbonIcon(icon!, size: 16, color: ink),
                              ),
                      ),
                      Expanded(
                        child: Row(
                          spacing: 8,
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    (icon == null
                                            ? type.bodyCompact01
                                            : type.headingCompact01)
                                        .copyWith(color: ink),
                              ),
                            ),
                            // Quieter than Carbon's label: here it only tells
                            // whose chat it is.
                            if (agent case final agent?)
                              CarbonIcon(
                                _agentSigns[agent]!,
                                size: 16,
                                color: c.iconSecondary,
                              ),
                          ],
                        ),
                      ),
                      if (count > 0)
                        Text(
                          w.number(count),
                          style: type.label01.copyWith(color: ink),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
