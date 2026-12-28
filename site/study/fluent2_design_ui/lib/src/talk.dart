part of '../stint_fluent2_design.dart';

/// A talk over its field. It runs over the page's margins, but for its end
/// where something stands [beside] it.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.beside = false,
  });

  final Widget talk, field;
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final over = -_Page.marginOf(context);
    // The page has made room for the keyboard already.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: over,
          end: beside ? 0 : over,
          top: -8,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: talk),
              // What was done is said over the field, not on it.
              RawToasterKeepClear(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    -over,
                    6,
                    -over,
                    (context.isPhone ? 8 : 20) +
                        (keyboard ? 0 : MediaQuery.paddingOf(context).bottom),
                  ),
                  child: field,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
