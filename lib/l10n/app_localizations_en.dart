// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get khatmaMode => 'Khatma';

  @override
  String get returnToMushaf => 'Back to the Mushaf';

  @override
  String khatmaGap(int count, String n, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pages',
      one: '1 page',
    );
    return '$_temp0 skipped without counting ($pages)';
  }

  @override
  String get khatmaGapRead => 'I read them';

  @override
  String khatmaGapReturn(String p) {
    return 'Back to $p';
  }

  @override
  String get myKhatma => 'My khatma';

  @override
  String get continueKhatma => 'Continue';

  @override
  String newPortionDay(int count, String n, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You read $n pages yesterday. ',
      one: 'You read 1 page yesterday. ',
      zero: '',
    );
    return 'A new day’s portion has begun. ${_temp0}Your khatma is saved: $done / $total';
  }

  @override
  String khatmaMissed(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pages missed',
      one: '1 page missed',
    );
    return '$_temp0';
  }

  @override
  String khatmaMissedShort(String n) {
    return 'missed $n';
  }

  @override
  String khatmaMissedOptional(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pages missed',
      one: '1 page missed',
    );
    return '$_temp0 (optional)';
  }

  @override
  String get khatmaMissedSpread =>
      'Read them on top of today’s portion if you like; otherwise they spread over the days left.';

  @override
  String get khatmaMissedKept =>
      'Read them on top of today’s portion if you like. Your daily portion stays the same.';

  @override
  String newPortionMissed(
    int count,
    String n,
    String target,
    String onTime,
    String done,
    String total,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You missed $n pages',
      one: 'You missed 1 page',
    );
    String _temp1 = intl.Intl.selectLogic(onTime, {
      'yes': ', enough to finish on time',
      'other': '',
    });
    return 'A new day’s portion has begun. $_temp0, and today’s portion is $target$_temp1. Your khatma is saved: $done / $total';
  }

  @override
  String get exitKhatma => 'Return to regular reading';

  @override
  String get planOptions => 'Khatma settings';

  @override
  String get planCatchUp => 'Catch up on missed days';

  @override
  String get planDate => 'Redistribute remaining pages to meet the deadline';

  @override
  String get planExtend => 'Keep the daily goal and extend the plan if needed';

  @override
  String get planSplit => 'Split the daily goal across prayers';

  @override
  String get planWeights =>
      'Adjust the shares to distribute pages. Set a share to zero to skip a prayer.';

  @override
  String get planAlerts => 'Remind me ten minutes after each prayer';

  @override
  String get planCity => 'Choose a city in Prayer Times first';

  @override
  String get planMap => 'Khatma map';

  @override
  String get planUnread => 'Unread pages';

  @override
  String get planHistory => 'Khatma history';

  @override
  String get planAverage => 'Average pages per reading day';

  @override
  String get planTime => 'Recorded reading time';

  @override
  String get planGeneral => 'All reading activity';

  @override
  String get planManual =>
      'Mark earlier pages as read and reset progress from this page onward in this khatma only.';

  @override
  String get planFirstGap => 'First unread page';

  @override
  String get planMissing => 'Outside this plan';

  @override
  String get planComplete => 'Complete';

  @override
  String get planPartial => 'In progress';

  @override
  String get planNew => 'Not started';

  @override
  String get appName => 'Tadbeer';

  @override
  String get appTagline => 'Quran Reading & Reflection';

  @override
  String get home => 'Home';

  @override
  String get quran => 'Quran';

  @override
  String get notes => 'Notes';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get highlights => 'Highlights';

  @override
  String get search => 'Search';

  @override
  String get settings => 'Settings';

  @override
  String get salawatReminder =>
      'Reminder to send blessings upon the Prophet and his family';

  @override
  String get readyReminders => 'Ready-to-use reminders';

  @override
  String get customReminders => 'Custom reminders';

  @override
  String get portionReminderPreset => 'Daily khatma portion';

  @override
  String get portionReminderRequiresPlan =>
      'Start a khatma to enable this reminder';

  @override
  String get configureRepeat => 'Set repetition';

  @override
  String get notificationReminders => 'Notifications';

  @override
  String get intervalRepeat => 'Repeat';

  @override
  String get salawatReadAloud => 'Read the phrase aloud';

  @override
  String get salawatNotificationTone => 'Notification tone';

  @override
  String get customReminderInterval => 'Custom duration in minutes';

  @override
  String get invalidReminderInterval =>
      'Enter a number of minutes greater than zero.';

  @override
  String get salawatIntervalLabel => 'Reminder interval';

  @override
  String salawatInterval(String minutes) {
    return 'Every $minutes minutes';
  }

  @override
  String get salawatToday => 'Today';

  @override
  String get salawatTomorrow => 'Tomorrow';

  @override
  String get notificationRemindersDescription =>
      'Schedule a one-time or repeating notification.';

  @override
  String get alarmPresetsDescription =>
      'Enable a preset alarm and edit its time, or add an alarm of your own.';

  @override
  String get reminderCenterCardHint => 'Alarms and notifications';

  @override
  String get reminderCenterTitle => 'Alerts';

  @override
  String get addNotificationReminder => 'Add reminder';

  @override
  String get editNotificationReminder => 'Edit reminder';

  @override
  String get overlappingReminderTitle =>
      'Alarm and notification at the same time';

  @override
  String get overlappingReminderBody =>
      'A notification for this option is already active at the same time. Use the alarm alone or keep both?';

  @override
  String get useAlarmOnly => 'Use alarm only';

  @override
  String get keepBothReminders => 'Keep both';

  @override
  String get savedAlarms => 'Saved alarms';

  @override
  String get savedNotifications => 'Saved notifications';

  @override
  String get salawatPreview => 'Preview recording';

  @override
  String get salawatPreviewStop => 'Stop preview';

  @override
  String get salawatPreviewFailed => 'Could not play the recording';

  @override
  String get salawatEveryHour => 'Every hour';

  @override
  String get salawatEveryTwoHours => 'Every two hours';

  @override
  String salawatShortInterval(String minutes) {
    return 'Every $minutes minutes';
  }

  @override
  String get salawatEveryThreeHours => 'Every three hours';

  @override
  String get salawatEveryFourHours => 'Every four hours';

  @override
  String get reminderScheduleFailed =>
      'Settings saved, but the alert could not be scheduled on this device.';

  @override
  String get reminderPlatformUnavailable =>
      'Scheduled alerts are unavailable on this device.';

  @override
  String get testReminderNow => 'Try reminder now';

  @override
  String get editPresetAlarmTime => 'Edit time';

  @override
  String get guideAlarmsTitle => 'Alarms';

  @override
  String get guidePrayerLocation =>
      'Choose your city or tap “Use my location”. The timetable shows today’s times, and the home card shows the next prayer and time remaining. Use the arrows to browse other days, and use Prayer notifications to turn alerts for all five prayers on or off.';

  @override
  String get guidePrayerAdjustment =>
      'In Prayer time settings, choose a prayer and enter today’s start time from your local timetable. Review both times before saving. The minute difference applies daily, and you can restore the calculated time.';

  @override
  String get guidePrayerAdvanced =>
      'Tadbeer suggests a calculation method for your location. In Advanced options, you can change it or enable Hanafi Asr. A note indicates when the time may be estimated.';

  @override
  String get tourPrayerBody =>
      'Choose your city or use your location. The home card shows the next prayer and time remaining. Tap it for the timetable and adjustment settings.';

  @override
  String get whatsNewTitle => 'What’s new in Tadbeer?';

  @override
  String get whatsNewPrayerBody =>
      'See the next prayer on Home. After choosing a location, notifications for all five prayers are on by default. You can turn alerts for all five prayers off on the prayer times page.';

  @override
  String get whatsNewSalawatBody =>
      'Find this reminder under More → Alerts → Notifications. Set it once or on repeat and choose recitation or the notification tone.';

  @override
  String get whatsNewOpenPrayer => 'Open prayer times';

  @override
  String get whatsNewOpenSalawat => 'Open notifications';

  @override
  String get tourAlertsTitle => 'Alarms and notifications';

  @override
  String get tourAlertsBody =>
      'In More → Alerts, edit a preset alarm or add one. Under Notifications, set a one-time or repeating reminder to send blessings upon the Prophet and his family, using recitation or the notification tone.';

  @override
  String get guideAlarmsBody =>
      'Enable a preset alarm and edit its time on the card, or add your own alarm. Use “Try alarm now” to hear the alarm sound.';

  @override
  String get reminders => 'Reminders';

  @override
  String get ayahLinks => 'Ayah Links';

  @override
  String get backup => 'Backup & Restore';

  @override
  String get duas => 'Duas';

  @override
  String get quranDuas => 'Duas from the Quran';

  @override
  String get tasbeehAndIstighfar => 'Istighfar & Tasbeeh';

  @override
  String get booksAndBooklets => 'Books & Booklets';

  @override
  String get about => 'About Tadbeer';

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get prayerCardHint => 'Daily times and the next prayer';

  @override
  String get prayerMyLocation => 'My location';

  @override
  String get prayerSetCity => 'Choose a city to see prayer times';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerMethodMakkah => 'Umm al-Qura';

  @override
  String get prayerMethodEgypt => 'Egyptian Authority of Survey';

  @override
  String get prayerMethodTurkiye => 'Türkiye (Diyanet)';

  @override
  String get prayerMethodSingapore => 'Singapore';

  @override
  String get prayerMethodKarachi => 'Karachi';

  @override
  String get prayerMethodNorthAmerica => 'North America (ISNA)';

  @override
  String get prayerMethodLeague => 'Muslim World League';

  @override
  String get prayerMethodJafari => 'Jafari (Leva Institute)';

  @override
  String get prayerMethodTehran => 'Tehran';

  @override
  String prayerRemaining(String hours, String minutes) {
    return '$hours:$minutes remaining';
  }

  @override
  String prayerRemainingMinutes(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$minutes minutes left',
      one: '1 minute left',
      zero: 'Under a minute left',
    );
    return '$_temp0';
  }

  @override
  String prayerRemainingHours(String hours, String minutes) {
    return '$hours hr $minutes min left';
  }

  @override
  String get prayerLocationFailed =>
      'Could not determine your location or time zone. Choose a city from the list.';

  @override
  String get prayerChangeCity => 'Change location';

  @override
  String get prayerPreviousDay => 'Previous day';

  @override
  String get prayerNextDay => 'Next day';

  @override
  String get prayerToday => 'Today’s prayer times';

  @override
  String get prayerTimesUnavailable =>
      'Times could not be calculated for this day. Check your location, calculation settings, or a local timetable.';

  @override
  String get prayerMayBeEstimated => 'Time may be estimated';

  @override
  String get prayerAdjustmentsSkipped =>
      'Minute adjustments were skipped for this day because they conflict with the order of prayer times or with sunrise and sunset.';

  @override
  String get prayerAdjustmentsInvalid =>
      'These adjustments cannot be saved because they conflict with today’s prayer order or with sunrise and sunset. Review the adjusted times.';

  @override
  String get prayerNotifications => 'Prayer notifications';

  @override
  String get prayerNotificationsHelp =>
      'Get an alert when each of the five prayers begins. The schedule is refreshed when you open the app.';

  @override
  String get prayerNotificationsPermission =>
      'Allow Tadbeer notifications in device settings to receive prayer alerts.';

  @override
  String get prayerNotificationSettings => 'Notification settings';

  @override
  String get prayerExactNotifications => 'Allow exact timing';

  @override
  String get prayerExactNotificationsHelp =>
      'Without this permission, Android may delay the notification.';

  @override
  String prayerNotificationTitle(String prayer) {
    return 'It’s time for $prayer';
  }

  @override
  String prayerEstimatedNotificationTitle(String prayer) {
    return 'The time for $prayer may be estimated';
  }

  @override
  String get prayerEstimatedNotice =>
      'Some times may use a high-latitude estimate. Compare with your local timetable.';

  @override
  String get prayerCalculation => 'Calculation method';

  @override
  String get prayerUpcoming => 'Next prayer';

  @override
  String get prayerSearchCity => 'Search for a city';

  @override
  String get prayerLocating => 'Locating…';

  @override
  String get prayerUseLocation => 'Use my location';

  @override
  String get prayerCitiesUnavailable => 'Could not load the city list';

  @override
  String get prayerHanafiAsr => 'Hanafi Asr';

  @override
  String get prayerPolarEstimate =>
      'Estimate by the nearest suitable day in polar regions';

  @override
  String get prayerSettings => 'Prayer time settings';

  @override
  String get prayerAdvanced => 'Advanced options';

  @override
  String get prayerCalculationHelp =>
      'The app suggests a method based on your location. Change it if your local timetable uses a different method. The difference usually affects Fajr and Isha.';

  @override
  String get prayerHanafiHelp => 'Uses the later Hanafi start time for Asr.';

  @override
  String get prayerPolarHelp =>
      'If times cannot be calculated for this day, estimate them using the nearest day with calculable times.';

  @override
  String get prayerMinuteAdjustment => 'Adjust a prayer time';

  @override
  String get prayerAdjustmentHelp =>
      'Choose today’s start time from your local timetable. Saving applies the same difference in minutes every day.';

  @override
  String prayerCalculatedTime(String time) {
    return 'Calculated time $time';
  }

  @override
  String prayerAdjustedTime(String base, String adjusted, String minutes) {
    return 'Calculated $base, adjusted $adjusted ($minutes min daily)';
  }

  @override
  String get prayerResetAdjustment => 'Restore the calculated time';

  @override
  String get prayerAdjustmentLimit =>
      'Choose a time within two hours of the calculated time.';

  @override
  String get prayerAdjustmentInvalidTime =>
      'This time is unavailable on this day. Choose another time.';

  @override
  String get more => 'More';

  @override
  String get tadbeerVerseRef => 'Surah Muhammad · Verse 24';

  @override
  String get tadbeerMessage =>
      'Engage with the Quran, reflect on its verses, contemplate their meanings, connect related verses, record your thoughts, and draw inspiration from its guidance.';

  @override
  String get surahs => 'Surahs';

  @override
  String get juzs => 'Juzs';

  @override
  String get jumpToPage => 'Jump to Page';

  @override
  String get go => 'Go';

  @override
  String get cancel => 'Cancel';

  @override
  String get options => 'Options';

  @override
  String get mushafMap => 'Mushaf map';

  @override
  String get mapTab => 'Map';

  @override
  String get reflectionLog => 'Reflection log';

  @override
  String get noReflectionsYet => 'No reflections yet';

  @override
  String get reflectionsEmptyHint =>
      'Long-press a verse and choose “Reflection” to start your log.';

  @override
  String get guidedPathways => 'Guided pathways';

  @override
  String get guidedPathwaysHint =>
      'Short journeys: one verse a day with an insight and a question. Finish a day to unlock the next.';

  @override
  String get completeDay => 'Day done';

  @override
  String get pathwayUnlockHint =>
      'Finish today\'s portion to unlock the next day';

  @override
  String get pathwayComplete => 'Pathway complete!';

  @override
  String get memorization => 'Memorization';

  @override
  String get memorizationHint =>
      'Pick a surah: each verse is hidden except its first word. Recall it, reveal, and rate yourself; we bring it back at the right time.';

  @override
  String get nothingDueToday => 'Nothing due today';

  @override
  String get chooseSurahToMemorize => 'Choose a surah to memorize';

  @override
  String get tapToReveal => 'Tap to reveal';

  @override
  String get needsReview => 'Needs review';

  @override
  String get mastered => 'Mastered';

  @override
  String get sessionDone => 'Session done!';

  @override
  String get reflectOnIt => 'Reflect';

  @override
  String get fromMushafStart => 'From the start';

  @override
  String get setKhatmaPosition => 'Set my khatma position';

  @override
  String get pageNumberLabel => 'Page number';

  @override
  String get markPortionDone => 'Mark today’s portion done';

  @override
  String get reflectionsThisMonth => 'Reflections this month';

  @override
  String get portionReminderPrompt => 'When should we remind you daily?';

  @override
  String get portionReminderSet => 'We’ll remind you every day';

  @override
  String get reflectedToday => 'Reflected on today';

  @override
  String get memorizedDone => 'Memorized';

  @override
  String get journeyBackupSection => 'Khatma, stats, memorization and pathways';

  @override
  String get dailyJourney => 'Daily journey';

  @override
  String get adhkarReminders => 'Adhkar reminders';

  @override
  String get morningAdhkarReminder => 'Morning adhkar';

  @override
  String get eveningAdhkarReminder => 'Evening adhkar';

  @override
  String get monthlyReport => 'Monthly report';

  @override
  String get activeDaysLabel => 'Active days';

  @override
  String get reflectionsLabel => 'Reflections';

  @override
  String get memorizedLabel => 'Verses memorized';

  @override
  String get continueWhereYouLeft => 'Continue where you left off';

  @override
  String get adhkarKind => 'Adhkar';

  @override
  String get weeklyGoals => 'Weekly goals';

  @override
  String get editGoals => 'Edit goals';

  @override
  String get pagesGoal => 'Pages';

  @override
  String get reflectionsGoal => 'Reflections';

  @override
  String get focusMode => 'Focus mode';

  @override
  String get swipeForNextAyah => 'Swipe for the next verse';

  @override
  String get myJourney => 'My Quran Journey';

  @override
  String get startKhatmaTitle => 'Start your khatma';

  @override
  String get startKhatmaHint =>
      'Pick a duration; we split the Mushaf into a daily portion and track your progress.';

  @override
  String get startKhatma => 'Start khatma';

  @override
  String get cancelKhatma => 'Cancel khatma';

  @override
  String get cancelKhatmaConfirm =>
      'This khatma’s progress will be removed; your reading history stays.';

  @override
  String get onTrack => 'On track';

  @override
  String get todayPortion => 'Today’s portion';

  @override
  String get keepReading => 'Keep reading';

  @override
  String get streakDays => 'Day streak';

  @override
  String get totalPagesRead => 'Pages read';

  @override
  String get khatmasLabel => 'Khatmas';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get close => 'Close';

  @override
  String get clearText => 'Clear';

  @override
  String get sajdah => 'Sajdah';

  @override
  String get addNote => 'Note';

  @override
  String get removeBookmark => 'Remove Bookmark';

  @override
  String get highlight => 'Highlight';

  @override
  String get removeHighlight => 'Remove Highlight';

  @override
  String get copy => 'Copy';

  @override
  String get share => 'Share';

  @override
  String get shareAsImage => 'Share verse as a card';

  @override
  String get shareImage => 'Share image';

  @override
  String get cardSquare => 'Post';

  @override
  String get cardStory => 'Story';

  @override
  String get cardDark => 'Dark';

  @override
  String get cardLight => 'Light';

  @override
  String get copiedToClipboard => 'Ayah copied to clipboard';

  @override
  String get newFreeNote => 'Free Note';

  @override
  String get noteTitle => 'Note Title';

  @override
  String get noteContent => 'Write your reflection or note here...';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get deleteConfirmTitle => 'Confirm Delete';

  @override
  String get deleteConfirmMessage =>
      'Are you sure you want to delete this item? This action cannot be undone.';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get noNotesYet => 'No notes yet';

  @override
  String get freeNoteLabel => 'Free Note';

  @override
  String get ayahNoteLabel => 'Ayah Reflection';

  @override
  String get goToAyah => 'Go to Ayah';

  @override
  String get noBookmarksYet => 'No bookmarks yet';

  @override
  String get noHighlightsYet => 'No highlights yet';

  @override
  String get bookmarksEmptyHint =>
      'Long-press any verse in the Mushaf and choose “Save” to find it here.';

  @override
  String get highlightsEmptyHint =>
      'Long-press any verse in the Mushaf and choose “Highlight” to color it.';

  @override
  String get openMushaf => 'Open the Mushaf';

  @override
  String get searchGlobalPlaceholder =>
      'Search Quran, notes, reflections, and more...';

  @override
  String get searchAll => 'All';

  @override
  String get searchBookmarksHint => 'Search bookmarks...';

  @override
  String get searchHighlightsHint => 'Search highlights...';

  @override
  String get searchRemindersHint => 'Search reminders...';

  @override
  String get searchNotesHint => 'Search notes...';

  @override
  String get tadbeerSectionTitle => 'Tadbeer';

  @override
  String get approvedSourcesTitle => 'Approved Sources';

  @override
  String get searchInAllSections => 'Search in All Sections';

  @override
  String get filterSearchTitle => 'Filter Search Scope';

  @override
  String get selectSearchSection => 'Select a section to search directly';

  @override
  String get noSearchResults => 'No matching results found';

  @override
  String get addReminder => 'Add Reminder';

  @override
  String get editReminder => 'Edit Reminder';

  @override
  String get reminderTitle => 'Reminder Title (optional)';

  @override
  String get defaultReminderTitle => 'Daily Quran Reading';

  @override
  String get reminderTime => 'Time';

  @override
  String get repeatDaily => 'Repeat Daily';

  @override
  String get repeatOnce => 'Once';

  @override
  String get selectDays => 'Repeat Days';

  @override
  String get noRemindersYet => 'No reading reminders added';

  @override
  String get remindersEmptyHint =>
      'Add a reminder for your daily reading with the “Add reminder” button below.';

  @override
  String get newAyahLink => 'New Ayah Link';

  @override
  String get addToAyahLink => 'Add to Ayah Links';

  @override
  String get networkView => 'Network';

  @override
  String get orderedView => 'Ordered';

  @override
  String get autoLayout => 'Auto Layout';

  @override
  String get linkTitle => 'Link Title / Theme';

  @override
  String get linkTitleHint => 'e.g., Patience in Adversity';

  @override
  String get linkDescription => 'General Note / Idea (optional)';

  @override
  String get linkDescriptionHint =>
      'Record your reflection connecting these verses...';

  @override
  String get addVerse => 'Add Verse';

  @override
  String get resetToCenter => 'Center View';

  @override
  String get noAyahLinksYet => 'No ayah links yet';

  @override
  String get ayahLinksSubtitle =>
      'Personal maps connecting verses explored during Tadbeer';

  @override
  String get exportBackup => 'Export Backup File';

  @override
  String get restoreBackup => 'Restore from Backup';

  @override
  String get restoreWarningTitle => 'Important Restore Notice';

  @override
  String get restoreWarningMessage =>
      'Restoring a backup will completely replace your current user data. It will not merge. Do you want to proceed?';

  @override
  String get confirmRestore => 'Replace & Restore';

  @override
  String get saveToDeviceFiles => 'Save to Device Files';

  @override
  String get shareViaApps => 'Share via Apps';

  @override
  String get backupSavedSuccess => 'Backup saved to files successfully';

  @override
  String get restoreSuccess => 'Data restored successfully';

  @override
  String get corruptBackupError =>
      'Invalid or corrupt backup file. Restore cancelled to protect your data.';

  @override
  String get dataSaveFailed =>
      'Some of your data could not be saved on this device. Try again, and export a backup if it keeps happening.';

  @override
  String get dataLoadFailed =>
      'Some saved data could not be read. Nothing was deleted; consider exporting a backup.';

  @override
  String get corruptItemsSkipped =>
      'Some damaged saved items were skipped (not deleted).';

  @override
  String get enterBackupPassword =>
      'Encryption password (without it, anyone can open the file)';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeMode => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System Default';

  @override
  String get languageTitle => 'Language';

  @override
  String get fontSize => 'Quran Font Size';

  @override
  String get mushafPaperTone => 'Mushaf Paper';

  @override
  String get paperClassic => 'Classic';

  @override
  String get paperSepia => 'Warm Sepia';

  @override
  String get aboutContent =>
      'Tadbeer is a Quranic project aimed at fostering contemplation of Allah\'s verses, helping reflect on the meanings of the Holy Quran, pondering its guidance, and living by its teachings—so our relationship with the Quran is grounded in contemplation, understanding, and guidance, not recitation alone.';

  @override
  String get resumeReading => 'Resume Reading';

  @override
  String get quranDuasTitle => 'Quranic Duas';

  @override
  String get quranDuasSubtitle =>
      'Duas of Prophets and the righteous in the Book of Allah';

  @override
  String get morningEveningAdhkarTitle => 'Morning & Evening Adhkar';

  @override
  String get morningEveningAdhkarSubtitle =>
      'Daily Adhkar & fortress of the Muslim with counters';

  @override
  String get ahlulbaytDuasTitle => 'Ahlulbayt Duas';

  @override
  String get ahlulbaytDuasSubtitle =>
      'Al-Sahifa al-Sajjadiyya and supplications of Ahlulbayt';

  @override
  String get sunnahDuasTitle => 'Sunnah Duas';

  @override
  String get sunnahDuasSubtitle =>
      'Authentic prophetic supplications for ease and relief';

  @override
  String get jawamiDuasTitle => 'Comprehensive Duas';

  @override
  String get jawamiDuasSubtitle =>
      'Comprehensive prayers for goodness in this life and the hereafter';

  @override
  String get selectedDuasTitle => 'Selected Duas';

  @override
  String get selectedDuasSubtitle =>
      'On character, guidance, steadfastness, piety and a good end';

  @override
  String get offlineQuranAndReflection => 'Offline Quran & Contemplation';

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String get searchSurahsHint => 'Search surahs...';

  @override
  String get allSurahsWithCount => 'All Surahs (114 Surahs)';

  @override
  String get verifiedDocumentation => 'Verified Source';

  @override
  String get edit => 'Edit';

  @override
  String get editNote => 'Edit Note';

  @override
  String get tadbeerPause => 'Tadbeer Pause';

  @override
  String get ayahLink => 'Ayah Link';

  @override
  String get exportTadbeerJournal => 'Export Tadbeer Journal';

  @override
  String get continueLabel => 'Continue';

  @override
  String get doNotShowAgain => 'Do not show this intro again';

  @override
  String get curatedPathways => 'Curated Pathways';

  @override
  String get searchAyahLinksHint => 'Search ayah links or surahs...';

  @override
  String get noAyahLinkSearchResults => 'No matching results found';

  @override
  String get tryAnotherAyahLinkSearch =>
      'Try searching with another word or surah name';

  @override
  String get importPathway => 'Import Pathway';

  @override
  String get editTitleAndDescription => 'Edit Title & Description';

  @override
  String get deleteAyahLink => 'Delete Link';

  @override
  String get typographyAndReading => 'Typography & Reading';

  @override
  String get quranFontFamily => 'Quran Font Family';

  @override
  String get resetToDefault => 'Reset to Default';

  @override
  String get applicationSection => 'Application';

  @override
  String get dataSection => 'Data';

  @override
  String get dailyRemindersSubtitle => 'Daily reading reminders & schedules';

  @override
  String get backupSubtitle => 'Offline encrypted backup & restore';

  @override
  String get resetData => 'Reset User Data';

  @override
  String get resetDataSubtitle =>
      'Delete notes, bookmarks, highlights and reset app settings';

  @override
  String get confirmReset => 'Confirm Reset';

  @override
  String get resetSuccess => 'Data reset successfully';

  @override
  String get resetWarningMessage =>
      'Are you sure you want to delete all notes, bookmarks, highlights, tasbeeh counts, and khatma and memorization progress, and restore default app settings? This cannot be undone unless you have a backup.';

  @override
  String get sourcesAndCredits => 'Sources & Documentation:';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicyTitle => 'Privacy & Security Charter';

  @override
  String get privacyPolicySubtitle =>
      'Your data stays protected, with no servers or trackers';

  @override
  String get alertType => 'Alert Type:';

  @override
  String get notificationAlert => 'Notification';

  @override
  String get notificationSubtitle => 'Standard status bar notification';

  @override
  String get alarmAlert => 'Alarm';

  @override
  String get alarmSubtitle => 'Continuous ring like an alarm';

  @override
  String get repeatMode => 'Repeat Mode:';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get testAlertTooltip => 'Test notification or alarm now';

  @override
  String get testNotificationNow => 'Test notification now';

  @override
  String get testAlarmNow => 'Try alarm now';

  @override
  String get testAlarmSentSuccess =>
      'Test alarm triggered — check notifications to stop';

  @override
  String get testNotificationSentSuccess =>
      'Test notification sent — check status bar';

  @override
  String get testAlertPermissionError =>
      'Could not trigger alert. Please check notification permissions in device settings';

  @override
  String get specificDays => 'Specific days';

  @override
  String get exportBackupSubtitle =>
      'Select data to include in the encrypted backup (.quranbackup):';

  @override
  String get restoreBackupSubtitle =>
      'Restore data from a previously saved .quranbackup file. Current data will be completely replaced after verifying file integrity.';

  @override
  String get restoreFailed => 'Restore Failed';

  @override
  String get selectBackupLocation => 'Select backup destination';

  @override
  String get backupCreateFailed => 'Failed to create backup';

  @override
  String get viewAyah => 'View Ayah';

  @override
  String get duaCopiedSuccess => 'Supplication text copied successfully';

  @override
  String get noDuasFound => 'No supplications match your search';

  @override
  String get allDuasFilter => 'All';

  @override
  String get morningAdhkar => 'Morning Adhkar';

  @override
  String get eveningAdhkar => 'Evening Adhkar';

  @override
  String get resetCounters => 'Reset Counters';

  @override
  String get adhkarCountersResetSuccess => 'Adhkar counters have been reset';

  @override
  String get dhikrCopiedSuccess => 'Dhikr copied successfully';

  @override
  String get copyDhikr => 'Copy Dhikr';

  @override
  String get completed => 'Completed';

  @override
  String get once => 'Once';

  @override
  String get searchAhlulbaytHint =>
      'Search Ahlulbayt supplications & Al-Sahifa...';

  @override
  String get ahlulbaytDuasScreenTitle => 'Supplications of Ahlulbayt';

  @override
  String get copyFullDua => 'Copy full supplication';

  @override
  String get fullDuaCopiedSuccess =>
      'Full supplication text copied to clipboard';

  @override
  String get decreaseFontSize => 'Decrease font size';

  @override
  String get increaseFontSize => 'Increase font size';

  @override
  String get fullAuthenticText => 'Full Authentic Text';

  @override
  String get copyDuaTooltip => 'Copy supplication text';

  @override
  String get tableOfContents => 'Table of Contents';

  @override
  String get previousSection => 'Previous Section';

  @override
  String get nextSection => 'Next Section';

  @override
  String get previousDua => 'Previous Dua';

  @override
  String get nextDua => 'Next Dua';

  @override
  String get shareFile => 'Share File';

  @override
  String get copyContent => 'Copy Content';

  @override
  String get preparingDocument => 'Preparing and loading document...';

  @override
  String get retry => 'Retry';

  @override
  String get openAndReadPdf => 'Open & Read PDF';

  @override
  String get noTextContentAvailable =>
      'No text content available for this publication currently.';

  @override
  String get verifiedPamphletPdf => 'Verified Booklet • PDF';

  @override
  String get directTextReading => 'Direct Text Reading';

  @override
  String get textCopied => 'Text copied to clipboard successfully.';

  @override
  String get fileNotFound => 'File not found on device.';

  @override
  String get noTextContent => 'No text content available.';

  @override
  String get textFile => 'Text File';

  @override
  String get openInQuran => 'Open in Quran';

  @override
  String get editVerseNote => 'Edit Note';

  @override
  String get removeVerseFromLink => 'Remove from Link';

  @override
  String get removeAyahFromLinkTitle => 'Remove Ayah from Link';

  @override
  String get reflectionNote => 'Reflection Note';

  @override
  String get reflectionNoteColon => 'Reflection note:';

  @override
  String get ayahReflectionNoteTitle => 'Ayah Reflection Note';

  @override
  String get ayahReflectionNoteHint =>
      'Write your reflection or the connection you noted...';

  @override
  String get noAyahsAddedToLink => 'No verses have been added to this link yet';

  @override
  String get addAyahsToBuildMap =>
      'Add connected verses to build your reflection map';

  @override
  String get addAyah => 'Add Verse';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get allCategories => 'All';

  @override
  String get istighfar => 'Istighfar';

  @override
  String get tasbeeh => 'Tasbeeh';

  @override
  String get browseAllFormulas => 'Browse All Formulas';

  @override
  String get resetCycleCounter => 'Reset Cycle Counter';

  @override
  String get resetCycleCounterTitle => 'Reset cycle counter?';

  @override
  String get resetCycleCounterConfirm =>
      'The current cycle count will be reset to zero while preserving your total saved count.';

  @override
  String get resetCycleAction => 'Reset Cycle';

  @override
  String get tapAnywhereToCount => 'Tap anywhere to count';

  @override
  String get freeCount => 'Free count';

  @override
  String get countSettings => 'Count settings';

  @override
  String get freeCountOpen => 'Free count (open)';

  @override
  String get autoAdvanceUponCompletion => 'Auto-advance upon completion';

  @override
  String get lifetimeTotalCount => 'Total Lifetime Count';

  @override
  String get copyDhikrTooltip => 'Copy dhikr';

  @override
  String get dhikrCopied => 'Dhikr copied to clipboard successfully.';

  @override
  String get tasbeehAndIstighfarFormulas => 'Tasbeeh & Istighfar Formulas';

  @override
  String get searchDhikrHint => 'Search in dhikr texts...';

  @override
  String get noMatchingFormulas => 'No matching formulas found';

  @override
  String get swipeOrTapToChange => 'Swipe horizontally or tap to cycle';

  @override
  String get nextDhikr => 'Next Dhikr';

  @override
  String get previousDhikr => 'Previous Dhikr';

  @override
  String get autoCount => 'Auto Count';

  @override
  String get stopAutoCount => 'Pause';

  @override
  String get decreasePace => 'Faster pace';

  @override
  String get increasePace => 'Slower pace';

  @override
  String get booksSectionEmpty => 'Books & booklets section is currently empty';

  @override
  String get booksSectionEmptyDescription =>
      'No sections or books have been added yet.';

  @override
  String pageNumber(String page) {
    return 'Page $page';
  }

  @override
  String juzNumber(String juz) {
    return 'Juz $juz';
  }

  @override
  String hizbNumber(String hizb) {
    return 'Hizb $hizb';
  }

  @override
  String pagesTouched(String n) {
    return 'Pages you have touched: $n of 604';
  }

  @override
  String daysOfTotal(String a, String b) {
    return '$a / $b days';
  }

  @override
  String dayN(String n) {
    return 'Day $n';
  }

  @override
  String versesMemorized(String n) {
    return 'Verses memorized: $n';
  }

  @override
  String reviewToday(String n) {
    return 'Review today ($n)';
  }

  @override
  String versesOfTotal(String a, String b) {
    return '$a / $b';
  }

  @override
  String sessionSummary(String a, String b) {
    return 'You mastered $a of $b verses. The rest will come back tomorrow.';
  }

  @override
  String fromMyPosition(String page) {
    return 'From my place (p. $page)';
  }

  @override
  String reachedPage(String page) {
    return 'Read through page $page';
  }

  @override
  String startsAtPage(String page) {
    return 'Starts at page $page';
  }

  @override
  String portionReminderTitle(String pages) {
    return 'Khatma portion: $pages pages';
  }

  @override
  String chapterN(String n) {
    return 'Chapter $n';
  }

  @override
  String daysCount(int count, String d) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$d days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String pagesPerDayHint(String n) {
    return 'Daily portion: $n pages';
  }

  @override
  String completedKhatmas(String n) {
    return 'Khatmas completed: $n';
  }

  @override
  String khatmaInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Khatma in $_temp0';
  }

  @override
  String dayOfPlan(String d, String total) {
    return 'Day $d of $total';
  }

  @override
  String pagesOfTarget(String a, String b) {
    return '$a / $b pages';
  }

  @override
  String continueFromPage(String p) {
    return 'Continue from page $p';
  }

  @override
  String ayahCount(String count) {
    return '$count Verses';
  }

  @override
  String versesCount(String count) {
    return '$count Verses';
  }

  @override
  String duasCountBadge(String count) {
    return '$count Duas';
  }

  @override
  String adhkarCountBadge(String count) {
    return '$count Adhkar';
  }

  @override
  String readingPosition(String surahName, String page) {
    return 'Surah $surahName · Page $page';
  }

  @override
  String ayahReference(String surahName, String ayahNumber) {
    return 'Surah $surahName · Verse $ayahNumber';
  }

  @override
  String surahTitle(String surahName) {
    return 'Surah $surahName';
  }

  @override
  String ayahTitle(String ayahNumber) {
    return 'Verse $ayahNumber';
  }

  @override
  String pageAbbr(String page) {
    return 'p. $page';
  }

  @override
  String juzAbbr(String juz) {
    return 'Juz $juz';
  }

  @override
  String ayahsCount(String count) {
    return '$count verses';
  }

  @override
  String wordSearchResultsCount(String count) {
    return 'Results: $count words';
  }

  @override
  String surahAyahPageReference(
    String surahName,
    String ayahNumber,
    String page,
  ) {
    return 'Surah $surahName · Verse $ayahNumber · p. $page';
  }

  @override
  String linkedAyahsCount(String count) {
    return '$count linked verses';
  }

  @override
  String reminderScheduledSuccess(String mode) {
    return 'Reminder scheduled successfully ($mode)';
  }

  @override
  String errorSavingFile(String err) {
    return 'Error saving file: $err';
  }

  @override
  String dhikrIndex(String index) {
    return 'Dhikr $index';
  }

  @override
  String remainingCount(String count) {
    return '$count remaining';
  }

  @override
  String ahlulbaytDuasCountBadge(String count) {
    return '$count supplications';
  }

  @override
  String searchGeneralDuasHint(String title) {
    return 'Search in $title...';
  }

  @override
  String generalDuasCountBadge(String count) {
    return '$count supplications';
  }

  @override
  String duaIndex(String index) {
    return 'Dua $index';
  }

  @override
  String bookIndexPrefix(String title) {
    return 'Index: $title';
  }

  @override
  String pageOfTotal(String page, String total) {
    return 'Page $page of $total';
  }

  @override
  String sectionOfTotal(String section, String total) {
    return 'Section $section of $total';
  }

  @override
  String searchSectionHint(String name) {
    return 'Search contents and titles of $name...';
  }

  @override
  String fullSectionsCount(String count) {
    return '$count Full Sections';
  }

  @override
  String fileShareError(String error) {
    return 'Could not share or open file: $error';
  }

  @override
  String removeAyahFromLinkConfirm(String ayah, String surah) {
    return 'Do you want to remove Ayah $ayah of Surah $surah from this link?';
  }

  @override
  String targetCount(String target) {
    return 'Target: $target';
  }

  @override
  String countTimes(String count) {
    return '$count times';
  }

  @override
  String formulaXOfY(String current, String total) {
    return 'Formula $current of $total';
  }

  @override
  String allFormulasCount(String total) {
    return 'All formulas ($total)';
  }

  @override
  String targetReachedAuto(String target) {
    return 'MashaAllah! Target completed ($target). Auto-advanced to next dhikr.';
  }

  @override
  String targetReached(String target) {
    return 'MashaAllah! Target ($target) completed successfully.';
  }

  @override
  String smartPaceSeconds(String seconds) {
    return 'Pace ${seconds}s';
  }

  @override
  String portionLeftTitle(String pages) {
    return '$pages pages left in today’s portion';
  }

  @override
  String get portionLeftBody => 'Continue your khatma where you left off';

  @override
  String get adhkarSetCompleted =>
      'Adhkar complete — today counts toward your streak';

  @override
  String get mushafStyleTitle => 'Mushaf view';

  @override
  String get mushafStyleMadinah => 'Madinah Mushaf';

  @override
  String get mushafStyleText => 'Flowing text';

  @override
  String get mushafStyleAyahs => 'Ayah by ayah';

  @override
  String get widgetPortionDone => 'Today’s portion is done';

  @override
  String get widgetAyahTitle => 'An ayah to reflect on';

  @override
  String get themePickerTitle => 'Choose the app’s look';

  @override
  String get themePickerHint => 'You can change it any time in Settings';

  @override
  String get themePickerStart => 'Start';

  @override
  String get themeAuto => 'Auto';

  @override
  String get addVerseTitle => 'Add an ayah to the link';

  @override
  String get addVerseSearchHint => 'Search the text, or type: Al-Baqarah 255';

  @override
  String get addVerseFromSaved => 'From your saved ayahs';

  @override
  String get addVersePickBySurah => 'Pick by surah and number';

  @override
  String get addVerseSurah => 'Surah';

  @override
  String get addVerseAyah => 'Ayah';

  @override
  String get addVerseNote => 'Note (optional)';

  @override
  String get addVerseAlready => 'Already in this link';

  @override
  String get addVerseAction => 'Add to link';

  @override
  String get addVerseChange => 'Change';

  @override
  String get addVerseNoResults => 'No results';

  @override
  String get addVerseSearchSurah => 'Search surah name or number';

  @override
  String get mushafStyleMadinahHint =>
      'Pages identical to the printed Mushaf; lines wrap when enlarged.';

  @override
  String get mushafStyleTextHint => 'Flowing text in the font you choose.';

  @override
  String get mushafStyleAyahsHint =>
      'Each ayah starts on a new line, in the font you choose.';

  @override
  String get khatmaStartNow => 'Start now';

  @override
  String get askNameTitle => 'What’s your name?';

  @override
  String get askNameHint => 'We use it in your reminders and notifications.';

  @override
  String get askNameField => 'Your name';

  @override
  String get skipStep => 'Skip';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameNotSet => 'Not set';

  @override
  String get reminderQuranBody =>
      'It’s time to recite and reflect on the Quran';

  @override
  String get reminderAdhkarBody =>
      'It’s time for your adhkar; remind your heart of Allah';

  @override
  String get myReflections => 'My reflections';

  @override
  String get reflectionsAll => 'All';

  @override
  String get reflectionsCommitments => 'Commitments';

  @override
  String get noReflectionsHint =>
      'Tap an ayah in the Mushaf and choose “Tadbeer pause”.';

  @override
  String get noCommitmentsYet =>
      'What you write for “What action does this ayah call you to?” shows here.';

  @override
  String get commitmentDid => 'I did it';

  @override
  String get commitmentNotYet => 'Not yet';

  @override
  String get commitmentPending => 'Pending';

  @override
  String commitmentSaidAt(String reference) {
    return 'At $reference you said:';
  }

  @override
  String get commitmentQuestion => 'Did you do it?';

  @override
  String get saveToPhotos => 'Save to Photos';

  @override
  String get cardSaved => 'Card saved to Photos';

  @override
  String get cardSaveFailed => 'Couldn\'t save the card';

  @override
  String get cardSaveDenied =>
      'Allow Tadbeer to add photos in your device settings';

  @override
  String get continueReflection => 'Continue your reflection';

  @override
  String get markAyah => 'Bookmark';

  @override
  String get unmarkAyah => 'Remove bookmark';

  @override
  String get chooseSurah => 'Choose a surah';

  @override
  String get searchSurahHint => 'Search by surah name or number';

  @override
  String get enlargeText => 'Text size';

  @override
  String get textSmaller => 'Smaller text';

  @override
  String get textLarger => 'Larger text';

  @override
  String get defaultTextSize => 'Default size';

  @override
  String reflectionsCount(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown reflections',
      one: '1 reflection',
    );
    return '$_temp0';
  }

  @override
  String streakAtRiskTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep your streak: $n days in a row',
      one: 'Keep your streak: 1 day so far',
    );
    return '$_temp0';
  }

  @override
  String get streakAtRiskBody => 'One page or one reflection keeps it going';

  @override
  String get streakReminder => 'Remind me before my streak breaks';

  @override
  String get streakReminderOff =>
      'An evening reminder if you have not read that day';

  @override
  String streakReminderAt(String time) {
    return 'Every evening at $time if you have not read yet';
  }

  @override
  String get streakReminderPrompt =>
      'When should we remind you if you have not read?';

  @override
  String get qibla => 'Qibla direction';

  @override
  String get qiblaUpdateLocation => 'Update my location';

  @override
  String get qiblaLocating => 'Finding your location…';

  @override
  String get qiblaFacing => 'You are facing the Qibla';

  @override
  String qiblaTurnRight(String deg) {
    return 'Turn right $deg°';
  }

  @override
  String qiblaTurnLeft(String deg) {
    return 'Turn left $deg°';
  }

  @override
  String get qiblaFromNorth => 'from north';

  @override
  String get qiblaKmToMakkah => 'km to Makkah';

  @override
  String get qiblaFromHere => 'From your current location';

  @override
  String get qiblaFromLastLocation => 'From your last known location';

  @override
  String get qiblaNoCompass =>
      'Your device has no compass: point its top north; the Qibla is at the Kaaba mark';

  @override
  String get qiblaCalibrate =>
      'If the direction looks off, move the phone in a figure 8 and keep away from metal';

  @override
  String get qiblaLocationOff =>
      'Location is off on your device. Turn it on to find the Qibla';

  @override
  String get qiblaTurnOnLocation => 'Turn on location';

  @override
  String get qiblaNeedsLocation =>
      'We need your approximate location to find the Qibla; it is never sent anywhere';

  @override
  String get qiblaAllowLocation => 'Allow location';

  @override
  String get qiblaOpenSettings => 'Open settings';

  @override
  String get qiblaLocationFailed =>
      'Could not find your location. Make sure it is on and try again';

  @override
  String get qiblaNorth => 'N';

  @override
  String get qiblaEast => 'E';

  @override
  String get qiblaSouth => 'S';

  @override
  String get qiblaWest => 'W';

  @override
  String get listen => 'Listen';

  @override
  String get audioSettings => 'Recitation settings';

  @override
  String get reciterLabel => 'Reciter';

  @override
  String get lowerQuality => 'Lower quality';

  @override
  String get repeatEachAyah => 'Repeat each ayah';

  @override
  String get pauseAfterAyah => 'Pause to reflect after each ayah';

  @override
  String get noPause => 'No pause';

  @override
  String secondsShort(String n) {
    return '${n}s';
  }

  @override
  String get audioFailed =>
      'Could not play the recitation. Check your internet connection';

  @override
  String audioPlayerMissing(String command) {
    return 'Recitation on Linux needs the mpv library. Install it, then reopen the app:\n$command';
  }

  @override
  String get nextAyah => 'Next ayah';

  @override
  String get previousAyah => 'Previous ayah';

  @override
  String get playAudio => 'Play';

  @override
  String get pauseAudio => 'Pause';

  @override
  String get stopAudio => 'Stop recitation';

  @override
  String get resting => 'Pausing to reflect…';

  @override
  String get audioSource =>
      'Recitations from Islamic Network (alquran.cloud); they need an internet connection';

  @override
  String get recitationDownloads => 'Recitation downloads';

  @override
  String get downloadForOffline => 'Download to listen offline';

  @override
  String get downloadedLabel => 'On your device';

  @override
  String get downloadFailed => 'Download failed, try again';

  @override
  String surahNotDownloaded(String surah) {
    return '$surah is not fully downloaded';
  }

  @override
  String get downloadSurahThenListen => 'Download surah, then listen';

  @override
  String get listenOnline => 'Listen online';

  @override
  String get hideDownload => 'Hide';

  @override
  String surahDownloadComplete(String surah) {
    return 'Finished downloading $surah';
  }

  @override
  String get downloadingRecitation => 'Downloading…';

  @override
  String get rememberMyChoice => 'Remember my choice';

  @override
  String get rememberMyChoiceHint =>
      'You can change it in the recitation settings';

  @override
  String get whenNotDownloaded => 'When a recitation is not downloaded';

  @override
  String get askEachTime => 'Ask every time';

  @override
  String get downloadSurah => 'Download surah';

  @override
  String get cancelDownload => 'Stop download';

  @override
  String get deleteDownload => 'Delete download';

  @override
  String get deleteAllDownloads => 'Delete all downloads';

  @override
  String deleteAllDownloadsConfirm(String name) {
    return 'Every downloaded surah by $name will be removed from your device.';
  }

  @override
  String downloadsSize(String size) {
    return 'On your device: $size MB';
  }

  @override
  String get downloadJuzAmma => 'Download Juz Amma';

  @override
  String get downloadsHint =>
      'Downloaded surahs play offline; the rest stream when you are connected.';

  @override
  String get mushaf => 'Mushaf';

  @override
  String get appColorTheme => 'App color';

  @override
  String get sourcesAndCreditsDetails =>
      '• Holy Quran Text: Tanzil Project (https://tanzil.net) authentic text in Uthmani script under Creative Commons Attribution 3.0 (CC BY 3.0 — modification strictly prohibited).\n• Open-Source Quranic Typography: Scheherazade New, Noto Naskh Arabic, Harmattan, Lateef, and Amiri Quran (AmiriQuran & Amiri) under SIL Open Font License 1.1.\n• Contemplation Books & Pamphlets Library: Lessons from the Guidance of the Holy Quran by Sayyed Hussein Badreddin al-Houthi (91 documented pamphlets).\n• Supplications, Adhkar & Tasbeeh: 91 Quranic duas arranged in Mushaf order, Hisn al-Muslim morning and evening adhkar, Tasbeeh & Istighfar sanctuary (49 authenticated formulas), and supplications from Ahlulbayt and the Noble Sunnah.\n• Application License: 100% free and open-source project licensed under the MIT License.\n• Local Privacy & Security: Your data stays on your device, with no account, servers, tracking, or ads. The internet is used only for recitation audio and update checks, and approximate location only for the Qibla; backups are encrypted with AES-256.\n• Madinah Mushaf font: Digital Khatt (Amine Anane and Tarteel) under SIL OFL 1.1, with its page text and line layout from the DigitalKhatt project (MIT).\n• Recitations: Islamic Network; rights remain with the reciters or their estates.\n• Twelve duas of Al-Sahifa Al-Sajjadiyya: Arabic Wikisource (CC BY-SA 4.0).\n• Full list of sources and licenses: https://github.com/Abdullah1x2x/Tadbeer/blob/main/THIRD_PARTY_NOTICES.md';

  @override
  String get unsavedChanges => 'Unsaved Changes';

  @override
  String get discardChangesConfirm =>
      'Do you want to discard your unsaved changes and leave?';

  @override
  String get discard => 'Discard';

  @override
  String get cannotSaveAnEmptyNote => 'Cannot save an empty note';

  @override
  String get editAyahReflection => 'Edit Ayah Reflection';

  @override
  String get unsaved => 'Unsaved';

  @override
  String get saved => 'Saved';

  @override
  String get reflectionTitleOptional => 'Reflection title (optional)...';

  @override
  String get instantSecureLocalSave => 'Instant & secure local save';

  @override
  String get bookmarkRemoved => 'Bookmark removed';

  @override
  String get undo => 'Undo';

  @override
  String get booksBooklets => 'Books & Booklets';

  @override
  String get searchEmptyHint =>
      'Type a word, surah name, or search by root (e.g. root:sbr)';

  @override
  String get sectionHasNoItems => 'No saved items in this section yet';

  @override
  String get systemTheme => 'System';

  @override
  String get lightThemeExplanation =>
      'Light Mode: Calm paper tones with navy and gold accents for comfortable daytime reading.';

  @override
  String get darkThemeExplanation =>
      'Dark Mode: Deep night-navy tones with gold accents, engineered to minimize eye fatigue during extended nighttime reading.';

  @override
  String get privacyOfflineTitle => 'Works Offline';

  @override
  String get privacyOfflineBody =>
      'Every feature runs on your device with no connection and no servers. The internet is used only to play or download recitations when you ask, and none of your data is sent with them.';

  @override
  String get privacyNoDataTitle => 'Zero Personal Data Collection';

  @override
  String get privacyNoDataBody =>
      'Tadbeer does not collect, record, transmit, or share any personal identity information, usage habits, or device identifiers.';

  @override
  String get privacyStorageTitle => 'Local Storage & AES-256 Encryption';

  @override
  String get privacyStorageBody =>
      'Your notes and reflections stay in SQLite storage on your device only, and are not uploaded to Google backups. Backups (.quranbackup) are encrypted with your password using AES-256-CBC and signed with HMAC-SHA256, so any change to them is detected.';

  @override
  String get privacyPermissionsTitle => 'Strictly Scoped Device Permissions';

  @override
  String get privacyPermissionsBody =>
      'Notifications are for the reading and adhkar reminders you set yourself, never for promotions. Approximate location is used only for the Qibla direction, computed on your device. Photo access saves ayah cards when you ask.';

  @override
  String get privacyNoAdsTitle => 'Zero Advertisements & Trackers';

  @override
  String get privacyNoAdsBody =>
      'The app is completely free from advertising SDKs, marketing trackers, and analytics frameworks.';

  @override
  String get privacyOpenSourceBody =>
      'Tadbeer is an open-source project licensed under MIT, fully accessible for public review and audit on GitHub.';

  @override
  String get createLinkWithVerseHint =>
      'Create a new link and add this verse directly';

  @override
  String get alreadyAdded => 'Already added';

  @override
  String get editAyahLink => 'Edit Ayah Link';

  @override
  String get titleRequired => 'Please enter a title';

  @override
  String get create => 'Create';

  @override
  String get reflectionNoteCard => 'Reflection Note Card';

  @override
  String get noteCopiedToClipboard => 'Note copied to clipboard';

  @override
  String get copyText => 'Copy Text';

  @override
  String get deleteNote => 'Delete Note';

  @override
  String get myNote => 'My note';

  @override
  String get reflectionNoteLabel => 'Reflection Note';

  @override
  String get remove => 'Remove';

  @override
  String get editNoteCard => 'Edit Note Card';

  @override
  String get titleOptional => 'Title (optional)';

  @override
  String get noteContentHint => 'Note content...';

  @override
  String get deleteNoteCard => 'Delete Note Card';

  @override
  String get deleteNoteCardConfirm =>
      'Are you sure you want to delete this note card?';

  @override
  String get addNoteCard => 'Add Note Card';

  @override
  String get addNoteCardHint =>
      'Record your reflection as an independent card in this link:';

  @override
  String get noteTitleOptional => 'Note title (optional)';

  @override
  String get noteCardAddedSuccessfully => 'Note card added successfully';

  @override
  String get linkNotFound => 'Link not found or has been deleted';

  @override
  String get addNoteShort => 'Add Note';

  @override
  String get searchQuranicSupplications => 'Search Quranic supplications...';

  @override
  String get clearedEmptyAnswersSuccessfully =>
      'Cleared empty answers successfully';

  @override
  String get tadbeerPauseSavedSuccessfully =>
      'Tadbeer pause saved successfully';

  @override
  String get reflectionAnswerHint => 'Write your thoughts here...';

  @override
  String get doneAndSave => 'Done & Save';

  @override
  String get saveAndFinish => 'Save reflections & finish';

  @override
  String get noMatchingBooks => 'No results match your search';

  @override
  String get booksSectionIsEmpty => 'This section is currently empty';

  @override
  String get noSearchResultsHint =>
      'Try searching with another word or choose a different category.';

  @override
  String get emptySectionHint =>
      'No pamphlets or books have been added to this section yet.';

  @override
  String get sectionsTitle => 'Sections';

  @override
  String get myVersesSection => 'My verses';

  @override
  String get toolsSection => 'Tools';

  @override
  String get appSection => 'App';

  @override
  String systemThemeLabel(String mode) {
    return 'System ($mode)';
  }

  @override
  String systemThemeExplanation(String mode) {
    return 'System Mode: Automatically synchronizes with your device settings (Currently active: $mode).';
  }

  @override
  String exportNoteFailed(String error) {
    return 'Failed to export note: $error';
  }

  @override
  String noteWordCharCount(String words, String chars) {
    return '$words words · $chars chars';
  }

  @override
  String searchInSection(String section) {
    return 'Search in $section...';
  }

  @override
  String verseAddedToLink(String title) {
    return 'Verse added to link \"$title\"';
  }

  @override
  String reflectionNotesCount(String count) {
    return 'Reflection Notes ($count)';
  }

  @override
  String connectedVersesCount(String count) {
    return 'Connected Verses ($count)';
  }

  @override
  String deleteLinkConfirm(String title) {
    return 'Are you sure you want to delete the link \"$title\"?';
  }

  @override
  String linkDeleted(String title) {
    return 'Link \"$title\" deleted';
  }

  @override
  String itemCopied(String title) {
    return '$title copied to clipboard';
  }

  @override
  String duaAlert(String text) {
    return 'Note: $text';
  }

  @override
  String questionOfTotal(String number, String total) {
    return 'Question $number of $total';
  }

  @override
  String get permissionsTitle => 'App permissions';

  @override
  String get permissionsBody =>
      'Tadbeer needs notification and alarm permissions to remind you of your portion and adhkar on time, even when the app is closed. Nothing leaves your device.';

  @override
  String get permissionsAllow => 'Allow';

  @override
  String get permissionsLater => 'Later';

  @override
  String get continuousRecitation => 'Continuous recitation (tap for one ayah)';

  @override
  String get singleAyahRecitation => 'One ayah (tap to continue)';

  @override
  String get ayahFinished => 'Ayah finished';

  @override
  String get myReflectionsCardHint => 'Reflection pauses you wrote';

  @override
  String get notesCardHint => 'Your thoughts on the ayahs';

  @override
  String get memorizationCardHint => 'Memorize, review on time';

  @override
  String get searchCardHint => 'The Quran and all you saved';

  @override
  String get ayahLinksCardHint => 'Link ayahs by theme';

  @override
  String get guidedPathwaysCardHint => 'Day-by-day reflection journeys';

  @override
  String get booksAndBookletsCardHint => 'Booklets and books to read';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourStart => 'Begin your journey';

  @override
  String get tourGotIt => 'Got it';

  @override
  String get guideButton => 'About this section';

  @override
  String get tour1Title =>
      'A blessed Book, sent down so they may reflect on its verses';

  @override
  String get tour1Body =>
      'Long-press any ayah to reflect on it, memorize it, listen to it or link it to others.';

  @override
  String get tour2Title => 'From reading to reflection';

  @override
  String get tour2Body =>
      'Four questions for each ayah open its meaning, and links gather ayahs around one theme.';

  @override
  String get tour3Title => 'Listen to great reciters';

  @override
  String get tour3Body =>
      'Play on through the surah or stop at one ayah, and download recitations to listen offline.';

  @override
  String get tour4Title => 'Your daily portion goes with you';

  @override
  String get tour4Body =>
      'A khatma plan, a daily streak, tasbeeh, and a widget that puts an ayah on your home screen.';

  @override
  String get tour5Title => 'Your companion on your Quran journey';

  @override
  String get tour5Body =>
      'Everything you need for reading, reflection and remembrance in one place, and it works offline.';

  @override
  String get tourSampleAnswer => 'That Allah is with me in every state';

  @override
  String get tourSampleAnswer2 =>
      'With hardship comes ease, so I won’t despair';

  @override
  String get tourSampleAnswer3 => 'Remembering Allah calms my heart';

  @override
  String get tourCreateLink => 'New link';

  @override
  String get tourSampleLink => 'Doors of provision';

  @override
  String get tourLinkNote1 => 'First door: mindfulness of God';

  @override
  String get tourLinkNote2 => 'Second door: seeking forgiveness';

  @override
  String get tourLinkNote3 => 'Third door: gratitude';

  @override
  String get tourSamplePatienceLink => 'Glad tidings of patience';

  @override
  String get tourPatienceNote1 => 'God\'s company and support for the patient';

  @override
  String get tourPatienceNote2 => 'The reward of the patient is beyond measure';

  @override
  String get tourSamplePathway => 'The path of patience';

  @override
  String get tourSamplePathwayHint =>
      'Seven days, an ayah and a question each day';

  @override
  String get tourDayOne => 'Day one';

  @override
  String get tourSampleQuestion => 'When did you last lean on patience?';

  @override
  String get tourSampleReciter => 'Mahmoud Khalil Al-Husary';

  @override
  String get tourStreak => 'day streak';

  @override
  String get guideQiblaTitle => 'Qibla direction';

  @override
  String get guideQiblaBody =>
      'Set your location once, then hold the phone flat and turn it until the arrow points to the Kaaba.';

  @override
  String get walkAyahTitle => 'An ayah to reflect on';

  @override
  String get walkAyahBody =>
      'Fresh ayahs every day. Swipe between them and tap Reflect to write your pause.';

  @override
  String get walkQuranTitle => 'Your Mushaf and journey';

  @override
  String get walkQuranBody =>
      'Continue from where you stopped, start a khatma here and watch your progress.';

  @override
  String get walkSearchTitle => 'Search everything';

  @override
  String get walkSearchBody =>
      'Type a word to find ayahs, your notes and your reflections in one place.';

  @override
  String get walkTabsTitle => 'Move between sections';

  @override
  String get walkTabsBody =>
      'Home, Mushaf, istighfar and duas are one tap away from anywhere.';

  @override
  String get walkMoreTitle => 'More';

  @override
  String get walkMoreBody =>
      'Ayah links, reflection pathways, memorization, books and every other section live here.';

  @override
  String get walkTipTitle => 'One last tip';

  @override
  String get walkTipBody =>
      'Not sure what a button does? Long-press it to see its description.';

  @override
  String get walkReplay => 'Home screen guide';

  @override
  String get walkReplayHint => 'See the main home screen features again';

  @override
  String get fileSavedToDevice => 'Saved to your device';

  @override
  String get sleepAdhkar => 'Before sleep';

  @override
  String get wakingAdhkar => 'On waking';

  @override
  String get afterPrayerAdhkar => 'After prayer';

  @override
  String get mosqueAdhkar => 'At the mosque';

  @override
  String get tourReplay => 'App tour';

  @override
  String get tourReplayHint => 'Watch the introduction again';

  @override
  String get guideReflections1Title => 'Start from the ayah';

  @override
  String get guideReflections1Body =>
      'Long-press any ayah in the Mushaf, then choose “Reflection pause” in the middle of the menu.';

  @override
  String get guideReflections2Title => 'Four questions that open the meaning';

  @override
  String get guideReflections2Body =>
      'Answer what comes to you, even a word: what stopped you, what the ayah tells you, what it stirred in you, and what you will do with it today.';

  @override
  String get guideReflections3Title => 'Your pauses live here';

  @override
  String get guideReflections3Body =>
      'Every pause is kept in “My reflections”, and a lotus marks the ayah number in the Mushaf so you can return to it.';

  @override
  String get guideLinks1Title => 'A theme that gathers ayahs';

  @override
  String get guideLinks1Body =>
      'Create a link named after a theme you want to reflect on, like the doors of provision, patience or mercy.';

  @override
  String get guideLinks2Title => 'Ayahs joined by one meaning';

  @override
  String get guideLinks2Body =>
      'Add the verses of the theme, and write what you understood beside each one.';

  @override
  String get guideLinks3Title => 'See the whole picture';

  @override
  String get guideLinks3Body =>
      'View the link as a network to see how the ayahs complete each other, or as a list to read in order.';

  @override
  String get guidePathways1Title => 'A reflection journey, day by day';

  @override
  String get guidePathways1Body =>
      'Choose a pathway on a theme; each day brings one small step.';

  @override
  String get guidePathways2Title => 'Today’s ayah and its question';

  @override
  String get guidePathways2Body =>
      'Read the ayah slowly, then answer today’s question with what comes to you.';

  @override
  String get guidePathways3Title => 'Step after step';

  @override
  String get guidePathways3Body =>
      'Each day you finish lights up the next, and the app keeps your place so you can continue whenever you return.';

  @override
  String get guideMushafTitle => 'The Mushaf';

  @override
  String get guideMushafBody =>
      'Swipe to turn pages and long-press an ayah for its menu. Your marks for memorization, notes and reflections appear above the ayah number.';

  @override
  String get guideMemorizationTitle => 'Memorization and review';

  @override
  String get guideMemorizationBody =>
      'Add the ayahs you memorize and review what is due each day. What you master comes back less often; what you forget returns soon.';

  @override
  String get guideNotesTitle => 'Notes';

  @override
  String get guideNotesBody =>
      'Write a thought on an ayah or a general one, and export it as PDF or gather it into a reflection journal.';

  @override
  String get guideSearchTitle => 'Search';

  @override
  String get guideSearchBody =>
      'Search the Quran and everything you saved across 11 sections at once.';

  @override
  String get guideBooksTitle => 'Books and booklets';

  @override
  String get guideBooksBody =>
      'Read booklets and books inside the app, and pick up where you left off.';

  @override
  String get guideDuasTitle => 'Supplications';

  @override
  String get guideDuasBody =>
      'Duas from the Quran, the Sunnah and the Ahlulbayt, with daily adhkar and counters. Copy a dua or open it in the Mushaf.';

  @override
  String get guideTasbeehTitle => 'Tasbeeh and istighfar';

  @override
  String get guideTasbeehBody =>
      'Tap the circle to count and choose a target of 33 or 100. It can also count for you and move on to the next dhikr. Swipe outside the counting circle to switch tabs.';

  @override
  String get guideJourneyTitle => 'My journey and khatma';

  @override
  String get guideJourneyBody =>
      'Start and resume your khatma in My Journey. It keeps its own reading position. Searching switches to regular reading. Open Khatma settings to adjust your daily goal and prayer shares.';

  @override
  String get guideRemindersTitle => 'Notifications';

  @override
  String get guideRemindersBody =>
      'Enable a preset reminder or add your own notification. Use “Try reminder now” to send a test notification.';

  @override
  String get guideBackupTitle => 'Backup';

  @override
  String get guideBackupBody =>
      'Export a password-encrypted copy of your data and keep it off the phone, to restore it if you change devices.';

  @override
  String guideStep(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String widgetPortionLeft(String left, String portion) {
    return 'Today’s portion: $left of $portion pages left';
  }

  @override
  String get linksReordered => 'Rearranged automatically';

  @override
  String get pdfFileMissing => 'The PDF file is not on this device.';

  @override
  String get attachedFileMissing => 'The attached file is not on this device.';

  @override
  String pdfReadFailed(String error) {
    return 'Could not read the PDF file: $error';
  }

  @override
  String fileReadFailed(String error) {
    return 'Could not read the file: $error';
  }

  @override
  String pdfShowFailed(String error) {
    return 'Could not display the file: $error';
  }

  @override
  String pdfPageFailed(String page, String error) {
    return 'Could not load page $page: $error';
  }

  @override
  String booksCountLabel(String count) {
    return '$count books/booklets';
  }

  @override
  String get mushafMenu => 'Menu';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get enterPageRange => 'Enter a page number from 1 to 604';

  @override
  String get doneLabel => 'Done';

  @override
  String get hideBar => 'Hide the bar';

  @override
  String wordsCount(String count) {
    return '$count words';
  }

  @override
  String get closePanel => 'Close the panel';

  @override
  String get stopAlarm => 'Stop alarm';

  @override
  String get testAlarmTitle => 'Test alarm — Tadbeer';

  @override
  String get testNoticeTitle => 'Test notification — Tadbeer';

  @override
  String get testAlarmBody =>
      'This alarm keeps ringing. Press Stop alarm or Open Mushaf.';

  @override
  String get testNoticeBody => 'Notifications are working in Tadbeer.';

  @override
  String get reminderDefaultTitle => 'Quran reading';

  @override
  String get scrollDown => 'Scroll down';

  @override
  String pageAbbrOfTotal(String page, String total) {
    return 'p. $page of $total';
  }

  @override
  String get tourTodayPortion => 'Today\'s portion';

  @override
  String get tourPagesToday => '4 of 5 pages';

  @override
  String get tourSampleNote => 'Mindfulness opens doors I cannot see';

  @override
  String get tourRemembered => 'Remembered';

  @override
  String get tourForgot => 'Forgot';

  @override
  String get tourNextReview => 'Review in 3 days';

  @override
  String get tourBookSample => 'Guidance of the Quran';

  @override
  String get dhikrSubhanAllah => 'Subhan Allah';

  @override
  String get tourDuaQuran => 'Quran';

  @override
  String get tourDuaSunnah => 'Sunnah';

  @override
  String get tourDuaAdhkar => 'Adhkar';

  @override
  String get startupFailed =>
      'The app could not open. Restart it, and if this repeats, send us the error below.';

  @override
  String get restoreWrongPassword =>
      'The password is wrong, or the file is damaged.';

  @override
  String get restoreNewerVersion =>
      'This backup is from a newer version of the app. Update the app and try again.';

  @override
  String get snoozeAction => 'In 10 minutes';

  @override
  String get markReadAction => 'I read';

  @override
  String get notificationsOffNotice =>
      'Notifications are off, so reminders won’t reach you.';

  @override
  String get exactAlarmsOffNotice =>
      'Exact alarms aren’t allowed, so reminders may arrive late.';

  @override
  String get enablePermission => 'Enable';

  @override
  String get batteryHintNotice =>
      'Your phone may stop reminders to save battery. In the app settings, set battery to “Unrestricted”.';

  @override
  String get openSettings => 'Settings';

  @override
  String get digitalKhattAttribution =>
      'Digital Khatt font by DigitalKhatt and Tarteel, under the SIL OFL 1.1.';

  @override
  String get cardColor => 'Card color';

  @override
  String get cardColorDefault => 'Default';

  @override
  String get cardColorDark => 'Dark';

  @override
  String cardColorHighlight(String n) {
    return 'Highlight $n';
  }

  @override
  String get threadModeOn => 'Draw a thread between two cards';

  @override
  String get threadModeOff => 'Stop drawing threads';

  @override
  String get threadPickFirst => 'Pick the first card';

  @override
  String get threadPickSecond =>
      'Pick the second card, or a joined pair to cut its thread';

  @override
  String get hideHubLines => 'Hide automatic lines';

  @override
  String get showHubLines => 'Show automatic lines';

  @override
  String get hideThreads => 'Hide manual threads';

  @override
  String get showThreads => 'Show manual threads';

  @override
  String get downloadingUpdate => 'Downloading update...';

  @override
  String get viewAction => 'View';

  @override
  String get updateDownloadedReadyToInstall =>
      'Update downloaded! Ready to install';

  @override
  String get installAction => 'Install';

  @override
  String get repeatAndPlaybackOptions => 'Repeat and playback options';

  @override
  String get modeContinuous => 'Mode: Continuous';

  @override
  String get modeSingleAyah => 'Mode: Single Ayah';

  @override
  String get switchToSingleMode => '(Switch)';

  @override
  String get switchToContinuousMode => '(Switch)';

  @override
  String get noRepeat1x => 'No repeat (1x)';

  @override
  String get addAsSeparateCards => 'Add as separate cards';

  @override
  String get addToLinkAgain => 'Add to Link Again';

  @override
  String get rangeFromLabel => 'From:';

  @override
  String get rangeToLabel => 'To:';

  @override
  String get deselect => 'Deselect';

  @override
  String get moveUp => 'Move Up';

  @override
  String get moveDown => 'Move Down';

  @override
  String get duplicateVerseCard => 'Duplicate Verse Card';

  @override
  String get verseCardDuplicated => 'Verse card duplicated';

  @override
  String get duplicateCard => 'Duplicate Card';

  @override
  String get cardDuplicated => 'Card duplicated';

  @override
  String get noteCardDuplicatedInLink => 'Note card duplicated in link';

  @override
  String get verseCardDuplicatedInLink => 'Verse card duplicated in link';

  @override
  String get duplicateVerseCardShort => 'Duplicate Card';

  @override
  String get linkReflectionNoteHint =>
      'Reflection note on verse / range (optional)...';

  @override
  String get feedbackSuggestions => 'Feedback & Suggestions';

  @override
  String get newDuplicatedNoteCreatedSuccessfully =>
      'New duplicated note created successfully';

  @override
  String get duplicateAsNewNote => 'Duplicate as New Note';

  @override
  String get noteDuplicatedSuccessfully => 'Note duplicated successfully';

  @override
  String get failedToDuplicateNote => 'Failed to duplicate note';

  @override
  String get duplicateNoteAction => 'Duplicate';

  @override
  String get locationUpdatedSuccessfully => 'Location updated successfully';

  @override
  String get aboutTadbeerSources => 'About Tadbeer & Sources';

  @override
  String get missionMethodologyCredits => 'Mission, methodology & credits';

  @override
  String get missionMethodologySources => 'Mission, methodology & sources';

  @override
  String get strictOfflinePrivacyZeroDataCollection =>
      'Strict offline privacy, zero data collection';

  @override
  String get updatesCommunity => 'Updates & Community';

  @override
  String get updateReadyToInstall => 'Update ready to install';

  @override
  String get checkForUpdates => 'Check for Updates';

  @override
  String get autoCheckOnLaunch => 'Auto check on launch';

  @override
  String get notifyOnNewVersion => 'Notify when a new version is available';

  @override
  String get telegramChannel => 'Telegram';

  @override
  String get sendFeedback => 'Send Feedback';

  @override
  String get newUpdateAvailable => 'New Update Available';

  @override
  String get whatsNewInRelease => 'What\'s new in this release:';

  @override
  String get generalPerformanceAndUiImprovements =>
      'General performance and UI improvements.';

  @override
  String get downloadingAndPreparingInstall =>
      'Downloading and preparing install...';

  @override
  String get cancelUpdateDownload => 'Cancel';

  @override
  String get downloadCompleteTapInstall =>
      'Download complete! Tap Install to update.';

  @override
  String get installUpdateNow => 'Install Update Now';

  @override
  String get reDownload => 'Re-download';

  @override
  String get autoDownloadFailed =>
      'Auto-download failed. You can retry or download via Telegram.';

  @override
  String get retryDownload => 'Retry Download';

  @override
  String get telegramLabel => 'Telegram';

  @override
  String get downloadInstallUpdate => 'Download & Install Update';

  @override
  String get downloadViaOfficialTelegram => 'Download via Official Telegram';

  @override
  String get checkingForUpdates => 'Checking for updates...';

  @override
  String get updateCheckFailed =>
      'Failed to check for updates. Please check your internet connection.';

  @override
  String appVersionTagline(String version) {
    return 'Version $version · Free, ad-free, works offline';
  }

  @override
  String downloadingUpdatePercent(Object percent) {
    return 'Downloading update ($percent%)';
  }

  @override
  String ayahRangeReference(String surahName, String fromAyah, String toAyah) {
    return '$surahName [Ayahs $fromAyah - $toAyah]';
  }

  @override
  String mergeVersesInOneCard(Object count) {
    return 'Merge ($count) verses in one card';
  }

  @override
  String addSelectedVerses(Object count) {
    return 'Add ($count) selected verses';
  }

  @override
  String includePreviousAyah(String ayah) {
    return 'Include previous ayah ($ayah)';
  }

  @override
  String includePreviousAyahShort(String ayah) {
    return 'Include previous ($ayah)';
  }

  @override
  String includeNextAyah(String ayah) {
    return 'Include next ayah ($ayah)';
  }

  @override
  String includeNextAyahShort(String ayah) {
    return 'Include next ($ayah)';
  }

  @override
  String excludeAyah(String ayah) {
    return 'Exclude ($ayah)';
  }

  @override
  String selectPreviousAyahOnly(String ayah) {
    return 'Select previous ayah only ($ayah)';
  }

  @override
  String multiSelectedCount(Object count) {
    return 'Selected ($count)';
  }

  @override
  String addToExistingLinkCount(Object count) {
    return 'Add to existing link ($count):';
  }

  @override
  String repeatAyahTimes(String times) {
    return 'Repeat ayah ×$times times';
  }

  @override
  String usingLatestVersion(String version) {
    return 'You are using the latest version of Tadbeer (v$version)';
  }

  @override
  String linkedVersesCount(String count) {
    return '$count linked verses';
  }

  @override
  String duaVersesLabel(String ayahs) {
    return 'Verses $ayahs';
  }

  @override
  String duaVerseLabel(String ayah) {
    return 'Verse $ayah';
  }

  @override
  String get copyLabel => 'copy';

  @override
  String searchRootSection(String section, String root) {
    return '$section (root: $root)';
  }

  @override
  String rootLabel(String root) {
    return 'Root: $root';
  }

  @override
  String noteAyahTitle(String surahName, String ayahNumber) {
    return 'Reflection · Surah $surahName · Verse $ayahNumber';
  }

  @override
  String get tadbeerPauseRecorded => 'Recorded reflection pause';

  @override
  String tadbeerPauseReference(String surahName, String ayahNumber) {
    return 'Tadbeer pause: Surah $surahName · Verse $ayahNumber';
  }

  @override
  String duaTitleReference(String title, String surahName, String ayahs) {
    return '$title · Surah $surahName ($ayahs)';
  }

  @override
  String duaFromSurah(String surahName, String ayahs) {
    return 'Supplication from Surah $surahName · Verse $ayahs';
  }

  @override
  String get daily => 'Daily';

  @override
  String reminderTimeAt(String time) {
    return 'Reminder time: $time';
  }

  @override
  String bookAuthor(String author) {
    return 'Author: $author';
  }

  @override
  String get pdfBooklet => 'PDF booklet';

  @override
  String get textBook => 'Text book';

  @override
  String get highlightRemoved => 'Highlight removed';

  @override
  String get addToHifz => 'Add to Hifz';

  @override
  String get inHifzProgress => 'Learning';

  @override
  String versesInProgress(String n) {
    return 'Learning: $n';
  }

  @override
  String inProgressShort(String n) {
    return '$n learning';
  }

  @override
  String get surahAllVerses => 'All verses in surah';

  @override
  String surahTrackedVerses(String n) {
    return 'Tracked verses ($n)';
  }

  @override
  String surahDueVerses(String n) {
    return 'Due today in surah ($n)';
  }

  @override
  String get customAyahRange => 'Custom verse range';

  @override
  String get startSession => 'Start session';

  @override
  String continueFromAyah(String n) {
    return 'Continue from verse $n';
  }

  @override
  String get revealNextWord => 'Hint word';

  @override
  String get removeFromHifz => 'Remove from Hifz';

  @override
  String sessionSummaryAllMastered(String n) {
    return 'You mastered all $n verses! Well done.';
  }

  @override
  String moreWordsCount(String n) {
    return '+$n more words';
  }

  @override
  String get restartPathway => 'Restart pathway';

  @override
  String get inProgressFilter => 'In progress';

  @override
  String get completedFilter => 'Completed';

  @override
  String get myReflectionLabel => 'My reflection';
}
