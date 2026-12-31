import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visit_notes_2/app.dart';
import 'package:visit_notes_2/models/app_notification.dart';
import 'package:visit_notes_2/models/visit_appointment.dart';
import 'package:visit_notes_2/models/visit_note.dart';
import 'package:visit_notes_2/services/appointments_service.dart';
import 'package:visit_notes_2/services/auth_service.dart';
import 'package:visit_notes_2/services/database_service.dart';
import 'package:visit_notes_2/services/favorites_service.dart';
import 'package:visit_notes_2/services/government_services_data.dart';
import 'package:visit_notes_2/services/notifications_service.dart';
import 'package:visit_notes_2/services/visit_notes_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('Visit Notes 2.0 renders home screen and bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    expect(find.text('Visit Notes 2.0'), findsOneWidget);
    expect(find.text('Service Categories'), findsOneWidget);
    expect(find.text('Aadhaar'), findsOneWidget);
    expect(find.text('PAN'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Popular Government Services'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Popular Government Services'), findsOneWidget);
  });

  testWidgets('Tapping a category navigates to its services screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();

    expect(find.text('Aadhaar Address & Demographic Update'), findsOneWidget);
    expect(find.text('Mobile Number & Email Linking'), findsOneWidget);
  });

  testWidgets('Navigating between tabs displays expected screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('Visit Notes'), findsOneWidget);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Visit Schedule'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dark Mode'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Dark Mode'), findsOneWidget);
  });

  testWidgets('Tapping New Note opens the create note form',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('New Note'));
    await tester.pumpAndSettle();

    expect(find.text('New Visit Note'), findsOneWidget);
    expect(find.text('Save Visit Note'), findsOneWidget);
  });

  testWidgets('Search screen shows suggestions, filters, and no-results message',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.byTooltip('Search services'));
    await tester.pumpAndSettle();

    expect(find.text('Search Services'), findsOneWidget);
    expect(find.text('Search Suggestions'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'PAN');
    await tester.pumpAndSettle();
    expect(find.text('New PAN Card Application'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzznonexistent');
    await tester.pumpAndSettle();
    expect(find.text('No matching services'), findsOneWidget);
    expect(find.text('Clear Filters'), findsOneWidget);
  });

  testWidgets('Service detail page displays all required info sections',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Aadhaar Address & Demographic Update'));
    await tester.pumpAndSettle();

    expect(find.text('Service Description'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Official Website'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Fees & Charges'), findsOneWidget);
    expect(find.text('Official Website'), findsOneWidget);
    expect(find.text('Start Visit Note'), findsOneWidget);
  });

  testWidgets('Step-by-step application guide supports navigation and tracking',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Aadhaar Address & Demographic Update'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Open Step-by-Step Guide'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Open Step-by-Step Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Application Guide'), findsOneWidget);
    expect(find.text('STEP 1 OF 5'), findsOneWidget);
    expect(find.text('0 of 5 completed'), findsOneWidget);

    await tester.tap(find.text('Mark Step Completed'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 5 completed'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 OF 5'), findsOneWidget);

    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 5'), findsOneWidget);
  });

  testWidgets('Document checklist marks items collected and updates percentage',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Aadhaar Address & Demographic Update'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Open Document Checklist'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Open Document Checklist'));
    await tester.pumpAndSettle();

    expect(find.text('Document Checklist'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0 of 3 documents collected'), findsOneWidget);

    await tester.tap(find.text('Existing Aadhaar card copy'));
    await tester.pumpAndSettle();

    expect(find.text('33%'), findsOneWidget);
    expect(find.text('1 of 3 documents collected'), findsOneWidget);

    await tester.tap(find.text('Mark all'));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('All documents collected (100%)'), findsOneWidget);
  });

  testWidgets('Government offices directory and detail page render info',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.scrollUntilVisible(
      find.text('Government Offices Directory'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Government Offices Directory'));
    await tester.pumpAndSettle();

    expect(find.text('Government Offices'), findsOneWidget);
    expect(
      find.text('Aadhaar Seva Kendra — Central Zone'),
      findsOneWidget,
    );

    await tester.tap(find.text('Office Details').first);
    await tester.pumpAndSettle();

    expect(find.text('Office Information'), findsOneWidget);
    expect(find.text('Get Directions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Office Address'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Office Address'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Contact Information'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Contact Information'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Working Hours'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Working Hours'), findsOneWidget);
  });

  testWidgets('Login, registration, and forgot password screens work',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Open Login and verify validation + password visibility toggle
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back!'), findsOneWidget);
    expect(find.byTooltip('Show password'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    // Open Forgot Password from Login
    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'user@example.com');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Instructions Sent'), findsOneWidget);

    await tester.tap(find.text('Back to Sign In'));
    await tester.pumpAndSettle();

    // Switch to Registration screen
    await tester.scrollUntilVisible(
      find.text('Create Account'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Confirm Password'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Confirm Password'), findsOneWidget);
  });

  testWidgets('Profile page supports language selection and edit/logout',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open Profile'));
    await tester.tap(find.text('Open Profile'));
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Guest Visitor'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Language Settings'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Language Settings'), findsOneWidget);

    await tester.tap(find.text('App Language'));
    await tester.pumpAndSettle();
    expect(find.text('தமிழ்'), findsOneWidget);

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(find.text('தமிழ் (Tamil)'), findsOneWidget);
  });

  testWidgets('Favourites can be added on cards, viewed, and removed',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();

    // Save the first Aadhaar service
    await tester.tap(find.byTooltip('Save to favourites').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from saved services'), findsOneWidget);

    // Go back to Home and open Saved Services
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Saved services'));
    await tester.pumpAndSettle();

    expect(find.text('Saved Services'), findsOneWidget);
    expect(find.text('1 saved service'), findsOneWidget);
    expect(find.text('Aadhaar Address & Demographic Update'), findsOneWidget);

    // Remove from Saved Services
    await tester.tap(find.byTooltip('Remove from saved services'));
    await tester.pumpAndSettle();

    expect(find.text('No saved services yet'), findsOneWidget);
  });

  testWidgets('Visit Notes supports add, edit, and delete workflow',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();

    // Open New Note form
    await tester.tap(find.text('New Note'));
    await tester.pumpAndSettle();
    expect(find.text('New Visit Note'), findsOneWidget);
    expect(find.text('Office Visit Date'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Visit Title'),
      'PAN Card Office Visit',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Department / Office Name'),
      'Income Tax Facilitation Center',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Office Address / Counter'),
      'TIN-FC Desk, Window 2',
    );

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Purpose'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Purpose'),
      'Submit PAN correction form and verify documents.',
    );

    await tester.scrollUntilVisible(
      find.text('Save Visit Note'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Visit Note'));
    await tester.pumpAndSettle();

    expect(find.text('PAN Card Office Visit'), findsOneWidget);

    // Edit the created note
    await tester.tap(find.byTooltip('Edit visit note').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Visit Note'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Visit Title'),
      'PAN Correction Follow-up',
    );
    await tester.scrollUntilVisible(
      find.text('Update Visit Note'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Update Visit Note'));
    await tester.pumpAndSettle();

    expect(find.text('PAN Correction Follow-up'), findsOneWidget);

    // Delete the edited note
    await tester.tap(find.byTooltip('Delete visit note').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete visit note?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('PAN Correction Follow-up'), findsNothing);
  });

  testWidgets(
      'Schedule supports create, edit, complete, reminders, and delete',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Visit Schedule'), findsOneWidget);
    expect(find.text('Upcoming (3)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);

    // Open Scheduled Reminders sheet
    await tester.tap(find.byTooltip('Scheduled reminders'));
    await tester.pumpAndSettle();
    expect(find.text('Scheduled Reminders'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // Create a new appointment
    await tester.tap(find.text('New Visit'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule Visit'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Appointment Title'),
      'Ration Card Slot',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Government Office'),
      'Taluk Supply Office',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address / Counter'),
      'Counter 1',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Purpose of Visit'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Purpose of Visit'),
      'Apply for new smart ration card.',
    );
    await tester.scrollUntilVisible(
      find.text('Save Appointment'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Appointment'));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming (4)'), findsOneWidget);

    // Switch to Completed tab
    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Birth Certificate Collection'), findsOneWidget);

    // Back to Upcoming, edit and delete
    await tester.tap(find.text('Upcoming (4)'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit appointment').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Appointment'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Update Appointment'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Update Appointment'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete appointment').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming (3)'), findsOneWidget);
  });

  testWidgets('Notification centre supports read, unread, history & clear all',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.byTooltip('Notification centre'));
    await tester.pumpAndSettle();

    expect(find.text('Notification Centre'), findsOneWidget);
    expect(find.text('3 unread alerts'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);

    // Filter Unread
    await tester.tap(find.text('Unread (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Aadhaar Update Visit Tomorrow'), findsOneWidget);

    // Mark all read
    await tester.tap(find.byTooltip('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('You are all caught up'), findsOneWidget);

    // Clear all with confirmation
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('Clear all notifications?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Clear All'));
    await tester.pumpAndSettle();
    expect(find.text('No notifications yet'), findsOneWidget);
  });

  testWidgets('Language switcher translates menus, buttons & screens EN <-> TA',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    // Initially English
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Service Categories'), findsOneWidget);
    expect(find.text('New Note'), findsOneWidget);

    // Switch to Tamil using the Home hero pill
    await tester.tap(find.text('தமிழ்').first);
    await tester.pumpAndSettle();

    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('குறிப்புகள்'), findsAtLeastNWidgets(1));
    expect(find.text('அட்டவணை'), findsOneWidget);
    expect(find.text('அமைப்புகள்'), findsOneWidget);
    expect(find.text('சேவை பிரிவுகள்'), findsOneWidget);
    expect(find.text('புதிய குறிப்பு'), findsOneWidget);

    // Navigate to Settings in Tamil and switch back to English
    await tester.tap(find.text('அமைப்புகள்'));
    await tester.pumpAndSettle();
    expect(find.text('அமைப்புகள்'), findsAtLeastNWidgets(2));

    await tester.tap(find.text('EN').first);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Settings'), findsAtLeastNWidgets(2));
  });

  testWidgets(
      'Accessibility settings support font scaling, bold text, large buttons & reset',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Accessibility & Display'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Accessibility & Display'));
    await tester.pumpAndSettle();

    expect(find.text('Live Preview'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Font Size'), findsOneWidget);

    await tester.tap(find.text('Large (115%)'));
    await tester.pumpAndSettle();
    expect(find.text('115%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Bold & Clear Text'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bold & Clear Text'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Large Buttons & Icons'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Large Buttons & Icons'), findsOneWidget);
    await tester.tap(find.text('Large Buttons & Icons'));
    await tester.pumpAndSettle();

    expect(find.text('Reset'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('100%'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('100%'), findsOneWidget);
  });

  test('StoredUserRecord and DatabaseSummary serialize accurately for SQLite',
      () {
    final created = DateTime(2026, 12, 31, 10, 30);
    final original = StoredUserRecord(
      id: 'user-1',
      fullName: 'Ananya Kumar',
      email: 'Ananya@Example.com',
      mobileNumber: '9876543210',
      passwordDigest: 'abcd1234',
      avatarPresetIndex: 2,
      createdAt: created,
      isActive: true,
    );

    final row = original.toRow();
    expect(row['email'], 'ananya@example.com');
    expect(row['is_active'], 1);

    final restored = StoredUserRecord.fromRow(row);
    expect(restored.id, 'user-1');
    expect(restored.fullName, 'Ananya Kumar');
    expect(restored.email, 'ananya@example.com');
    expect(restored.mobileNumber, '9876543210');
    expect(restored.avatarPresetIndex, 2);
    expect(restored.createdAt, created);
    expect(restored.isActive, isTrue);

    const summary = DatabaseSummary(
      profiles: 1,
      favorites: 3,
      notes: 4,
      appointments: 4,
      notifications: 6,
    );
    expect(summary.totalRecords, 18);
    expect(AppDatabase.databaseName, 'visit_notes_2.db');
  });

  testWidgets('Settings displays SQLite Database status badge',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('SQLite Database'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('SQLite Database'), findsOneWidget);
    expect(find.text('SQLite'), findsOneWidget);
  });

  test('Search filtering, suggestions, sorting & empty results work accurately',
      () {
    final aadhaar = GovernmentServicesData.filter(query: 'aadhaar');
    expect(aadhaar, isNotEmpty);
    expect(
      aadhaar.every(
        (s) =>
            s.title.toLowerCase().contains('aadhaar') ||
            s.categoryLabel.toLowerCase().contains('aadhaar') ||
            s.department.toLowerCase().contains('aadhaar'),
      ),
      isTrue,
    );

    final suggestions = GovernmentServicesData.suggestionsFor('pass');
    expect(suggestions, isNotEmpty);

    final sortedAsc = GovernmentServicesData.filter(
      sortBy: ServiceSortOption.nameAsc,
    );
    for (var i = 1; i < sortedAsc.length; i++) {
      expect(
        sortedAsc[i - 1].title.compareTo(sortedAsc[i].title) <= 0,
        isTrue,
      );
    }

    final empty = GovernmentServicesData.filter(query: 'zzzz-no-such-service');
    expect(empty, isEmpty);
  });

  test('Auth, favourites, notes, appointments & notifications CRUD works',
      () async {
    // Auth register, duplicate guard, login, edit profile, logout
    final auth = AuthService();
    final reg = auth.register(
      fullName: 'Priya Nair',
      email: 'priya@example.com',
      mobileNumber: '9876543210',
      password: 'Password123',
    );
    expect(reg.success, isTrue);
    expect(auth.isSignedIn, isTrue);
    expect(auth.profileCount, 1);

    final dup = auth.register(
      fullName: 'Priya Duplicate',
      email: 'priya@example.com',
      mobileNumber: '9123456789',
      password: 'Password123',
    );
    expect(dup.success, isFalse);

    final edit = auth.updateProfile(
      fullName: 'Priya S. Nair',
      email: 'priya.updated@example.com',
      mobileNumber: '9876543210',
      avatarPresetIndex: 3,
    );
    expect(edit.success, isTrue);
    expect(auth.currentUser?.fullName, 'Priya S. Nair');

    auth.logout();
    expect(auth.isSignedIn, isFalse);
    expect(
      auth.login(identifier: 'priya.updated@example.com', password: 'wrong').success,
      isFalse,
    );
    expect(
      auth.login(identifier: '9876543210', password: 'Password123').success,
      isTrue,
    );

    // Favorites toggle
    final favs = FavoritesService();
    final serviceId = GovernmentServicesData.services.first.id;
    expect(await favs.toggleFavorite(serviceId), isTrue);
    expect(favs.isFavorite(serviceId), isTrue);
    expect(await favs.toggleFavorite(serviceId), isFalse);
    expect(favs.count, 0);

    // VisitNotes CRUD & JSON round-trip
    final notes = VisitNotesService();
    final startNotes = notes.totalCount;
    final addedNote = notes.addNote(
      title: 'Passport Verification',
      clientName: 'PSK Office',
      location: 'Counter 4',
      category: 'Passport',
      visitDate: DateTime(2026, 12, 31),
      summary: 'Submit documents',
      actionItems: const ['Passport', 'Aadhaar'],
      additionalNotes: 'Arrive early',
    );
    expect(notes.totalCount, startNotes + 1);
    final restoredNote = VisitNote.fromJson(addedNote.toJson());
    expect(restoredNote.title, 'Passport Verification');
    expect(restoredNote.actionItems, ['Passport', 'Aadhaar']);
    notes.updateStatus(addedNote.id, VisitStatus.completed);
    expect(notes.getById(addedNote.id)?.status, VisitStatus.completed);
    notes.deleteNote(addedNote.id);
    expect(notes.getById(addedNote.id), isNull);

    // Appointments CRUD & JSON round-trip
    final appts = AppointmentsService();
    final startUpcoming = appts.upcomingCount;
    final addedAppt = appts.addAppointment(
      title: 'Ration Renewal',
      officeName: 'Taluk Office',
      location: 'Window 3',
      category: 'Ration Card',
      dateTime: DateTime(2027, 1, 5, 10, 0),
      purpose: 'Address correction',
      reminderEnabled: true,
      reminderOption: ReminderOption.hour1,
    );
    expect(appts.upcomingCount, startUpcoming + 1);
    final restoredAppt = VisitAppointment.fromJson(addedAppt.toJson());
    expect(restoredAppt.reminderOption, ReminderOption.hour1);
    appts.toggleCompleted(addedAppt.id);
    expect(appts.upcomingCount, startUpcoming);
    appts.deleteAppointment(addedAppt.id);

    // Notifications read/unread/clear & JSON round-trip
    final notifs = NotificationsService();
    final unreadBefore = notifs.unreadCount;
    notifs.addNotification(
      title: 'Slot Reminder',
      message: 'Bring originals tomorrow.',
      type: NotificationType.reminder,
    );
    expect(notifs.unreadCount, unreadBefore + 1);
    final firstNotif = notifs.items.first;
    expect(AppNotification.fromJson(firstNotif.toJson()).title, 'Slot Reminder');
    notifs.markAllRead();
    expect(notifs.unreadCount, 0);
    notifs.clearAll();
    expect(notifs.totalCount, 0);
  });

  testWidgets('Accessibility Sample Large Button gives snackbar feedback',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Accessibility & Display'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Accessibility & Display'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sample Large Button'));
    await tester.pumpAndSettle();

    expect(find.text('Sample Large Button • 100%'), findsOneWidget);
  });

  testWidgets('Splash screen displays branding and transitions to home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp(showSplash: true));
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Visit Notes 2.0'), findsOneWidget);
    expect(find.text('v2.0.0'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('Service Categories'), findsOneWidget);
  });

  testWidgets('About and Privacy Policy pages open cleanly from Settings',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitNotesApp());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('About Visit Notes 2.0'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('About Visit Notes 2.0'));
    await tester.pumpAndSettle();

    expect(find.text('Key Highlights'), findsOneWidget);
    expect(find.text('2.0.0 (Build 1)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Privacy Policy'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.text('100% On-Device Privacy'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('I Understand'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('I Understand'));
    await tester.pumpAndSettle();

    expect(find.text('About Visit Notes 2.0'), findsOneWidget);
  });
}
