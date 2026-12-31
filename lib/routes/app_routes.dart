import 'package:material_ui/material_ui.dart';

import '../models/government_office.dart';
import '../models/government_service.dart';
import '../models/visit_appointment.dart';
import '../models/visit_note.dart';
import '../screens/app_shell.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/notes/create_note_screen.dart';
import '../screens/notes/note_detail_screen.dart';
import '../screens/notifications/notification_centre_screen.dart';
import '../screens/offices/office_detail_screen.dart';
import '../screens/offices/offices_directory_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/schedule/appointment_form_screen.dart';
import '../screens/services/application_guide_screen.dart';
import '../screens/services/category_services_screen.dart';
import '../screens/services/document_checklist_screen.dart';
import '../screens/services/saved_services_screen.dart';
import '../screens/services/search_services_screen.dart';
import '../screens/services/service_detail_screen.dart';
import '../screens/settings/about_screen.dart';
import '../screens/settings/accessibility_settings_screen.dart';
import '../screens/settings/privacy_policy_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../services/accessibility_service.dart';
import '../services/appointments_service.dart';
import '../services/auth_service.dart';
import '../services/document_checklist_service.dart';
import '../services/favorites_service.dart';
import '../services/guide_progress_service.dart';
import '../services/notifications_service.dart';
import '../services/visit_notes_service.dart';

class SearchServicesArgs {
  const SearchServicesArgs({
    this.initialQuery = '',
    this.initialCategoryId,
  });

  final String initialQuery;
  final String? initialCategoryId;
}

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/';
  static const String noteDetail = '/note-detail';
  static const String createNote = '/create-note';
  static const String editNote = '/edit-note';
  static const String categoryServices = '/category-services';
  static const String searchServices = '/search-services';
  static const String serviceDetail = '/service-detail';
  static const String applicationGuide = '/application-guide';
  static const String documentChecklist = '/document-checklist';
  static const String savedServices = '/saved-services';
  static const String officesDirectory = '/offices-directory';
  static const String officeDetail = '/office-detail';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String profile = '/profile';
  static const String appointmentForm = '/appointment-form';
  static const String notifications = '/notifications';
  static const String accessibility = '/accessibility';
  static const String about = '/about';
  static const String privacyPolicy = '/privacy-policy';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    required VisitNotesService notesService,
    required GuideProgressService guideProgress,
    required DocumentChecklistService checklistService,
    required FavoritesService favoritesService,
    required AppointmentsService appointmentsService,
    required NotificationsService notificationsService,
    required AccessibilityService accessibilityService,
    required AuthService authService,
    required bool isDarkMode,
    required ValueChanged<bool> onThemeChanged,
  }) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AppShell(
            notesService: notesService,
            checklistService: checklistService,
            favoritesService: favoritesService,
            appointmentsService: appointmentsService,
            notificationsService: notificationsService,
            authService: authService,
            isDarkMode: isDarkMode,
            onThemeChanged: onThemeChanged,
          ),
        );
      case noteDetail:
        final note = settings.arguments as VisitNote;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => NoteDetailScreen(
            noteId: note.id,
            notesService: notesService,
          ),
        );
      case createNote:
        final prefillService = settings.arguments is GovernmentService
            ? settings.arguments as GovernmentService
            : null;
        final existingNote =
            settings.arguments is VisitNote ? settings.arguments as VisitNote : null;
        return MaterialPageRoute<VisitNote?>(
          settings: settings,
          builder: (_) => CreateNoteScreen(
            notesService: notesService,
            prefillService: prefillService,
            existingNote: existingNote,
          ),
        );
      case editNote:
        final existingNote = settings.arguments as VisitNote;
        return MaterialPageRoute<VisitNote?>(
          settings: settings,
          builder: (_) => CreateNoteScreen(
            notesService: notesService,
            existingNote: existingNote,
          ),
        );
      case categoryServices:
        final category = settings.arguments as ServiceCategory;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CategoryServicesScreen(
            category: category,
            checklistService: checklistService,
            favoritesService: favoritesService,
          ),
        );
      case searchServices:
        final args = settings.arguments is SearchServicesArgs
            ? settings.arguments as SearchServicesArgs
            : const SearchServicesArgs();
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SearchServicesScreen(
            initialQuery: args.initialQuery,
            initialCategoryId: args.initialCategoryId,
            checklistService: checklistService,
            favoritesService: favoritesService,
          ),
        );
      case serviceDetail:
        final service = settings.arguments as GovernmentService;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ServiceDetailScreen(
            service: service,
            guideProgress: guideProgress,
            checklistService: checklistService,
            favoritesService: favoritesService,
          ),
        );
      case applicationGuide:
        final service = settings.arguments as GovernmentService;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ApplicationGuideScreen(
            service: service,
            guideProgress: guideProgress,
          ),
        );
      case documentChecklist:
        final service = settings.arguments as GovernmentService;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DocumentChecklistScreen(
            service: service,
            checklistService: checklistService,
          ),
        );
      case savedServices:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SavedServicesScreen(
            favoritesService: favoritesService,
            checklistService: checklistService,
          ),
        );
      case officesDirectory:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OfficesDirectoryScreen(),
        );
      case officeDetail:
        final office = settings.arguments as GovernmentOffice;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => OfficeDetailScreen(
            office: office,
            favoritesService: favoritesService,
            checklistService: checklistService,
          ),
        );
      case login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => LoginScreen(authService: authService),
        );
      case register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => RegisterScreen(authService: authService),
        );
      case forgotPassword:
        final initialIdentifier = settings.arguments is String
            ? settings.arguments as String
            : '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ForgotPasswordScreen(
            authService: authService,
            initialIdentifier: initialIdentifier,
          ),
        );
      case profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ProfileScreen(
            authService: authService,
            notesService: notesService,
            checklistService: checklistService,
          ),
        );
      case appointmentForm:
        final existing = settings.arguments is VisitAppointment
            ? settings.arguments as VisitAppointment
            : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AppointmentFormScreen(
            appointmentsService: appointmentsService,
            existingAppointment: existing,
          ),
        );
      case notifications:
        final onOpenSchedule = settings.arguments is VoidCallback
            ? settings.arguments as VoidCallback
            : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => NotificationCentreScreen(
            notificationsService: notificationsService,
            onOpenSchedule: onOpenSchedule,
          ),
        );
      case accessibility:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AccessibilitySettingsScreen(
            accessibilityService: accessibilityService,
          ),
        );
      case about:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        );
      case privacyPolicy:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PrivacyPolicyScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AppShell(
            notesService: notesService,
            checklistService: checklistService,
            favoritesService: favoritesService,
            appointmentsService: appointmentsService,
            notificationsService: notificationsService,
            authService: authService,
            isDarkMode: isDarkMode,
            onThemeChanged: onThemeChanged,
          ),
        );
    }
  }
}
