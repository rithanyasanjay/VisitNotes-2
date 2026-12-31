import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/government_office.dart';
import '../models/government_service.dart';

abstract final class GovernmentOfficesData {
  static const List<GovernmentOffice> offices = [
    GovernmentOffice(
      id: 'off-aadhaar',
      departmentName: 'Unique Identification Authority (UIDAI)',
      officeName: 'Aadhaar Seva Kendra — Central Zone',
      categoryId: 'aadhaar',
      categoryLabel: 'Aadhaar',
      address:
          '2nd Floor, Civic Plaza Tower, No. 14 Anna Salai, Central District',
      landmark: 'Opposite Central Metro Gate B',
      contactNumber: '+91 44 2810 4100',
      helplineNumber: '1947 (Toll-Free)',
      email: 'help@uidai.gov.in',
      workingHoursSummary: 'Mon – Sun • 9:30 AM – 5:30 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '9:30 AM – 5:30 PM'),
        OfficeHourRow(days: 'Saturday – Sunday', hours: '9:30 AM – 4:30 PM'),
        OfficeHourRow(
          days: 'Public Holidays',
          hours: 'Closed',
          isClosed: true,
        ),
      ],
      bestVisitTip: 'Arrive before 10:30 AM or pre-book an online token slot.',
      counterNote: 'Ground Floor Counter 1 • Biometric Booth 2',
      latitude: 13.0631,
      longitude: 80.2610,
      transitHint: '3 min walk from Central Metro Station (Gate B).',
      directionsSteps: [
        'Head north along Anna Salai past the Central Signal.',
        'Turn right into Civic Plaza Tower opposite Metro Gate B.',
        'Take Elevator B to the 2nd Floor token reception desk.',
      ],
      icon: Icons.fingerprint_rounded,
      accentColor: AppColors.navyPrimary,
    ),
    GovernmentOffice(
      id: 'off-pan',
      departmentName: 'Income Tax Department (TIN-FC)',
      officeName: 'PAN & Taxpayer Facilitation Center',
      categoryId: 'pan',
      categoryLabel: 'PAN',
      address:
          'No. 42, Revenue Annex Building, Nungambakkam High Road, West Block',
      landmark: 'Next to State Bank Main Branch',
      contactNumber: '+91 44 2833 2200',
      helplineNumber: '1800 180 1961',
      email: 'tininfo@proteantech.in',
      workingHoursSummary: 'Mon – Fri • 9:30 AM – 6:00 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '9:30 AM – 6:00 PM'),
        OfficeHourRow(days: 'Saturday', hours: '10:00 AM – 2:00 PM'),
        OfficeHourRow(days: 'Sunday & Holidays', hours: 'Closed', isClosed: true),
      ],
      bestVisitTip: 'Lunch break is 1:30 PM – 2:00 PM; mornings move fastest.',
      counterNote: 'TIN-FC Windows 2 & 4 • Counter 6 for linking help',
      latitude: 13.0598,
      longitude: 80.2465,
      transitHint: 'Bus stops 11H & 27B stop directly outside West Block.',
      directionsSteps: [
        'Take Nungambakkam High Road towards the West Block junction.',
        'Enter the compound beside State Bank Main Branch.',
        'Follow teal signage to the TIN-FC ground-floor windows.',
      ],
      icon: Icons.credit_card_rounded,
      accentColor: AppColors.tealPrimary,
    ),
    GovernmentOffice(
      id: 'off-certificates',
      departmentName: 'Municipal Civil Registrar & Revenue Dept.',
      officeName: 'City Hall & Taluk e-District Office',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      address:
          'Room 108, Municipal Corporation Campus, Park Town Road, Zone 5',
      landmark: 'Beside Ripon Fountain Circle',
      contactNumber: '+91 44 2538 4510',
      helplineNumber: '1913 (Civic Desk)',
      email: 'registrar@edistrict.gov.in',
      workingHoursSummary: 'Mon – Fri • 10:00 AM – 5:45 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '10:00 AM – 5:45 PM'),
        OfficeHourRow(days: 'Saturday', hours: '10:00 AM – 1:30 PM'),
        OfficeHourRow(
          days: '2nd Sat & Sunday',
          hours: 'Closed',
          isClosed: true,
        ),
      ],
      bestVisitTip: 'Bring e-District reference number for faster printing.',
      counterNote: 'Room 108 (Birth/Death) • Counters 4 & 5 (Income/Community)',
      latitude: 13.0819,
      longitude: 80.2719,
      transitHint: '2 min walk from Park Town Suburban Station.',
      directionsSteps: [
        'Walk east from Ripon Fountain Circle into the main campus gate.',
        'Proceed straight to the Citizen Service Wing (Ground Floor).',
        'Check Counter 4/5 board or Room 108 for registrar extracts.',
      ],
      icon: Icons.workspace_premium_rounded,
      accentColor: AppColors.tealDark,
    ),
    GovernmentOffice(
      id: 'off-ration',
      departmentName: 'Civil Supplies & Consumer Protection Dept.',
      officeName: 'Taluk Supply & Smart Ration Card Office',
      categoryId: 'ration_card',
      categoryLabel: 'Ration Card',
      address:
          'No. 88, Gandhi Market Road, Food & Supplies Block, East Wing',
      landmark: 'Opposite District Cooperative Store',
      contactNumber: '+91 44 2498 3120',
      helplineNumber: '1967 (Toll-Free)',
      email: 'support@nfsa.gov.in',
      workingHoursSummary: 'Mon – Fri • 10:00 AM – 5:00 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '10:00 AM – 5:00 PM'),
        OfficeHourRow(days: 'Saturday', hours: '10:00 AM – 1:00 PM'),
        OfficeHourRow(days: 'Sunday & Holidays', hours: 'Closed', isClosed: true),
      ],
      bestVisitTip: 'Keep the head-of-family mobile handy for OTP verification.',
      counterNote: 'Counters 1 & 2 (New/Members) • PDS Desk 3 (Transfer)',
      latitude: 13.0412,
      longitude: 80.2584,
      transitHint: 'Auto stand available at Cooperative Store corner.',
      directionsSteps: [
        'Turn onto Gandhi Market Road from the Main Bus Corridor.',
        'Locate the East Wing gate opposite the Cooperative Store.',
        'Collect a ration queue slip at the front inquiry desk.',
      ],
      icon: Icons.local_grocery_store_rounded,
      accentColor: AppColors.navyMedium,
    ),
    GovernmentOffice(
      id: 'off-passport',
      departmentName: 'Ministry of External Affairs (RPO)',
      officeName: 'Passport Seva Kendra — Regional Center',
      categoryId: 'passport',
      categoryLabel: 'Passport',
      address:
          'Navins Presidium, 103 Nelson Manickam Road, Aminjikarai, Tower A',
      landmark: 'Near Skywalk Bridge',
      contactNumber: '+91 44 2374 1150',
      helplineNumber: '1800 258 1800',
      email: 'rpo@passportindia.gov.in',
      workingHoursSummary: 'Mon – Fri • 9:00 AM – 4:30 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '9:00 AM – 4:30 PM'),
        OfficeHourRow(
          days: 'Saturday – Sunday',
          hours: 'Closed (Except special drives)',
          isClosed: true,
        ),
        OfficeHourRow(days: 'Public Holidays', hours: 'Closed', isClosed: true),
      ],
      bestVisitTip: 'Enter strictly 15 minutes before your printed slot time.',
      counterNote: 'Counters A, B & C • Verification Bay 1 for PCC',
      latitude: 13.0736,
      longitude: 80.2215,
      transitHint: 'Direct cab/bus access along Nelson Manickam Road.',
      directionsSteps: [
        'Approach Skywalk Bridge heading west on Nelson Manickam Road.',
        'Enter Tower A visitor gate with your printed appointment slip.',
        'Clear security screening to reach Counter A biometrics lobby.',
      ],
      icon: Icons.flight_takeoff_rounded,
      accentColor: AppColors.navyPrimary,
    ),
    GovernmentOffice(
      id: 'off-education',
      departmentName: 'Department of School & Higher Education',
      officeName: 'District Education & Scholarship Office',
      categoryId: 'education',
      categoryLabel: 'Education',
      address:
          'Room 202, DPI Campus, College Road, Academic Block B',
      landmark: 'Behind Central Public Library',
      contactNumber: '+91 44 2827 5640',
      helplineNumber: '14417 (Student Desk)',
      email: 'helpdesk@scholarships.gov.in',
      workingHoursSummary: 'Mon – Fri • 10:00 AM – 5:30 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '10:00 AM – 5:30 PM'),
        OfficeHourRow(
          days: 'Saturday – Sunday',
          hours: 'Closed',
          isClosed: true,
        ),
        OfficeHourRow(days: 'Public Holidays', hours: 'Closed', isClosed: true),
      ],
      bestVisitTip: 'Carry institution seal/bonafide copies for scholarship desk.',
      counterNote: 'Room 202 (Scholarships) • Academic Records Desk 2',
      latitude: 13.0672,
      longitude: 80.2512,
      transitHint: '5 min walk from College Road bus stop.',
      directionsSteps: [
        'Enter DPI Campus through the College Road main archway.',
        'Walk past the Central Public Library courtyard to Block B.',
        'Take the central staircase to Room 202 on the 2nd floor.',
      ],
      icon: Icons.school_rounded,
      accentColor: AppColors.tealPrimary,
    ),
    GovernmentOffice(
      id: 'off-employment',
      departmentName: 'Labor & Employment Department',
      officeName: 'District Employment & Skill Exchange',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      address:
          'No. 56, Industrial Estate Road, Guindy Civic Hub, First Floor',
      landmark: 'Opposite Guindy Metro Parking',
      contactNumber: '+91 44 2250 1890',
      helplineNumber: '1514 (NCS Career Line)',
      email: 'support@ncs.gov.in',
      workingHoursSummary: 'Mon – Fri • 10:00 AM – 5:15 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '10:00 AM – 5:15 PM'),
        OfficeHourRow(days: 'Saturday', hours: 'Special Job Fairs Only'),
        OfficeHourRow(days: 'Sunday & Holidays', hours: 'Closed', isClosed: true),
      ],
      bestVisitTip: 'Keep 10th/12th/Degree certificates scanned for quick entry.',
      counterNote: 'Registration Hall Desk 1 • Counseling Room (1st Floor)',
      latitude: 13.0067,
      longitude: 80.2206,
      transitHint: '2 min walk from Guindy Metro Station exit.',
      directionsSteps: [
        'Exit Guindy Metro towards Industrial Estate Road.',
        'Cross at the pedestrian signal to Guindy Civic Hub.',
        'Proceed up the ramp to First Floor Registration Hall.',
      ],
      icon: Icons.work_rounded,
      accentColor: AppColors.navyMedium,
    ),
    GovernmentOffice(
      id: 'off-welfare',
      departmentName: 'Social Welfare & Collectorate Facilitation Cell',
      officeName: 'District Welfare & Citizen Scheme Center',
      categoryId: 'welfare',
      categoryLabel: 'Welfare Schemes',
      address:
          'No. 62, Collectorate Complex, Rajaji Salai, Ground Floor Wing A',
      landmark: 'Next to District Treasury Building',
      contactNumber: '+91 44 2522 6100',
      helplineNumber: '1800 11 15555 (Toll-Free)',
      email: 'support@myscheme.gov.in',
      workingHoursSummary: 'Mon – Fri • 9:45 AM – 5:30 PM',
      weeklySchedule: [
        OfficeHourRow(days: 'Mon – Fri', hours: '9:45 AM – 5:30 PM'),
        OfficeHourRow(days: 'Saturday', hours: '10:00 AM – 1:30 PM'),
        OfficeHourRow(days: 'Sunday & Holidays', hours: 'Closed', isClosed: true),
      ],
      bestVisitTip: 'Senior citizens have priority seating at Helpdesk A.',
      counterNote: 'Counter 1 (Pensions) • Room 305 (Housing) • Hospital Kiosk',
      latitude: 13.0956,
      longitude: 80.2912,
      transitHint: 'Accessible via Beach Suburban Station & Rajaji Salai buses.',
      directionsSteps: [
        'Drive along Rajaji Salai past the District Treasury entrance.',
        'Turn left into Collectorate Complex Gate 1.',
        'Wing A Facilitation Cell is directly beside the main portico.',
      ],
      icon: Icons.volunteer_activism_rounded,
      accentColor: AppColors.tealDark,
    ),
  ];

  static GovernmentOffice? forCategory(String categoryId) {
    for (final office in offices) {
      if (office.categoryId == categoryId) return office;
    }
    return null;
  }

  static GovernmentOffice forService(GovernmentService service) =>
      forCategory(service.categoryId) ?? offices.first;

  static List<GovernmentOffice> filter({
    String query = '',
    String? categoryId,
  }) {
    final normalized = query.trim().toLowerCase();
    return offices.where((office) {
      final matchesCategory =
          categoryId == null || office.categoryId == categoryId;
      if (normalized.isEmpty) return matchesCategory;
      final haystack = [
        office.departmentName,
        office.officeName,
        office.categoryLabel,
        office.address,
        office.landmark,
      ].join(' ').toLowerCase();
      return matchesCategory && haystack.contains(normalized);
    }).toList();
  }
}
