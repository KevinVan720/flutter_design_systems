import 'package:appliance_ui/appliance_ui.dart';

import '../kit.dart';

/// Slots lit as work goes, a ring, unlit plates, a page's outcome, a
/// needle, pull to refresh.
Widget kitFeedbackDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Feedback',
  sections: const [_Feedback(), _Live()],
);

class _Feedback extends StatelessWidget {
  const _Feedback();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const KitSection(
        title: 'Progress',
        note: 'A slot lit as far as the work has gone; a ring lit round.',
        children: [
          ApplianceProgressBar(value: 0.4, semanticLabel: 'Uploading'),
          ApplianceProgressBar(semanticLabel: 'Working'),
          KitRow(
            children: [
              ApplianceProgressRing(value: 0.7, semanticLabel: 'Saving'),
              ApplianceProgressRing(semanticLabel: 'Working'),
              ApplianceProgressRing(
                size: 20,
                stroke: 3,
                semanticLabel: 'Small',
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      const KitSection(
        title: 'Loading',
        note: 'Unlit plates where the words will stand.',
        children: [
          Row(
            children: [
              ApplianceSkeleton(width: 48, height: 48, circle: true),
              SizedBox(width: ApplianceSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ApplianceSkeleton(width: 180, height: 14),
                    SizedBox(height: ApplianceSpacing.small),
                    ApplianceSkeleton(width: 120, height: 12),
                  ],
                ),
              ),
            ],
          ),
          ApplianceSkeleton(height: 96),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Outcomes',
        note: 'A whole page\'s outcome under its lamp.',
        children: [
          ApplianceStatusView(
            status: ApplianceStatus.error,
            title: const Text('Payment failed'),
            message: const Text('Your card was declined. Nothing was taken.'),
            actions: [
              ApplianceButton.filled(
                onPressed: () {},
                child: const Text('Try again'),
              ),
              ApplianceButton(
                onPressed: () {},
                child: const Text('Use another card'),
              ),
            ],
          ),
          const ApplianceStatusView(
            status: ApplianceStatus.success,
            title: Text('Order placed'),
            message: Text('Order 1048 arrives on Tuesday.'),
          ),
          const ApplianceStatusView(
            status: ApplianceStatus.working,
            title: Text('Placing your order'),
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      const KitSection(
        title: 'Meters',
        note: 'A needle over a printed scale, red near the top.',
        children: [
          KitRow(
            children: [
              ApplianceMeter(
                value: 0.62,
                label: Text('Storage'),
                valueText: '6.2 of 10 GB',
              ),
              ApplianceMeter(
                value: 0.92,
                label: Text('Budget'),
                valueText: '£276 of £300',
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Pull to refresh',
        note: 'Pull down: the ring fills, its lamp lights, it turns.',
        children: [
          SizedBox(
            height: 200,
            child: ApplianceRefresh(
              onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
              child: ListView(
                children: const [
                  ApplianceListTile(
                    title: Text('Order 1048'),
                    subtitle: Text('Arrives Tuesday'),
                  ),
                  ApplianceListTile(
                    title: Text('Order 1042'),
                    subtitle: Text('Delivered'),
                  ),
                  ApplianceListTile(
                    title: Text('Order 1039'),
                    subtitle: Text('Delivered'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Work as it goes, and things that change in their place.
class _Live extends StatefulWidget {
  const _Live();

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  final _messages = ScrollController();
  var _count = 1204;
  var _saved = false;
  var _packing = const ['Kettle', 'Toaster', 'Two mugs'];
  var _said = const [
    'The kettle has left the depot.',
    'It is due between 10:00 and 12:00.',
    'The driver is Ravi.',
    'Six stops before yours.',
  ];
  var _unread = 0;
  var _atEnd = true;
  var _heard = const Duration(seconds: 7);

  @override
  void dispose() {
    _messages.dispose();
    super.dispose();
  }

  void _say() => setState(() {
    _said = [..._said, 'Now ${9 - _said.length % 9} stops before yours.'];
    if (!_atEnd) _unread++;
  });

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitSection(
          title: 'Work',
          note: 'A jewel lamp for each state, with a sign of its own.',
          children: [
            KitRow(
              children: [
                for (final state in RawWorkState.values)
                  ApplianceWorkMark(state: state, size: 24),
              ],
            ),
          ],
        ),
        const SizedBox(height: ApplianceSpacing.extraLarge),
        KitSection(
          title: 'Changes in place',
          note: 'Digits turn like a counter\'s, a word gives way to the next.',
          children: [
            KitRow(
              children: [
                ApplianceCounter(value: _count, textStyle: t.title),
                ApplianceButton(
                  onPressed: () => setState(() => _count += 97),
                  child: const Text('Count on'),
                ),
                ApplianceButton(
                  onPressed: () => setState(() => _saved = !_saved),
                  child: ApplianceSwap<bool>(
                    value: _saved,
                    builder: (context, saved) => Text(saved ? 'Saved' : 'Save'),
                  ),
                ),
              ],
            ),
            ApplianceArrivingText(
              'Order 1048 has ${_packing.length} things in it.',
              done: true,
              textStyle: t.body,
            ),
          ],
        ),
        const SizedBox(height: ApplianceSpacing.extraLarge),
        KitSection(
          title: 'Rows that move',
          note: 'A row makes room as it comes and closes it as it goes.',
          children: [
            ApplianceAnimatedRows<String>(
              items: _packing,
              itemBuilder: (context, thing) =>
                  ApplianceListTile(title: Text(thing)),
            ),
            KitRow(
              children: [
                ApplianceButton(
                  onPressed: () => setState(
                    () => _packing = [..._packing.skip(1), _packing.first],
                  ),
                  child: const Text('First to last'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: ApplianceSpacing.extraLarge),
        KitSection(
          title: 'The newest message',
          note: 'The list stays at its end until you scroll up.',
          children: [
            SizedBox(
              height: 180,
              child: ApplianceFollowEnd(
                controller: _messages,
                newCount: _unread,
                onFollowingChanged: (following) => setState(() {
                  _atEnd = following;
                  if (following) _unread = 0;
                }),
                child: ListView(
                  controller: _messages,
                  children: [
                    for (final words in _said)
                      ApplianceListTile(title: Text(words)),
                  ],
                ),
              ),
            ),
            KitRow(
              children: [
                ApplianceButton(onPressed: _say, child: const Text('Next one')),
              ],
            ),
          ],
        ),
        const SizedBox(height: ApplianceSpacing.extraLarge),
        KitSection(
          title: 'Code and sound',
          note: 'Lines in a window, and a level meter to play from.',
          children: [
            const ApplianceCodeBlock.lines(
              [
                RawCodeLine('int stops(Van van) {'),
                RawCodeLine(
                  '  return van.stops;',
                  change: RawLineChange.removed,
                ),
                RawCodeLine(
                  '  return van.stops - van.done;',
                  change: RawLineChange.added,
                ),
                RawCodeLine('}'),
              ],
              label: 'van.dart',
              lineNumbers: true,
            ),
            ApplianceSoundBars(
              levels: const [.3, .6, .9, .7, .4, .8, 1, .6, .3, .5, .8, .4],
              position: _heard,
              duration: const Duration(seconds: 21),
              onSeek: (to) => setState(() => _heard = to),
            ),
          ],
        ),
      ],
    );
  }
}
