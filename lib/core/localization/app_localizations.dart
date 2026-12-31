import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  english('en', 'English', 'English', 'EN'),
  tamil('ta', 'Tamil', 'தமிழ்', 'TA');

  const AppLanguage(this.code, this.englishName, this.nativeName, this.shortLabel);

  final String code;
  final String englishName;
  final String nativeName;
  final String shortLabel;

  static AppLanguage fromCode(String? code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code || lang.englishName == code) return lang;
    }
    return AppLanguage.english;
  }
}

class LocalizationService extends ChangeNotifier {
  static const String _storageKey = 'visit_notes_language_v1';

  AppLanguage _language = AppLanguage.english;
  bool _isLoaded = false;

  AppLanguage get language => _language;
  bool get isTamil => _language == AppLanguage.tamil;
  bool get isLoaded => _isLoaded;
  AppStrings get strings => AppStrings(_language);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      if (saved != null && saved.isNotEmpty) {
        _language = AppLanguage.fromCode(saved);
      }
    } catch (_) {
      // Keep default English if local storage is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> setLanguage(AppLanguage next) async {
    if (_language == next) return;
    _language = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, next.code);
    } catch (_) {
      // Ignore storage error in restricted environments.
    }
  }

  Future<void> toggleLanguage() => setLanguage(
        _language == AppLanguage.english
            ? AppLanguage.tamil
            : AppLanguage.english,
      );
}

class LanguageScope extends InheritedNotifier<LocalizationService> {
  const LanguageScope({
    super.key,
    required LocalizationService service,
    required super.child,
  }) : super(notifier: service);

  static LocalizationService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LanguageScope>();
    assert(scope != null, 'No LanguageScope found in context.');
    return scope!.notifier!;
  }

  static LocalizationService? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LanguageScope>()
        ?.notifier;
  }
}

extension LocalizationContext on BuildContext {
  LocalizationService get lang => LanguageScope.of(this);
  AppStrings get l10n => LanguageScope.of(this).strings;
}

class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;
  bool get isTamil => language == AppLanguage.tamil;

  String _t(String en, String ta) => isTamil ? ta : en;

  // ── Common Actions ──
  String get save => _t('Save', 'சேமி');
  String get cancel => _t('Cancel', 'ரத்து');
  String get delete => _t('Delete', 'நீக்கு');
  String get edit => _t('Edit', 'திருத்து');
  String get reset => _t('Reset', 'மீட்டமை');
  String get clear => _t('Clear', 'அழி');
  String get clearAll => _t('Clear all', 'அனைத்தையும் அழி');
  String get clearFilters => _t('Clear Filters', 'வடிகட்டிகளை அழி');
  String get showAll => _t('Show All', 'அனைத்தையும் காட்டு');
  String get viewAll => _t('View all', 'அனைத்தையும் பார்');
  String get undo => _t('Undo', 'மீளமை');
  String get copy => _t('Copy', 'நகலெடு');
  String get all => _t('All', 'அனைத்தும்');
  String get next => _t('Next', 'அடுத்து');
  String get previous => _t('Previous', 'முந்தையது');
  String get completed => _t('Completed', 'முடிந்தது');
  String get pending => _t('Pending', 'நிலுவை');
  String get followUp => _t('Follow-up', 'தொடர் பணி');
  String get reopen => _t('Reopen', 'மீண்டும் திற');
  String get complete => _t('Complete', 'முடிக்க');
  String get applyFilters => _t('Apply Filters', 'வடிகட்டிகளைப் பயன்படுத்து');
  String get startNote => _t('Start Note', 'குறிப்பைத் தொடங்கு');
  String get startVisitNote =>
      _t('Start Visit Note', 'பயணக் குறிப்பைத் தொடங்கு');

  // ── Navigation Bar & FAB ──
  String get navHome => _t('Home', 'முகப்பு');
  String get navNotes => _t('Notes', 'குறிப்புகள்');
  String get navSchedule => _t('Schedule', 'அட்டவணை');
  String get navSettings => _t('Settings', 'அமைப்புகள்');
  String get newNote => _t('New Note', 'புதிய குறிப்பு');
  String get newVisit => _t('New Visit', 'புதிய பயணம்');

  // ── Language Switcher ──
  String get appLanguage => _t('App Language', 'செயலி மொழி');
  String get languageSettings => _t('Language Settings', 'மொழி அமைப்புகள்');
  String get chooseLanguageSubtitle => _t(
        'Switch all menus, buttons, and screens between English & Tamil',
        'அனைத்து மெனுக்கள், பொத்தான்கள் & திரைகளை ஆங்கிலம்/தமிழில் மாற்றவும்',
      );
  String languageChanged(AppLanguage lang) => isTamil
      ? 'மொழி ${lang.nativeName} ஆக மாற்றப்பட்டது.'
      : 'Language switched to ${lang.englishName}.';

  // ── Category & Status Helpers ──
  String categoryName(String englishName) {
    if (!isTamil) return englishName;
    switch (englishName.toLowerCase()) {
      case 'aadhaar':
        return 'ஆதார்';
      case 'pan':
        return 'பான்';
      case 'certificates':
        return 'சான்றிதழ்கள்';
      case 'ration card':
        return 'ரேஷன் அட்டை';
      case 'passport':
        return 'பாஸ்போர்ட்';
      case 'education':
        return 'கல்வி';
      case 'employment':
        return 'வேலைவாய்ப்பு';
      case 'welfare schemes':
        return 'நலத் திட்டங்கள்';
      case 'client visit':
        return 'நேரடி பயணம்';
      case 'inspection':
        return 'ஆய்வு';
      case 'maintenance':
        return 'பராமரிப்பு';
      case 'review':
        return 'மதிப்பாய்வு';
      case 'follow-up':
        return 'தொடர் பணி';
      default:
        return englishName;
    }
  }

  String categorySubtitle(String categoryId, String fallback) {
    if (!isTamil) return fallback;
    switch (categoryId) {
      case 'aadhaar':
        return 'புதுப்பிப்பு, இணைப்பு, PVC';
      case 'pan':
        return 'விண்ணப்பம், திருத்தம்';
      case 'certificates':
        return 'பிறப்பு, வருமானம், சாதி';
      case 'ration_card':
        return 'குடும்ப ஸ்மார்ட் அட்டை';
      case 'passport':
        return 'புதியது, புதுப்பிப்பு, PCC';
      case 'education':
        return 'உதவித்தொகை, ஆவணங்கள்';
      case 'employment':
        return 'பதிவு, திறன், வேலை';
      case 'welfare':
        return 'ஓய்வூதியம், மருத்துவம்';
      default:
        return fallback;
    }
  }

  String statusLabel(String statusName) {
    switch (statusName) {
      case 'completed':
        return completed;
      case 'followUp':
        return followUp;
      default:
        return pending;
    }
  }

  String notificationTypeLabel(String typeName) {
    if (!isTamil) {
      switch (typeName) {
        case 'reminder':
          return 'Reminder';
        case 'update':
          return 'Update';
        case 'checklist':
          return 'Checklist';
        default:
          return 'Notice';
      }
    }
    switch (typeName) {
      case 'reminder':
        return 'நினைவூட்டல்';
      case 'update':
        return 'புதுப்பிப்பு';
      case 'checklist':
        return 'சரிபார்ப்பு';
      default:
        return 'அறிவிப்பு';
    }
  }

  String historyBucketLabel(String bucket) {
    if (!isTamil) return bucket;
    switch (bucket) {
      case 'Today':
        return 'இன்று';
      case 'Yesterday':
        return 'நேற்று';
      default:
        return 'முந்தையவை';
    }
  }

  // ── Home Screen ──
  String get homeSubtitle =>
      _t('Public Office Guide', 'அரசு அலுவலக வழிகாட்டி');
  String get homeBadge => _t(
        'SMART PUBLIC OFFICE ASSISTANT',
        'ஸ்மார்ட் அரசு அலுவலக உதவியாளர்',
      );
  String get homeWelcomeTitle => _t(
        'Welcome back!\nPlan your next office visit.',
        'நல்வரவு!\nஉங்கள் அடுத்த அலுவலகப் பயணத்தைத் திட்டமிடுங்கள்.',
      );
  String get homeWelcomeBody => _t(
        'Explore government services, check required documents, and log every visit note in one place.',
        'அரசு சேவைகளை ஆராய்ந்து, தேவையான ஆவணங்களை சரிபார்த்து, பயணக் குறிப்புகளை ஒரே இடத்தில் சேமிக்கவும்.',
      );
  String get statNotes => _t('Notes', 'குறிப்புகள்');
  String get statFollowUps => _t('Follow-ups', 'தொடர் பணி');
  String get statServices => _t('Services', 'சேவைகள்');
  String get homeSearchHint => _t(
        'Search government services or offices...',
        'அரசு சேவைகள் அல்லது அலுவலகங்களைத் தேடுக...',
      );
  String get serviceCategories => _t('Service Categories', 'சேவை பிரிவுகள்');
  String get serviceCategoriesSub => _t(
        'Tap any category to explore services & checklists',
        'சேவைகள் மற்றும் ஆவணங்களைப் பார்க்க பிரிவைத் தட்டவும்',
      );
  String get officesBannerTitle => _t(
        'Government Offices Directory',
        'அரசு அலுவலகங்கள் பட்டியல்',
      );
  String get officesBannerSub => _t(
        'Addresses, phone numbers, working hours & map directions',
        'முகவரிகள், தொலைபேசி எண்கள், வேலை நேரம் & வரைபட வழிகள்',
      );
  String get popularGovServices =>
      _t('Popular Government Services', 'பிரபல அரசு சேவைகள்');
  String get popularGovServicesSub => _t(
        'Tap any service to view required documents',
        'தேவையான ஆவணங்களைப் பார்க்க சேவையைத் தட்டவும்',
      );
  String get searchResults => _t('Search Results', 'தேடல் முடிவுகள்');
  String get clearSearch => _t('Clear search', 'தேடலை அழி');
  String get noMatchingServices =>
      _t('No matching services', 'பொருந்தும் சேவைகள் இல்லை');
  String get noMatchingServicesSub => _t(
        'Try another keyword or browse a category above.',
        'வேறு சொல்லைத் தேடவும் அல்லது மேலுள்ள பிரிவைப் பார்க்கவும்.',
      );
  String get recentVisitNotes =>
      _t('Recent Visit Notes', 'சமீபத்திய பயணக் குறிப்புகள்');
  String get noVisitNotesYet =>
      _t('No visit notes yet', 'பயணக் குறிப்புகள் இன்னும் இல்லை');
  String get noVisitNotesYetSub => _t(
        'Create your first visit note to start tracking updates.',
        'புதுப்பிப்புகளைக் கண்காணிக்க முதல் குறிப்பை உருவாக்கவும்.',
      );

  // ── Search Services Screen ──
  String get searchServicesTitle => _t('Search Services', 'சேவைகளைத் தேடுக');
  String get searchServicesHint => _t(
        'Search by service name, category, or office...',
        'சேவைப் பெயர், பிரிவு அல்லது அலுவலகம் மூலம் தேடுக...',
      );
  String get recentSearches => _t('Recent Searches', 'சமீபத்திய தேடல்கள்');
  String get searchSuggestions =>
      _t('Search Suggestions', 'தேடல் பரிந்துரைகள்');
  String get searchSuggestionsSub => _t(
        'Quickly jump to popular government services',
        'பிரபல அரசு சேவைகளுக்கு விரைவாகச் செல்லவும்',
      );
  String get allGovServices =>
      _t('All Government Services', 'அனைத்து அரசு சேவைகள்');
  String get filterAndSort => _t('Filter & Sort', 'வடிகட்டு & வரிசைப்படுத்து');
  String get estimatedVisitTime =>
      _t('Estimated Visit Time', 'மதிப்பிடப்பட்ட நேரம்');
  String get sortResultsBy => _t('Sort Results By', 'முடிவுகளை வரிசைப்படுத்து');
  String get popularOnly =>
      _t('Popular services only', 'பிரபல சேவைகள் மட்டும்');
  String get popularOnlySub => _t(
        'Show the most visited government desks',
        'அதிகம் பயன்படுத்தப்படும் அரசு சேவைகளைக் காட்டு',
      );
  String get trySearchingFor => _t('Try searching for:', 'இவற்றைத் தேடவும்:');
  String servicesFound(int count) => isTamil
      ? '$count சேவைகள் கண்டறியப்பட்டன'
      : '$count ${count == 1 ? 'service' : 'services'} found';

  // ── Service Detail, Guide & Checklist ──
  String get serviceDescription => _t('Service Description', 'சேவை விவரம்');
  String get eligibility => _t('Eligibility', 'தகுதி');
  String get requiredDocuments =>
      _t('Required Documents', 'தேவையான ஆவணங்கள்');
  String get applicationProcess =>
      _t('Application Process', 'விண்ணப்ப செயல்முறை');
  String get feesAndCharges => _t('Fees & Charges', 'கட்டணங்கள்');
  String get officialWebsite => _t('Official Website', 'அதிகாரப்பூர்வ இணையதளம்');
  String get officialGovPortal =>
      _t('Official Government Portal', 'அதிகாரப்பூர்வ அரசு தளம்');
  String get govOfficeDirections =>
      _t('Government Office & Directions', 'அரசு அலுவலகம் & வழிகள்');
  String get viewFullOfficeInfo => _t(
        'View Full Office Information',
        'முழு அலுவலகத் தகவலைப் பார்',
      );
  String get openDocumentChecklist =>
      _t('Open Document Checklist', 'ஆவண சரிபார்ப்பைத் திற');
  String get openStepGuide =>
      _t('Open Step-by-Step Guide', 'படிப்படியான வழிகாட்டியைத் திற');
  String get continueStepGuide =>
      _t('Continue Step-by-Step Guide', 'வழிகாட்டியைத் தொடர்க');
  String get applicationGuideTitle =>
      _t('Application Guide', 'விண்ணப்ப வழிகாட்டி');
  String get markStepCompleted =>
      _t('Mark Step Completed', 'படியை முடித்ததாகக் குறி');
  String get completedUndo =>
      _t('Completed — Tap to Undo', 'முடிந்தது — மாற்றத் தட்டவும்');
  String get allStepsCompleted =>
      _t('All steps completed!', 'அனைத்து படிகளும் முடிந்தன!');
  String get fullStepTimeline =>
      _t('Full Step Timeline', 'முழு படி காலவரிசை');
  String get documentChecklistTitle =>
      _t('Document Checklist', 'ஆவண சரிபார்ப்புப் பட்டியல்');
  String get markAll => _t('Mark all', 'அனைத்தும் குறி');
  String get remaining => _t('Remaining', 'மீதமுள்ளவை');
  String get collected => _t('Collected', 'சேகரிக்கப்பட்டவை');
  String get needed => _t('Needed', 'தேவை');
  String get saveProgress => _t('Save Progress', 'முன்னேற்றத்தைச் சேமி');
  String get saving => _t('Saving...', 'சேமிக்கிறது...');
  String get autoSaveHint => _t(
        'Progress saves automatically on this device',
        'முன்னேற்றம் இந்த சாதனத்தில் தானாகவே சேமிக்கப்படும்',
      );
  String get savedServicesTitle =>
      _t('Saved Services', 'சேமித்த சேவைகள்');
  String get noSavedServices =>
      _t('No saved services yet', 'சேமித்த சேவைகள் இன்னும் இல்லை');
  String get noSavedServicesSub => _t(
        'Tap the heart icon on any government service card to bookmark it here for quick access.',
        'விரைவான அணுகலுக்கு எந்த அரசு சேவையிலும் இதயக் குறியைத் தட்டவும்.',
      );
  String get browseServices => _t('Browse Services', 'சேவைகளைப் பார்');

  // ── Government Offices ──
  String get govOfficesTitle => _t('Government Offices', 'அரசு அலுவலகங்கள்');
  String get officeInfoTitle => _t('Office Information', 'அலுவலகத் தகவல்');
  String get officeAddress => _t('Office Address', 'அலுவலக முகவரி');
  String get contactInfo => _t('Contact Information', 'தொடர்பு விவரங்கள்');
  String get workingHours => _t('Working Hours', 'வேலை நேரம்');
  String get servicesAtOffice =>
      _t('Services at this Office', 'இந்த அலுவலகத்தில் உள்ள சேவைகள்');
  String get officeDetails => _t('Office Details', 'அலுவலக விவரங்கள்');
  String get directions => _t('Directions', 'வழிகள்');
  String get getDirections => _t('Get Directions', 'வழியைப் பெறு');
  String get copyPhone => _t('Copy Phone', 'எண்ணை நகலெடு');
  String get mapDirectionsTitle => _t('Map Directions', 'வரைபட வழிகள்');
  String get copyAddress => _t('Copy Address', 'முகவரியை நகலெடு');
  String get copyMapLink => _t('Copy Map Link', 'வரைபட இணைப்பை நகலெடு');
  String get searchOfficesHint => _t(
        'Search department, office, or address...',
        'துறை, அலுவலகம் அல்லது முகவரியைத் தேடுக...',
      );

  // ── Visit Notes ──
  String get visitNotesTitle => _t('Visit Notes', 'பயணக் குறிப்புகள்');
  String get newVisitNoteTitle => _t('New Visit Note', 'புதிய பயணக் குறிப்பு');
  String get editVisitNoteTitle =>
      _t('Edit Visit Note', 'பயணக் குறிப்பைத் திருத்து');
  String get visitDetailsTitle => _t('Visit Details', 'பயண விவரங்கள்');
  String get searchNotesHint => _t(
        'Search office, purpose, or documents...',
        'அலுவலகம், நோக்கம் அல்லது ஆவணங்களைத் தேடுக...',
      );
  String get noMatchingNotes =>
      _t('No matching notes', 'பொருந்தும் குறிப்புகள் இல்லை');
  String get createNote => _t('Create Note', 'குறிப்பை உருவாக்கு');
  String get saveVisitNote =>
      _t('Save Visit Note', 'பயணக் குறிப்பைச் சேமி');
  String get updateVisitNote =>
      _t('Update Visit Note', 'பயணக் குறிப்பைப் புதுப்பி');
  String get deleteVisitNote =>
      _t('Delete Visit Note', 'பயணக் குறிப்பை நீக்கு');
  String get editNote => _t('Edit Note', 'குறிப்பைத் திருத்து');
  String get markAsCompleted =>
      _t('Mark as Completed', 'முடிந்ததாகக் குறி');
  String get reopenVisitNote =>
      _t('Reopen Visit Note', 'குறிப்பை மீண்டும் திற');
  String get officeVisitDetails =>
      _t('Office Visit Details', 'அலுவலகப் பயண விவரங்கள்');
  String get visitDateAndStatus =>
      _t('Visit Date & Status', 'பயண தேதி & நிலை');
  String get officeVisitDate => _t('Office Visit Date', 'அலுவலகப் பயண தேதி');
  String get purposeOfVisit => _t('Purpose of Visit', 'பயண நோக்கம்');
  String get additionalNotes => _t('Additional Notes', 'கூடுதல் குறிப்புகள்');
  String get visitTitleLabel => _t('Visit Title', 'பயணத் தலைப்பு');
  String get deptOfficeLabel =>
      _t('Department / Office Name', 'துறை / அலுவலகப் பெயர்');
  String get officeCounterLabel =>
      _t('Office Address / Counter', 'அலுவலக முகவரி / கவுண்டர்');
  String get serviceCategoryLabel => _t('Service Category', 'சேவை பிரிவு');
  String get visitStatusLabel => _t('Visit Status', 'பயண நிலை');
  String get purposeLabel => _t('Purpose', 'நோக்கம்');

  // ── Schedule Screen ──
  String get visitScheduleTitle => _t('Visit Schedule', 'பயண அட்டவணை');
  String get manageOfficeVisits =>
      _t('Manage Office Visits', 'அலுவலகப் பயணங்களை நிர்வகி');
  String get scheduleBannerSub => _t(
        'Set date, time & reminder alerts',
        'தேதி, நேரம் & நினைவூட்டல்களை அமைக்கவும்',
      );
  String get upcoming => _t('Upcoming', 'வரவிருக்கும்');
  String get alerts => _t('Alerts', 'எச்சரிக்கைகள்');
  String get scheduledReminders =>
      _t('Scheduled Reminders', 'அமைக்கப்பட்ட நினைவூட்டல்கள்');
  String get scheduleVisitTitle => _t('Schedule Visit', 'பயணத்தைத் திட்டமிடு');
  String get editAppointmentTitle =>
      _t('Edit Appointment', 'சந்திப்பைத் திருத்து');
  String get saveAppointment => _t('Save Appointment', 'சந்திப்பைச் சேமி');
  String get updateAppointment =>
      _t('Update Appointment', 'சந்திப்பைப் புதுப்பி');
  String get deleteAppointment =>
      _t('Delete Appointment', 'சந்திப்பை நீக்கு');
  String get noUpcomingAppointments =>
      _t('No upcoming appointments', 'வரவிருக்கும் சந்திப்புகள் இல்லை');
  String get noCompletedVisits =>
      _t('No completed visits yet', 'முடிந்த பயணங்கள் இன்னும் இல்லை');
  String get appointmentDetails =>
      _t('Appointment Details', 'சந்திப்பு விவரங்கள்');
  String get dateAndTime => _t('Date & Time', 'தேதி & நேரம்');
  String get visitDate => _t('Visit Date', 'பயண தேதி');
  String get visitTime => _t('Visit Time', 'பயண நேரம்');
  String get notificationReminder =>
      _t('Notification Reminder', 'அறிவிப்பு நினைவூட்டல்');
  String get enableReminderAlert =>
      _t('Enable reminder alert', 'நினைவூட்டல் அலாரத்தை இயக்கு');
  String get purposeAndNotes => _t('Purpose & Notes', 'நோக்கம் & குறிப்புகள்');

  // ── Notification Centre ──
  String get notificationCentreTitle =>
      _t('Notification Centre', 'அறிவிப்பு மையம்');
  String get allCaughtUp => _t('You are all caught up', 'எல்லாம் படிக்கப்பட்டது');
  String unreadAlerts(int count) => isTamil
      ? '$count படிக்காத அறிவிப்புகள்'
      : '$count unread ${count == 1 ? 'alert' : 'alerts'}';
  String get notificationBannerSub => _t(
        'Visit reminders, office updates & history',
        'நினைவூட்டல்கள், புதுப்பிப்புகள் & வரலாறு',
      );
  String get unread => _t('Unread', 'படிக்காதவை');
  String get read => _t('Read', 'படித்தவை');
  String get history => _t('History', 'வரலாறு');
  String get reminders => _t('Reminders', 'நினைவூட்டல்கள்');
  String get updates => _t('Updates', 'புதுப்பிப்புகள்');
  String get markAllRead => _t('Mark all read', 'அனைத்தையும் படித்ததாகக் குறி');
  String get markRead => _t('Mark read', 'படித்தேன்');
  String get markUnread => _t('Mark unread', 'படிக்கவில்லை');
  String get noNotificationsYet =>
      _t('No notifications yet', 'அறிவிப்புகள் இன்னும் இல்லை');
  String get restoreSampleAlerts =>
      _t('Restore Sample Alerts', 'மாதிரி அறிவிப்புகளை மீட்டமை');

  // ── Auth, Profile & Settings ──
  String get signIn => _t('Sign In', 'உள்நுழைக');
  String get register => _t('Register', 'பதிவு செய்க');
  String get createAccount => _t('Create Account', 'கணக்கு உருவாக்கு');
  String get forgotPassword => _t('Forgot Password?', 'கடவுச்சொல் மறந்ததா?');
  String get forgotPasswordTitle =>
      _t('Forgot Password', 'கடவுச்சொல் மீட்பு');
  String get backToSignIn => _t('Back to Sign In', 'உள்நுழைவுக்குத் திரும்பு');
  String get sendResetLink => _t('Send Reset Link', 'மீட்பு இணைப்பை அனுப்பு');
  String get fullName => _t('Full Name', 'முழுப் பெயர்');
  String get emailAddress => _t('Email Address', 'மின்னஞ்சல் முகவரி');
  String get mobileNumber => _t('Mobile Number', 'கைபேசி எண்');
  String get emailOrMobile =>
      _t('Email or Mobile Number', 'மின்னஞ்சல் அல்லது கைபேசி எண்');
  String get password => _t('Password', 'கடவுச்சொல்');
  String get confirmPassword =>
      _t('Confirm Password', 'கடவுச்சொல்லை உறுதிப்படுத்து');
  String get rememberMe => _t('Remember me', 'என்னை நினைவில் கொள்');
  String get myProfile => _t('My Profile', 'என் சுயவிவரம்');
  String get guestVisitor => _t('Guest Visitor', 'விருந்தினர் பயனர்');
  String get personalInformation =>
      _t('Personal Information', 'தனிப்பட்ட விவரங்கள்');
  String get editProfile => _t('Edit Profile', 'சுயவிவரத்தைத் திருத்து');
  String get saveChanges => _t('Save Changes', 'மாற்றங்களைச் சேமி');
  String get logOut => _t('Log Out', 'வெளியேறு');
  String get signOut => _t('Sign Out', 'வெளியேறு');
  String get viewProfile => _t('View Profile', 'சுயவிவரத்தைப் பார்');
  String get openProfile => _t('Open Profile', 'சுயவிவரத்தைத் திற');
  String get account => _t('Account', 'கணக்கு');
  String get preferences => _t('Preferences', 'விருப்பத்தேர்வுகள்');
  String get workspaceSummary =>
      _t('Workspace Summary', 'பணியிடச் சுருக்கம்');
  String get darkMode => _t('Dark Mode', 'இருண்ட பயன்முறை');
  String get darkModeSub => _t(
        'Navy, white & teal light theme is default',
        'நீலம், வெள்ளை & பச்சை ஒளி தீம் இயல்புநிலை',
      );
  String get followUpReminders =>
      _t('Follow-up Reminders', 'தொடர் பணி நினைவூட்டல்கள்');
  String get followUpRemindersSub => _t(
        'Highlight pending action items',
        'நிலுவையில் உள்ள பணிகளைக் காண்பி',
      );
  String get savedVisitNotes =>
      _t('Saved Visit Notes', 'சேமித்த பயணக் குறிப்புகள்');
  String get documentsCollected =>
      _t('Documents Collected', 'சேகரிக்கப்பட்ட ஆவணங்கள்');
  String get storageMode => _t('SQLite Database', 'SQLite தரவுத்தளம்');
  String get storageModeSub => _t(
        'Profiles, favourites, visit notes & reminders saved permanently',
        'சுயவிவரங்கள், விருப்பங்கள், குறிப்புகள் & நினைவூட்டல்கள் நிரந்தரமாக சேமிக்கப்படும்',
      );
  String get packageId => _t('Package ID', 'தொகுப்பு ID');
  String get change => _t('Change', 'மாற்று');

  // ── Accessibility & Easy Navigation ──
  String get accessibilityTitle =>
      _t('Accessibility & Display', 'அணுகல்தன்மை & காட்சி');
  String get accessibilityShort => _t('Accessibility', 'அணுகல்தன்மை');
  String get accessibilitySub => _t(
        'Font size, bold text, large buttons & easy navigation',
        'எழுத்து அளவு, தடித்த எழுத்து, பெரிய பொத்தான்கள் & எளிய வழிசெலுத்தல்',
      );
  String get livePreview => _t('Live Preview', 'நேரடி முன்னோட்டம்');
  String get previewHeadline => _t(
        'Readable Visit Note Heading',
        'தெளிவான பயணக் குறிப்பு தலைப்பு',
      );
  String get previewBody => _t(
        'Carry your original Aadhaar card, address proof, and appointment slip before visiting the counter.',
        'அலுவலகத்திற்குச் செல்லும் முன் அசல் ஆதார் அட்டை, முகவரிச் சான்று மற்றும் சந்திப்புச் சீட்டைக் கொண்டு செல்லுங்கள்.',
      );
  String get sampleButton => _t('Sample Large Button', 'மாதிரி பெரிய பொத்தான்');
  String get fontSize => _t('Font Size', 'எழுத்து அளவு');
  String get fontSizeSub => _t(
        'Adjust text size across every screen',
        'அனைத்து திரைகளிலும் எழுத்து அளவை மாற்றுங்கள்',
      );
  String get sizeSmall => _t('Small', 'சிறியது');
  String get sizeNormal => _t('Normal', 'இயல்பு');
  String get sizeLarge => _t('Large', 'பெரியது');
  String get sizeExtraLarge => _t('Extra Large', 'மிகப் பெரியது');
  String get readability => _t('Readable Text', 'படிக்க எளிதான எழுத்து');
  String get boldTextTitle => _t('Bold & Clear Text', 'தடித்த & தெளிவான எழுத்து');
  String get boldTextSub => _t(
        'Increase font weight for effortless reading',
        'எளிதாகப் படிக்க எழுத்துத் தடிமனை அதிகரிக்கவும்',
      );
  String get highContrastTitle =>
      _t('High Contrast Mode', 'உயர் மாறுபாடு பயன்முறை');
  String get highContrastSub => _t(
        'Stronger text contrast and sharper card borders',
        'வலுவான எழுத்து மாறுபாடு & தெளிவான விளிம்புகள்',
      );
  String get controlsAndIcons =>
      _t('Buttons & Icons', 'பொத்தான்கள் & சின்னங்கள்');
  String get largeButtonsTitle =>
      _t('Large Buttons & Icons', 'பெரிய பொத்தான்கள் & சின்னங்கள்');
  String get largeButtonsSub => _t(
        'Bigger touch targets and taller navigation bar',
        'பெரிய தொடு பொத்தான்கள் & உயரமான மெனு பட்டை',
      );
  String get easyNavigation => _t('Easy Navigation', 'எளிய வழிசெலுத்தல்');
  String get easyNavigationSub => _t(
        'Jump straight to any section with large buttons',
        'பெரிய பொத்தான்கள் மூலம் நேரடியாக எந்தப் பகுதிக்கும் செல்லுங்கள்',
      );
  String get resetDefaults =>
      _t('Reset to Defaults', 'இயல்புநிலைக்கு மீட்டமை');
  String get accessibilityResetDone => _t(
        'Accessibility settings reset to default.',
        'அணுகல்தன்மை அமைப்புகள் இயல்புநிலைக்கு மீட்டமைக்கப்பட்டன.',
      );
  String sizePresetLabel(String keyName) {
    switch (keyName) {
      case 'small':
        return sizeSmall;
      case 'large':
        return sizeLarge;
      case 'xlarge':
        return sizeExtraLarge;
      default:
        return sizeNormal;
    }
  }

  // Splash, About & Privacy Policy
  String get splashTagline => _t(
        'Your smart guide for government services,\nvisit notes & reminders',
        'அரசு சேவைகள், பயணக் குறிப்புகள் &\nநினைவூட்டல்களுக்கான உங்கள் துணை',
      );
  String get splashPreparing =>
      _t('Preparing your local workspace...', 'உங்கள் தரவுகள் தயாராகிறது...');
  String get aboutAppTitle =>
      _t('About Visit Notes 2.0', 'Visit Notes 2.0 பற்றி');
  String get aboutAppSub => _t(
        'Version, features, database & disclaimer',
        'பதிப்பு, அம்சங்கள், தரவுத்தளம் & தகவல்',
      );
  String get aboutHeroSummary => _t(
        'A clean, accessible Android companion designed to help citizens organize government office visits, documents, guides, and reminders in one place.',
        'அரசு அலுவலகப் பயணங்கள், ஆவணங்கள், வழிகாட்டிகள் மற்றும் நினைவூட்டல்களை ஒரே இடத்தில் ஒழுங்கமைக்க உதவும் எளிய ஆண்ட்ராய்டு செயலி.',
      );
  String get keyHighlights => _t('Key Highlights', 'முக்கிய அம்சங்கள்');
  String get aboutFeatureServicesTitle =>
      _t('8 Government Service Categories', '8 அரசு சேவை பிரிவுகள்');
  String get aboutFeatureServicesSub => _t(
        'Aadhaar, PAN, Certificates, Ration Card, Passport, Education, Employment, and Welfare Schemes.',
        'ஆதார், பான், சான்றிதழ்கள், ரேஷன் அட்டை, பாஸ்போர்ட், கல்வி, வேலைவாய்ப்பு மற்றும் நலத்திட்டங்கள்.',
      );
  String get aboutFeatureGuidesTitle =>
      _t('Step-by-Step Guides & Checklists', 'படிப்படியான வழிகாட்டி & பட்டியல்');
  String get aboutFeatureGuidesSub => _t(
        'Visual timelines, progress tracking, office directions, and interactive document checklists.',
        'காலவரிசை, முன்னேற்றக் கண்காணிப்பு, அலுவலக வழிகள் மற்றும் ஆவணச் சரிபார்ப்புப் பட்டியல்.',
      );
  String get aboutFeatureDatabaseTitle =>
      _t('Permanent Offline SQLite Storage', 'நிரந்தர ஆஃப்லைன் SQLite சேமிப்பு');
  String get aboutFeatureDatabaseSub => _t(
        'Profiles, favourites, visit notes, appointments, and notification history stay saved on your device.',
        'சுயவிவரங்கள், விருப்பங்கள், குறிப்புகள், சந்திப்புகள் மற்றும் அறிவிப்புகள் உங்கள் சாதனத்தில் சேமிக்கப்படும்.',
      );
  String get aboutFeatureA11yTitle =>
      _t('Bilingual & Accessible Design', 'இருமொழி & எளிய அணுகல்தன்மை');
  String get aboutFeatureA11ySub => _t(
        'Full English & Tamil support with adjustable font sizes, bold text, high contrast, and large buttons.',
        'தமிழ் & ஆங்கிலம், மாற்றக்கூடிய எழுத்து அளவு, தடித்த எழுத்து, உயர் மாறுபாடு மற்றும் பெரிய பொத்தான்கள்.',
      );
  String get appInformation => _t('App Information', 'செயலி தகவல்');
  String get versionLabel => _t('Version', 'பதிப்பு');
  String get databaseEngineLabel => _t('Database Engine', 'தரவுத்தள இயந்திரம்');
  String get platformLabel => _t('Platform', 'தளம்');
  String get languagesLabel => _t('Languages', 'மொழிகள்');
  String get legalAndLinks => _t('Legal & Settings', 'சட்டம் & அமைப்புகள்');
  String get disclaimerTitle =>
      _t('Independent Citizen App', 'சுயாதீன குடிமக்கள் செயலி');
  String get disclaimerBody => _t(
        'Visit Notes 2.0 is an independent personal organizer and reference guide. It is not affiliated with, endorsed by, or representing any government department or agency. Always verify latest rules, fees, and timings on official government portals.',
        'Visit Notes 2.0 என்பது ஒரு சுயாதீன தனிப்பட்ட அமைப்பு மற்றும் வழிகாட்டி செயலி. இது எந்த அரசுத் துறையையும் சார்ந்தது அல்ல. சமீபத்திய விதிகள், கட்டணங்கள் மற்றும் நேரங்களை அதிகாரப்பூர்வ அரசு இணையதளங்களில் சரிபார்க்கவும்.',
      );
  String get privacyPolicyTitle => _t('Privacy Policy', 'தனியுரிமைக் கொள்கை');
  String get privacyPolicySub => _t(
        'How your data stays safe on this device',
        'உங்கள் தரவு உங்கள் சாதனத்தில் எவ்வாறு பாதுகாக்கப்படுகிறது',
      );
  String get privacyBadgeTitle =>
      _t('100% On-Device Privacy', '100% சாதனத் தனியுரிமை');
  String get privacyLastUpdated =>
      _t('Last updated: December 2026', 'கடைசி புதுப்பிப்பு: டிசம்பர் 2026');
  String get privacyHeroBody => _t(
        'Your personal visit notes, profiles, checklists, and reminders are stored directly inside your Android device. We do not sell, rent, or upload your personal data to external servers.',
        'உங்கள் குறிப்புகள், சுயவிவரங்கள், ஆவணப் பட்டியல்கள் மற்றும் நினைவூட்டல்கள் உங்கள் சாதனத்திலேயே சேமிக்கப்படுகின்றன. உங்கள் தரவை நாங்கள் வெளிப்புற சேவையகங்களுக்குப் பகிர்வதில்லை.',
      );
  String get policySection1Title =>
      _t('Information Stored Locally', 'சாதனத்தில் சேமிக்கப்படும் தரவு');
  String get policySection1Body => _t(
        'Visit Notes 2.0 stores user profiles, saved favourite services, office visit notes, document checklists, scheduled appointments, reminder history, language choice, and accessibility settings locally using SQLite (visit_notes_2.db) and SharedPreferences.',
        'சுயவிவரங்கள், விருப்ப சேவைகள், பயணக் குறிப்புகள், ஆவணப் பட்டியல்கள், சந்திப்புகள், நினைவூட்டல்கள், மொழி மற்றும் அணுகல்தன்மை அமைப்புகள் SQLite மற்றும் SharedPreferences மூலம் சாதனத்திலேயே சேமிக்கப்படுகின்றன.',
      );
  String get policySection2Title =>
      _t('No Ads or Third-Party Tracking', 'விளம்பரங்கள் அல்லது கண்காணிப்பு இல்லை');
  String get policySection2Body => _t(
        'This app does not include advertising SDKs, behavioral analytics trackers, or data brokers. We do not collect location history, contacts, SMS messages, or call logs.',
        'இந்தச் செயலியில் விளம்பரங்கள், கண்காணிப்பு கருவிகள் அல்லது தரவு விற்பனை இல்லை. உங்கள் இருப்பிடம், தொடர்புகள் அல்லது செய்திகள் சேகரிக்கப்படுவதில்லை.',
      );
  String get policySection3Title =>
      _t('Security & Local Backups', 'பாதுகாப்பு & உள்ளூர் காப்பு');
  String get policySection3Body => _t(
        'Android auto-backup is disabled in the manifest (allowBackup="false") so your local notes database is not silently copied to cloud backup buckets. Demo account passwords are stored only as local digests; do not reuse banking passwords.',
        'பாதுகாப்புக்காக Android auto-backup முடக்கப்பட்டுள்ளது. உள்ளூர் கணக்கு கடவுச்சொற்கள் சாதனத்தில் சுருக்கமாக சேமிக்கப்படுகின்றன; முக்கிய வங்கிக் கடவுச்சொற்களைப் பயன்படுத்த வேண்டாம்.',
      );
  String get policySection4Title =>
      _t('Your Data Control & Deletion', 'உங்கள் தரவுக் கட்டுப்பாடு & நீக்கம்');
  String get policySection4Body => _t(
        'You can edit or delete any visit note, appointment, favourite service, or notification inside the app at any time. To permanently remove all data, clear app storage from Android Settings or uninstall the app.',
        'எந்தக் குறிப்பு, சந்திப்பு, விருப்ப சேவை அல்லது அறிவிப்பையும் எப்போது வேண்டுமானாலும் திருத்தலாம் அல்லது நீக்கலாம். அனைத்து தரவையும் நீக்க Android அமைப்புகளில் சேமிப்பகத்தை அழிக்கலாம்.',
      );
  String get policySection5Title =>
      _t('Official Government Links', 'அதிகாரப்பூர்வ அரசு இணைப்புகள்');
  String get policySection5Body => _t(
        'Service detail pages reference official government websites for convenience. When you open an external link in your browser, that website operates under its own privacy policy and terms.',
        'அதிகாரப்பூர்வ அரசு இணையதள இணைப்புகள் வசதிக்காக வழங்கப்படுகின்றன. வெளிப்புற இணையதளங்களைத் திறக்கும்போது அவற்றின் தனியுரிமைக் கொள்கை பொருந்தும்.',
      );
  String get policySection6Title =>
      _t('Policy Updates & Contact', 'கொள்கை புதுப்பிப்புகள் & தொடர்பு');
  String get policySection6Body => _t(
        'If future versions add optional cloud sync or push notifications, this Privacy Policy will be updated before those features are enabled. For questions or feedback, review the repository documentation.',
        'எதிர்காலப் பதிப்புகளில் கிளவுட் ஒத்திசைவு சேர்க்கப்பட்டால், இந்தத் தனியுரிமைக் கொள்கை புதுப்பிக்கப்படும்.',
      );
  String get acknowledgeAndClose =>
      _t('I Understand', 'புரிந்தது');
}
