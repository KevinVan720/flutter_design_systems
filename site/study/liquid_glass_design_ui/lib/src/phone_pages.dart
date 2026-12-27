part of '../stint_liquid_glass_design.dart';

/// A phone's pages: the tabs' own, with the tab bar at its foot, and over it the pages that are [opened], each of which comes from the side and
/// goes back there, under a finger as well. The tab bar goes as one of those comes, and is there again as soon as it sets off back.
class _PhonePages extends StatelessWidget {
  const _PhonePages({required this.places, required this.foot, required this.opened, required this.onBack});
  final Widget places, foot;
  final List<GlassPage<void>> opened;

  /// Called with the key of a page that a finger has taken back.
  final ValueChanged<LocalKey?> onBack;

  @override
  Widget build(BuildContext context) => Navigator(
    onDidRemovePage: (page) => onBack(page.key),
    pages: [
      GlassPage(
        key: const ValueKey('places'),
        child: Stack(
          children: [
            Positioned.fill(child: places),
            Positioned(left: 0, right: 0, bottom: 0, child: foot),
          ],
        ),
      ),
      ...opened,
    ],
  );
}
