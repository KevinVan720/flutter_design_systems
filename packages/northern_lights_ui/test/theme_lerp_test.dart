// Between two themes: colours, type and every style blend.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFFF0000), _blue = Color(0xFF0000FF);

AuroraThemeData _all(AuroraThemeData theme, Color color) {
  final style = AuroraStyle(backgroundColor: WidgetStatePropertyAll(color));
  return theme.copyWith(
    buttonStyle: style,
    iconButtonStyle: style,
    textFieldStyle: style,
    checkboxStyle: style,
    radioStyle: style,
    switchStyle: style,
    sliderStyle: style,
    selectStyle: style,
    menuStyle: style,
    tabStyle: style,
    segmentedStyle: style,
    chipStyle: style,
    cardStyle: style,
    listTileStyle: style,
    dialogStyle: style,
    toastStyle: style,
    progressStyle: style,
    navigationStyle: style,
    avatarStyle: style,
    floatingActionButtonStyle: style,
    linkStyle: style,
    toggleGroupStyle: style,
    toolbarStyle: style,
    appBarStyle: style,
    paginationStyle: style,
    pageDotsStyle: style,
    stepProgressStyle: style,
    tooltipStyle: style,
    popoverStyle: style,
    sheetStyle: style,
    bannerStyle: style,
    commandPaletteStyle: style,
    calendarStyle: style,
    pickerStyle: style,
    ratingStyle: style,
    fileUploadStyle: style,
    disclosureStyle: style,
    listGroupStyle: style,
    sectionHeaderStyle: style,
    badgeStyle: style,
    tagStyle: style,
    mediaStyle: style,
    descriptionListStyle: style,
    timelineStyle: style,
    tableStyle: style,
    dataTableStyle: style,
    treeStyle: style,
    reorderableListStyle: style,
    swipeActionsStyle: style,
    refreshIndicatorStyle: style,
    scrollAreaStyle: style,
    splitViewStyle: style,
    carouselStyle: style,
    chatBubbleStyle: style,
    statusViewStyle: style,
    skeletonStyle: style,
    meterStyle: style,
    chartStyle: style,
    statStyle: style,
    swapStyle: style,
    animatedRowsStyle: style,
    counterStyle: style,
    arrivingTextStyle: style,
    followEndStyle: style,
    workMarkStyle: style,
    codeBlockStyle: style,
    soundBarsStyle: style,
    confirmStyle: style,
    mentionsStyle: style,
    imageViewerStyle: style,
    boardStyle: style,
  );
}

List<AuroraStyle?> _stylesOf(AuroraThemeData theme) => [
  theme.buttonStyle,
  theme.iconButtonStyle,
  theme.textFieldStyle,
  theme.checkboxStyle,
  theme.radioStyle,
  theme.switchStyle,
  theme.sliderStyle,
  theme.selectStyle,
  theme.menuStyle,
  theme.tabStyle,
  theme.segmentedStyle,
  theme.chipStyle,
  theme.cardStyle,
  theme.listTileStyle,
  theme.dialogStyle,
  theme.toastStyle,
  theme.progressStyle,
  theme.navigationStyle,
  theme.avatarStyle,
  theme.floatingActionButtonStyle,
  theme.linkStyle,
  theme.toggleGroupStyle,
  theme.toolbarStyle,
  theme.appBarStyle,
  theme.paginationStyle,
  theme.pageDotsStyle,
  theme.stepProgressStyle,
  theme.tooltipStyle,
  theme.popoverStyle,
  theme.sheetStyle,
  theme.bannerStyle,
  theme.commandPaletteStyle,
  theme.calendarStyle,
  theme.pickerStyle,
  theme.ratingStyle,
  theme.fileUploadStyle,
  theme.disclosureStyle,
  theme.listGroupStyle,
  theme.sectionHeaderStyle,
  theme.badgeStyle,
  theme.tagStyle,
  theme.mediaStyle,
  theme.descriptionListStyle,
  theme.timelineStyle,
  theme.tableStyle,
  theme.dataTableStyle,
  theme.treeStyle,
  theme.reorderableListStyle,
  theme.swipeActionsStyle,
  theme.refreshIndicatorStyle,
  theme.scrollAreaStyle,
  theme.splitViewStyle,
  theme.carouselStyle,
  theme.chatBubbleStyle,
  theme.statusViewStyle,
  theme.skeletonStyle,
  theme.meterStyle,
  theme.chartStyle,
  theme.statStyle,
  theme.swapStyle,
  theme.animatedRowsStyle,
  theme.counterStyle,
  theme.arrivingTextStyle,
  theme.followEndStyle,
  theme.workMarkStyle,
  theme.codeBlockStyle,
  theme.soundBarsStyle,
  theme.confirmStyle,
  theme.mentionsStyle,
  theme.imageViewerStyle,
  theme.boardStyle,
];

void main() {
  final light = _all(AuroraThemeData.light(), _red);
  final dark = _all(AuroraThemeData.dark(), _blue);

  test('its ends are the two themes', () {
    for (final (t, end) in [(0.0, light), (1.0, dark)]) {
      final theme = AuroraThemeData.lerp(light, dark, t);
      expect(theme.colors, end.colors);
      expect(theme.textTheme, end.textTheme);
      expect(theme.lights, end.lights);
      expect(theme.effects, end.effects);
      expect(theme.glyphs, end.glyphs);
    }
    expect(AuroraThemeData.lerp(light, light, 0.3), same(light));
  });

  test('in the middle the colours and every style have blended', () {
    final theme = AuroraThemeData.lerp(light, dark, 0.5);
    expect(
      theme.colors.ink,
      Color.lerp(light.colors.ink, dark.colors.ink, 0.5),
    );
    expect(
      theme.textTheme.body.color,
      Color.lerp(light.textTheme.body.color, dark.textTheme.body.color, 0.5),
    );
    for (final style in _stylesOf(theme)) {
      expect(
        style!.backgroundColor!.resolve(const {}),
        Color.lerp(_red, _blue, 0.5),
      );
    }
  });

  test('the light blends, in the theme and in a style', () {
    AuroraThemeData lit(AuroraLights lights, double light) =>
        AuroraThemeData.dark(
          lights: lights,
          effects: AuroraEffects(light: light),
          buttonStyle: AuroraEffects(light: light).asStyle(),
        );
    final from = lit(AuroraLights.boreal, 0.2);
    final to = lit(AuroraLights.storm, 0.8);
    final theme = AuroraThemeData.lerp(from, to, 0.5);
    expect(theme.effects.light, moreOrLessEquals(0.5));
    expect(
      theme.lights.blue,
      AuroraLights.lerp(from.lights, to.lights, 0.5).blue,
    );
    final own = theme.buttonStyle!.slots[AuroraEffects.slot]!.resolve(const {});
    expect((own! as AuroraEffects).light, moreOrLessEquals(0.5));
  });
}
