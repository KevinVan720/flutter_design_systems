import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/week-strip/week_strip.dart' show LedgerDayMark;

/// The texts of Ledger's components that ui_core doesn't have, such as
/// "Statement balance".
///
/// They are English. For another language, extend this class and give your
/// class to [delegateOf]. Common texts, such as Cancel and Close, are ui_core's
/// and come in 30 languages.
///
/// ```dart
/// MaterialApp(localizationsDelegates: [LedgerLocalizations.delegateOf(germanWords, isSupported: (l) => l.languageCode == 'de'), RawWidgetsLocalizations.delegate], home: const HomePage())
/// ```
class LedgerLocalizations {
  /// The English texts.
  const LedgerLocalizations();

  /// The texts at [context].
  ///
  /// In a language without a [delegateOf], they are ui_core's where it has one,
  /// and English otherwise.
  static LedgerLocalizations of(BuildContext context) {
    final words = Localizations.of<LedgerLocalizations>(
      context,
      LedgerLocalizations,
    );
    if (words != null && words is! _LedgerNoWords) return words;
    return (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
        ? const LedgerLocalizations()
        : _LedgerLocalizationsShared(RawWidgetsLocalizations.of(context));
  }

  /// Puts [words] into an app's `localizationsDelegates`, for the languages
  /// that [isSupported] accepts; null accepts every one.
  static LocalizationsDelegate<LedgerLocalizations> delegateOf(
    LedgerLocalizations words, {
    bool Function(Locale locale)? isSupported,
  }) => _LedgerWordsDelegate(words, isSupported);

  /// The text "Statement balance"; no component of Ledger shows it.
  String get statementBalance => 'Statement balance';

  /// The text "Due"; no component of Ledger shows it.
  String get due => 'Due';

  /// The text "Saved after"; no component of Ledger shows it.
  String get savedAfter => 'Saved after';

  /// The hint of an empty [LedgerComposer].
  String get composerHint => 'Write a message';

  /// The send button of a [LedgerComposer].
  String get send => 'Send';

  /// The attach button of a [LedgerComposer].
  String get attach => 'Attach';

  /// The stop button of a [LedgerComposer].
  String get stop => 'Stop';

  /// The voice message button of a [LedgerComposer].
  String get voiceMessage => 'Voice message';

  /// The text "Card number"; no component of Ledger shows it.
  String get cardNumber => 'Card number';

  /// The text "Expires"; no component of Ledger shows it.
  String get cardExpires => 'Expires';

  /// The text "CVC"; no component of Ledger shows it.
  String get cardCvc => 'CVC';

  /// The text "Name on card"; no component of Ledger shows it.
  String get nameOnCard => 'Name on card';

  /// The name of a [LedgerNetWorthChart] for a screen reader.
  String get netWorthChart => 'Net worth by month';

  /// The name of a [LedgerCumulativeChart] for a screen reader.
  String get cumulativeChart => 'Spent through the month against the budget';

  /// The name of a [LedgerDayBars] for a screen reader.
  String get dayBars => 'Spent per day';

  /// The name of a [LedgerMonthLine] for a screen reader.
  String get monthLine => 'Balance through the month';

  /// The name of a [LedgerMonthBars] for a screen reader.
  String get monthBars => 'By month';

  /// The name of a [LedgerStepTotal] for a screen reader.
  String get stepTotal => 'Bills summed as they fall due';

  /// The name of a [LedgerGoalChart] for a screen reader.
  String get goalChart => 'Saved over time against the target';

  /// The name of a [LedgerGauge] for a screen reader.
  String get spent => 'Spent';

  /// The name of a [LedgerStackBar] for a screen reader.
  String get allocation => 'Allocation';

  /// The text "Budget"; no component of Ledger reads it.
  String get budget => 'Budget';

  /// The text "Saved"; no component of Ledger reads it.
  String get saved => 'Saved';

  /// The tag of an unread [LedgerNoteRow].
  String get unread => 'New';

  /// The title of a [LedgerSuggestion].
  String get suggested => 'Suggested';

  /// The button of a [LedgerSuggestion].
  String get use => 'Use';

  /// A [LedgerSuggestion] for a screen reader, such as "Use the suggested $40".
  String suggestionLabel(String action, String title, String figure) =>
      '$action the ${title.toLowerCase()} $figure';

  /// The name of a [LedgerIconPicker] for a screen reader.
  String get icon => 'Icon';

  /// The name of a [LedgerWays] for a screen reader.
  String get waysToMoveMoney => 'Ways to move money';

  /// What a [LedgerActionBar] says while it is busy.
  String get working => 'Working…';

  /// What a [LedgerTransactionRow] says before the payment is booked.
  String get pending => 'Pending';

  /// The hint of a [LedgerFileUpload].
  String get attachHint => 'Attach a photo or a PDF';

  /// The label of a date field.
  String get date => 'Date';

  /// The name of a [LedgerWeekStrip] for a screen reader.
  String get thisWeek => 'This week';

  /// The hint of a [LedgerCommandPalette].
  String get commandHint => 'Type a command or search';

  /// The filter button of a [LedgerSearchEntry].
  String get filters => 'Filters';

  /// The name of the avatar that opens the profile and the settings.
  String get profileAndSettings => 'Profile and settings';

  /// The name of a [LedgerPagination] or [LedgerPageDots] for a screen reader.
  String get pages => 'Pages';

  /// The name of a [LedgerBreadcrumb] for a screen reader.
  String get breadcrumb => 'Breadcrumb';

  /// The name of the menu that chooses a page of a table.
  String get choosePage => 'Choose the page';

  /// What a screen reader offers in place of pulling down to refresh.
  String get fetchAgain => 'Fetch again';

  /// What is shown while a pull to refresh is loading.
  String get fetching => 'Fetching';

  /// What a screen reader says when a pull to refresh is done.
  String get fetched => 'Fetched';

  /// What is shown while the page is pulled down.
  String get pullToFetch => 'Pull to fetch';

  /// What is shown once letting go would refresh the page.
  String get letGoToFetch => 'Let go to fetch';

  /// The button of a dialog that only informs.
  String get gotIt => 'Got it';

  /// What a select shows before something is chosen.
  String get chooseOne => 'Choose one';

  /// What a screen reader adds to the last page of a [LedgerBreadcrumb].
  String get currentPage => 'Current page';

  /// The minus button of the [LedgerStepper] called [label].
  String lower(String label) => 'Lower $label';

  /// The plus button of the [LedgerStepper] called [label].
  String raise(String label) => 'Raise $label';

  /// The label of the first day of a range.
  String get rangeFrom => 'From';

  /// The label of the last day of a range.
  String get rangeTo => 'To';

  /// How many [nights] a range of days has.
  String nightsLabel(int nights) => '${_digits(nights)} nights';

  /// A [day] of a [LedgerWeekStrip] for a screen reader, such as "Monday kept".
  String dayMarkLabel(String day, LedgerDayMark mark) => switch (mark) {
    LedgerDayMark.kept => '$day kept',
    LedgerDayMark.missed => '$day missed',
    LedgerDayMark.today => '$day today, still to do',
    LedgerDayMark.upcoming => '$day to come',
  };

  /// What a screen reader says of a finished entry of a [LedgerTimeline].
  String get timelineDone => 'done';

  /// What a screen reader says of the current entry of a [LedgerTimeline].
  String get timelineUnderWay => 'under way';

  /// What a screen reader says of a coming entry of a [LedgerTimeline].
  String get timelineToCome => 'to come';

  /// The name of the back button that leads to [place].
  String backTo(String place) => 'Back to $place';

  /// The name of the button for [page] in a [LedgerPagination].
  String pageLabel(int page, int count) => 'Page ${_digits(page)}';

  /// The [names] of a [LedgerAvatarStack] for a screen reader, and how many
  /// [more] there are.
  String avatarsLabel(List<String> names, int more) {
    if (more > 0) return '${names.join(', ')} and ${_digits(more)} more';
    return names.length == 1
        ? names.first
        : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  }

  /// The name of the logo that leads to the first page, with the app's [name].
  String homeLabel(String name) => '$name, home';

  /// What a screen reader adds to an unread [LedgerNoteRow].
  String get unreadState => 'unread';

  /// A badge's [count] for a screen reader.
  String unreadCount(int count) => '${_digits(count)} unread';

  /// What a day adds up to, from an [amount] that is already text.
  String netLabel(String amount) => 'Net $amount';

  /// The button that removes the file called [name].
  String removeFile(String name) => 'Remove $name';

  /// A [LedgerBell] with [unread] new notifications, for a screen reader.
  String notificationsLabel(int unread) =>
      'Notifications, ${_digits(unread)} unread';

  /// How many filters of a search are on.
  String filtersInForce(int count) => '${_digits(count)} in force';

  /// The text below the sum in the middle of a [LedgerPieChart]; null shows
  /// none.
  String? get pieTotal => 'Total';

  // A count in the reader's digits: English's here, the reader's in another
  // language.
  String _digits(int n) =>
      const DefaultRawWidgetsLocalizations().formatDecimal(n);
}

// Ledger's text in another language when the app gives none: ui_core's
// where it has the word, English where it has none, and the reader's digits.
class _LedgerLocalizationsShared extends LedgerLocalizations {
  const _LedgerLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get date => _shared.unspecifiedDate;

  @override
  String get working => _shared.loadingLabel;

  @override
  String get commandHint => _shared.searchFieldLabel;

  @override
  String get choosePage => _shared.selectAllButtonLabel;

  @override
  String get fetchAgain => _shared.refreshLabel;

  @override
  String get fetching => _shared.refreshingMessage;

  @override
  String get fetched => _shared.refreshedMessage;

  @override
  String get rangeFrom => _shared.dateRangeStartLabel;

  @override
  String get rangeTo => _shared.dateRangeEndLabel;

  @override
  String backTo(String place) => _shared.backButtonTooltip;

  @override
  String pageLabel(int page, int count) => _shared.positionLabel(page, count);

  @override
  String avatarsLabel(List<String> names, int more) =>
      [...names, if (more > 0) '+${_digits(more)}'].join(_shared.listSeparator);

  @override
  String removeFile(String name) =>
      [_shared.tagInputDeleteLabel, name].join(_shared.listSeparator);

  // ui_core has no word for a pie's whole: the figure stands alone.
  @override
  String? get pieTotal => null;

  @override
  String _digits(int n) => _shared.formatDecimal(n);
}

// What a delegate of the app's loads in a locale it leaves out: English,
// which [LedgerLocalizations.of] reads as no words of the app's.
class _LedgerNoWords extends LedgerLocalizations {
  const _LedgerNoWords();
}

class _LedgerWordsDelegate extends LocalizationsDelegate<LedgerLocalizations> {
  const _LedgerWordsDelegate(this.words, this.supported);

  final LedgerLocalizations words;
  final bool Function(Locale locale)? supported;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<LedgerLocalizations> load(Locale locale) =>
      SynchronousFuture<LedgerLocalizations>(
        supported?.call(locale) ?? true ? words : const _LedgerNoWords(),
      );

  @override
  bool shouldReload(_LedgerWordsDelegate old) =>
      old.words != words || old.supported != supported;
}
