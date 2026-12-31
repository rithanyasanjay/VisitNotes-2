import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/government_service.dart';

enum ServiceDurationFilter {
  any('Any time'),
  quick('Under 30 min'),
  standard('30–45 min'),
  extended('45+ min');

  const ServiceDurationFilter(this.label);
  final String label;
}

enum ServiceSortOption {
  relevance('Relevance'),
  nameAsc('Name (A–Z)'),
  fastest('Fastest first'),
  fewestDocs('Fewest docs');

  const ServiceSortOption(this.label);
  final String label;
}

abstract final class GovernmentServicesData {
  static const List<String> popularSearches = [
    'Aadhaar address',
    'New PAN',
    'Birth certificate',
    'Ration card',
    'Passport renewal',
    'Scholarship',
    'Employment',
    'Pension',
  ];
  static const List<ServiceCategory> categories = [
    ServiceCategory(
      id: 'aadhaar',
      name: 'Aadhaar',
      subtitle: 'Update, link, PVC',
      description:
          'Manage Aadhaar enrollment, address or mobile updates, biometric renewal, and PVC card requests.',
      icon: Icons.fingerprint_rounded,
      accentColor: AppColors.navyPrimary,
    ),
    ServiceCategory(
      id: 'pan',
      name: 'PAN',
      subtitle: 'Apply, correct, link',
      description:
          'Apply for a new PAN card, request spelling or photo corrections, reprint lost cards, or link Aadhaar.',
      icon: Icons.credit_card_rounded,
      accentColor: AppColors.tealPrimary,
    ),
    ServiceCategory(
      id: 'certificates',
      name: 'Certificates',
      subtitle: 'Birth, income, civic',
      description:
          'Request official birth, death, income, community, and domicile certificates with verification checklists.',
      icon: Icons.workspace_premium_rounded,
      accentColor: AppColors.tealDark,
    ),
    ServiceCategory(
      id: 'ration_card',
      name: 'Ration Card',
      subtitle: 'Family & smart card',
      description:
          'Handle new smart ration cards, adding or removing family members, address transfers, and reprints.',
      icon: Icons.local_grocery_store_rounded,
      accentColor: AppColors.navyMedium,
    ),
    ServiceCategory(
      id: 'passport',
      name: 'Passport',
      subtitle: 'Fresh, renew, PCC',
      description:
          'Prepare for Passport Seva Kendra visits including new applications, renewals, and police clearance.',
      icon: Icons.flight_takeoff_rounded,
      accentColor: AppColors.navyPrimary,
    ),
    ServiceCategory(
      id: 'education',
      name: 'Education',
      subtitle: 'Scholarships, records',
      description:
          'Track scholarship applications, bonafide verifications, migration certificates, and exam records.',
      icon: Icons.school_rounded,
      accentColor: AppColors.tealPrimary,
    ),
    ServiceCategory(
      id: 'employment',
      name: 'Employment',
      subtitle: 'Registry, skills, jobs',
      description:
          'Visit employment exchanges for registration, skill training enrollment, and career verification services.',
      icon: Icons.work_rounded,
      accentColor: AppColors.navyMedium,
    ),
    ServiceCategory(
      id: 'welfare',
      name: 'Welfare Schemes',
      subtitle: 'Pension, health, aid',
      description:
          'Enroll in social pensions, health coverage cards, housing support, and citizen welfare subsidies.',
      icon: Icons.volunteer_activism_rounded,
      accentColor: AppColors.tealDark,
    ),
  ];

  static const List<GovernmentService> services = [
    // Aadhaar (3)
    GovernmentService(
      id: 'srv-aadhaar-address',
      title: 'Aadhaar Address & Demographic Update',
      department: 'Aadhaar Seva Kendra',
      officeLocation: 'Ground Floor, Counter 1',
      categoryId: 'aadhaar',
      categoryLabel: 'Aadhaar',
      description:
          'Update your residential address, name spelling, or date of birth with verified supporting documents.',
      estimatedTime: '20–30 mins',
      icon: Icons.home_outlined,
      accentColor: AppColors.navyPrimary,
      isPopular: true,
      requiredDocuments: [
        'Existing Aadhaar card copy',
        'Valid address proof (passport, utility bill, or bank passbook)',
        'Linked mobile number for OTP verification',
      ],
    ),
    GovernmentService(
      id: 'srv-aadhaar-mobile',
      title: 'Mobile Number & Email Linking',
      department: 'Aadhaar Seva Kendra',
      officeLocation: 'Public Service Wing, Desk 3',
      categoryId: 'aadhaar',
      categoryLabel: 'Aadhaar',
      description:
          'Link or update your active mobile number and email ID through in-person biometric authentication.',
      estimatedTime: '15–20 mins',
      icon: Icons.phonelink_setup_rounded,
      accentColor: AppColors.tealPrimary,
      requiredDocuments: [
        'Original Aadhaar card or e-Aadhaar',
        'Active mobile phone with new SIM',
        'In-person fingerprint verification',
      ],
    ),
    GovernmentService(
      id: 'srv-aadhaar-biometric',
      title: 'Biometric Update & PVC Card Order',
      department: 'Citizen Enrollment Center',
      officeLocation: 'Biometric Booth 2',
      categoryId: 'aadhaar',
      categoryLabel: 'Aadhaar',
      description:
          'Refresh photograph, fingerprint, or iris records (mandatory updates) and request a durable PVC card.',
      estimatedTime: '25–35 mins',
      icon: Icons.fingerprint_rounded,
      accentColor: AppColors.navyMedium,
      requiredDocuments: [
        'Existing Aadhaar number / card',
        'Parent ID (for minor mandatory update)',
        'Fee receipt for biometric/PVC request',
      ],
    ),

    // PAN (3)
    GovernmentService(
      id: 'srv-pan-new',
      title: 'New PAN Card Application',
      department: 'Income Tax Facilitation Center',
      officeLocation: 'TIN-FC Desk, Window 2',
      categoryId: 'pan',
      categoryLabel: 'PAN',
      description:
          'Apply for a new Permanent Account Number (Form 49A) with identity, address, and DOB verification.',
      estimatedTime: '20–30 mins',
      icon: Icons.credit_card_rounded,
      accentColor: AppColors.tealPrimary,
      isPopular: true,
      requiredDocuments: [
        'Identity proof (Aadhaar, Voter ID, or Passport)',
        'Address proof and date of birth proof',
        'Two recent passport-size photographs',
      ],
    ),
    GovernmentService(
      id: 'srv-pan-correction',
      title: 'PAN Correction & Card Reprint',
      department: 'Income Tax Facilitation Center',
      officeLocation: 'TIN-FC Desk, Window 4',
      categoryId: 'pan',
      categoryLabel: 'PAN',
      description:
          'Fix name, father’s name, DOB, or signature mismatches on an existing PAN card or request a reprint.',
      estimatedTime: '20–35 mins',
      icon: Icons.edit_document,
      accentColor: AppColors.navyPrimary,
      requiredDocuments: [
        'Existing PAN card copy or number',
        'Proof supporting corrected detail',
        'Passport-size photographs (2)',
      ],
    ),
    GovernmentService(
      id: 'srv-pan-aadhaar-link',
      title: 'PAN–Aadhaar Linking Assistance',
      department: 'Taxpayer Service Counter',
      officeLocation: 'Revenue Annex, Counter 6',
      categoryId: 'pan',
      categoryLabel: 'PAN',
      description:
          'Verify linking status, resolve name mismatch errors, and submit penalty challan confirmation.',
      estimatedTime: '15–25 mins',
      icon: Icons.link_rounded,
      accentColor: AppColors.tealDark,
      requiredDocuments: [
        'PAN card and Aadhaar card copies',
        'Registered mobile phone for OTP',
        'Challan payment receipt (if applicable)',
      ],
    ),

    // Certificates (4)
    GovernmentService(
      id: 'srv-cert-birth',
      title: 'Birth & Death Certificate',
      department: 'Municipal Civil Registrar',
      officeLocation: 'City Hall, Room 108',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Obtain certified extracts, name inclusion updates, or delayed registration copies from the registrar.',
      estimatedTime: '25–40 mins',
      icon: Icons.article_rounded,
      accentColor: AppColors.tealDark,
      isPopular: true,
      requiredDocuments: [
        'Hospital discharge or issuance record',
        'Applicant or parent government ID proof',
        'Completed registrar request form',
      ],
    ),
    GovernmentService(
      id: 'srv-cert-income',
      title: 'Income Certificate',
      department: 'Taluk / Revenue Office',
      officeLocation: 'Citizen Desk, Counter 4',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Apply for official annual family income certification required for scholarships and welfare benefits.',
      estimatedTime: '30–45 mins',
      icon: Icons.receipt_long_rounded,
      accentColor: AppColors.navyPrimary,
      requiredDocuments: [
        'Salary slip or self-declaration form',
        'Ration card / family card copy',
        'Applicant Aadhaar and photo',
      ],
    ),
    GovernmentService(
      id: 'srv-cert-community',
      title: 'Community / Caste Certificate',
      department: 'Taluk / Revenue Office',
      officeLocation: 'Citizen Desk, Counter 5',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Submit verification for permanent community or caste certificate issuance and digital signing.',
      estimatedTime: '35–50 mins',
      icon: Icons.verified_user_rounded,
      accentColor: AppColors.tealPrimary,
      requiredDocuments: [
        'Parent or sibling community certificate copy',
        'School transfer certificate showing community',
        'Address and identity proof',
      ],
    ),
    GovernmentService(
      id: 'srv-cert-domicile',
      title: 'Domicile / Nativity Certificate',
      department: 'District Revenue Office',
      officeLocation: 'Verification Cell, Room 112',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Certify state or district residency duration for admissions, employment, and housing schemes.',
      estimatedTime: '30–45 mins',
      icon: Icons.location_city_rounded,
      accentColor: AppColors.navyMedium,
      requiredDocuments: [
        'Continuous residence proof (5+ years)',
        'Birth certificate or school record',
        'Ration card / voter ID copy',
      ],
    ),

    // Ration Card (3)
    GovernmentService(
      id: 'srv-ration-new',
      title: 'New Smart Ration Card',
      department: 'Civil Supplies Department',
      officeLocation: 'Supply Office, Counter 1',
      categoryId: 'ration_card',
      categoryLabel: 'Ration Card',
      description:
          'Apply for a new household smart ration card with family member Aadhaar and gas connection details.',
      estimatedTime: '30–45 mins',
      icon: Icons.local_grocery_store_rounded,
      accentColor: AppColors.navyMedium,
      isPopular: true,
      requiredDocuments: [
        'Aadhaar copies of all family members',
        'Address proof (rental agreement or EB bill)',
        'LPG gas consumer bill copy',
        'Head of family passport photo',
      ],
    ),
    GovernmentService(
      id: 'srv-ration-member',
      title: 'Add / Remove Family Member',
      department: 'Civil Supplies Department',
      officeLocation: 'Supply Office, Counter 2',
      categoryId: 'ration_card',
      categoryLabel: 'Ration Card',
      description:
          'Add newborn/married members or remove shifted members from your existing family ration card.',
      estimatedTime: '20–30 mins',
      icon: Icons.group_add_rounded,
      accentColor: AppColors.tealPrimary,
      requiredDocuments: [
        'Existing smart ration card copy',
        'Birth, marriage, or death certificate',
        'Member Aadhaar card copy',
      ],
    ),
    GovernmentService(
      id: 'srv-ration-transfer',
      title: 'Address Change & Duplicate Card',
      department: 'Civil Supplies Department',
      officeLocation: 'Public Distribution Desk 3',
      categoryId: 'ration_card',
      categoryLabel: 'Ration Card',
      description:
          'Transfer your fair-price shop jurisdiction or request a replacement smart card for damaged/lost cards.',
      estimatedTime: '20–30 mins',
      icon: Icons.sync_alt_rounded,
      accentColor: AppColors.navyPrimary,
      requiredDocuments: [
        'Existing card number / copy',
        'New residential address proof',
        'Registered mobile OTP confirmation',
      ],
    ),

    // Passport (3)
    GovernmentService(
      id: 'srv-passport-fresh',
      title: 'Fresh Passport Application',
      department: 'Regional Passport Office',
      officeLocation: 'Passport Seva Kendra, Counter 2',
      categoryId: 'passport',
      categoryLabel: 'Passport',
      description:
          'Complete document verification, photo capture, and biometrics for a new Indian passport.',
      estimatedTime: '45–60 mins',
      icon: Icons.flight_takeoff_rounded,
      accentColor: AppColors.navyPrimary,
      isPopular: true,
      requiredDocuments: [
        'Online appointment confirmation slip',
        'Original DOB proof (birth cert / 10th marksheet)',
        'Current address proof & Aadhaar / PAN',
      ],
    ),
    GovernmentService(
      id: 'srv-passport-renew',
      title: 'Passport Renewal & Re-issue',
      department: 'Regional Passport Office',
      officeLocation: 'Passport Seva Kendra, Counter 4',
      categoryId: 'passport',
      categoryLabel: 'Passport',
      description:
          'Renew expiring booklets, update address/spouse name, or apply for extra pages on short notice.',
      estimatedTime: '40–55 mins',
      icon: Icons.autorenew_rounded,
      accentColor: AppColors.tealPrimary,
      requiredDocuments: [
        'Original old passport + self-attested copies',
        'Appointment confirmation slip',
        'Updated address/spouse proof (if changed)',
      ],
    ),
    GovernmentService(
      id: 'srv-passport-pcc',
      title: 'Police Clearance Certificate (PCC)',
      department: 'Regional Passport Office',
      officeLocation: 'Verification Bay 1',
      categoryId: 'passport',
      categoryLabel: 'Passport',
      description:
          'Obtain official police clearance documentation required for overseas employment or long-stay visas.',
      estimatedTime: '30–45 mins',
      icon: Icons.shield_rounded,
      accentColor: AppColors.tealDark,
      requiredDocuments: [
        'Valid passport original & photocopy',
        'Current address proof document',
        'Purpose letter / visa checklist copy',
      ],
    ),

    // Education (3)
    GovernmentService(
      id: 'srv-edu-scholarship',
      title: 'Government Scholarship Verification',
      department: 'District Education Office',
      officeLocation: 'Scholarship Cell, Room 202',
      categoryId: 'education',
      categoryLabel: 'Education',
      description:
          'Submit institute-verified documents for pre-matric, post-matric, or merit scholarship disbursement.',
      estimatedTime: '25–40 mins',
      icon: Icons.school_rounded,
      accentColor: AppColors.tealPrimary,
      isPopular: true,
      requiredDocuments: [
        'Bonafide & fee receipt from institution',
        'Income & community certificate copies',
        'Student bank passbook & Aadhaar copy',
      ],
    ),
    GovernmentService(
      id: 'srv-edu-records',
      title: 'Duplicate Marksheet & Migration',
      department: 'State Examination Board Desk',
      officeLocation: 'Academic Records Wing, Desk 2',
      categoryId: 'education',
      categoryLabel: 'Education',
      description:
          'Request certified duplicate marksheets, migration certificates, or name correction endorsements.',
      estimatedTime: '30–45 mins',
      icon: Icons.menu_book_rounded,
      accentColor: AppColors.navyPrimary,
      requiredDocuments: [
        'Hall ticket / register number details',
        'Signed application form & fee challan',
        'Government photo ID proof',
      ],
    ),
    GovernmentService(
      id: 'srv-edu-hostel',
      title: 'Hostel & Fee Reimbursement Desk',
      department: 'Backward Classes & Welfare Wing',
      officeLocation: 'Student Support Counter 3',
      categoryId: 'education',
      categoryLabel: 'Education',
      description:
          'Apply for government student hostel admission, renewal, or tuition fee reimbursement checks.',
      estimatedTime: '20–35 mins',
      icon: Icons.apartment_rounded,
      accentColor: AppColors.navyMedium,
      requiredDocuments: [
        'Admission allotment order copy',
        'Previous semester attendance/marksheet',
        'Income certificate & bank details',
      ],
    ),

    // Employment (3)
    GovernmentService(
      id: 'srv-emp-registry',
      title: 'Employment Exchange Registration',
      department: 'District Employment Office',
      officeLocation: 'Registration Hall, Desk 1',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      description:
          'Register educational qualifications, renew seniority card, or update new certifications.',
      estimatedTime: '20–30 mins',
      icon: Icons.work_rounded,
      accentColor: AppColors.navyMedium,
      isPopular: true,
      requiredDocuments: [
        'Educational qualification certificates',
        'Aadhaar card & residence proof',
        'Existing employment card (for renewal)',
      ],
    ),
    GovernmentService(
      id: 'srv-emp-skill',
      title: 'Skill Training & Youth Placement',
      department: 'Skill Development Corporation',
      officeLocation: 'Counseling Room, First Floor',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      description:
          'Enroll in free certified technical, digital, or trade courses with job fair placement assistance.',
      estimatedTime: '25–35 mins',
      icon: Icons.engineering_rounded,
      accentColor: AppColors.tealPrimary,
      requiredDocuments: [
        'Age and education proof copy',
        'Aadhaar & active mobile number',
        'Passport-size photograph (1)',
      ],
    ),
    GovernmentService(
      id: 'srv-emp-allowance',
      title: 'Unemployment Allowance Claim',
      department: 'Labor & Employment Department',
      officeLocation: 'Benefit Counter 4',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      description:
          'Verify eligibility and submit quarterly self-declaration for eligible registered jobseekers.',
      estimatedTime: '20–30 mins',
      icon: Icons.account_balance_wallet_rounded,
      accentColor: AppColors.tealDark,
      requiredDocuments: [
        'Active employment exchange card',
        'Bank passbook linked to Aadhaar',
        'Self-declaration & income certificate',
      ],
    ),

    // Welfare Schemes (3)
    GovernmentService(
      id: 'srv-welfare-pension',
      title: 'Senior Citizen & Widow Pension',
      department: 'Social Welfare Department',
      officeLocation: 'Welfare Facilitation Cell, Counter 1',
      categoryId: 'welfare',
      categoryLabel: 'Welfare Schemes',
      description:
          'Apply for monthly social security pensions, life certificate renewals, or bank account updates.',
      estimatedTime: '25–40 mins',
      icon: Icons.volunteer_activism_rounded,
      accentColor: AppColors.tealDark,
      isPopular: true,
      requiredDocuments: [
        'Age proof / relevant eligibility certificate',
        'Aadhaar & ration card copy',
        'Bank passbook front page copy',
      ],
    ),
    GovernmentService(
      id: 'srv-welfare-health',
      title: 'Health Insurance Smart Card',
      department: 'State Health Agency Desk',
      officeLocation: 'District Hospital Kiosk, Gate 2',
      categoryId: 'welfare',
      categoryLabel: 'Welfare Schemes',
      description:
          'Verify family eligibility and enroll for cashless hospital coverage under public health schemes.',
      estimatedTime: '20–35 mins',
      icon: Icons.health_and_safety_rounded,
      accentColor: AppColors.tealPrimary,
      requiredDocuments: [
        'Ration card / family ID card',
        'Aadhaar cards of enrolled members',
        'Income certificate (if requested)',
      ],
    ),
    GovernmentService(
      id: 'srv-welfare-housing',
      title: 'Housing & Subsidy Assistance',
      department: 'Urban / Rural Housing Cell',
      officeLocation: 'Scheme Desk, Room 305',
      categoryId: 'welfare',
      categoryLabel: 'Welfare Schemes',
      description:
          'Check subsidy eligibility, submit site inspection proofs, or track installment approvals.',
      estimatedTime: '30–45 mins',
      icon: Icons.cottage_rounded,
      accentColor: AppColors.navyPrimary,
      requiredDocuments: [
        'Land/ownership or allotment document',
        'Income & family ID verification',
        'Bank account & Aadhaar copies',
      ],
    ),
  ];

  static int countForCategory(String categoryId) =>
      services.where((service) => service.categoryId == categoryId).length;

  static List<GovernmentService> byCategory(String categoryId) =>
      services.where((service) => service.categoryId == categoryId).toList();

  static int _minMinutes(String estimatedTime) {
    final match = RegExp(r'\d+').firstMatch(estimatedTime);
    return match == null ? 30 : int.parse(match.group(0)!);
  }

  static int _maxMinutes(String estimatedTime) {
    final matches = RegExp(r'\d+').allMatches(estimatedTime).toList();
    if (matches.isEmpty) return 30;
    return int.parse(matches.last.group(0)!);
  }

  static bool matchesDuration(
    GovernmentService service,
    ServiceDurationFilter duration,
  ) {
    final minMins = _minMinutes(service.estimatedTime);
    final maxMins = _maxMinutes(service.estimatedTime);
    switch (duration) {
      case ServiceDurationFilter.any:
        return true;
      case ServiceDurationFilter.quick:
        return maxMins <= 30;
      case ServiceDurationFilter.standard:
        return minMins <= 45 && maxMins >= 30;
      case ServiceDurationFilter.extended:
        return maxMins > 45;
    }
  }

  static List<String> suggestionsFor(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return popularSearches;

    final matches = <String>{};
    for (final category in categories) {
      if (category.name.toLowerCase().contains(normalized)) {
        matches.add(category.name);
      }
    }
    for (final service in services) {
      if (service.title.toLowerCase().contains(normalized)) {
        matches.add(service.title);
      } else if (service.department.toLowerCase().contains(normalized)) {
        matches.add(service.department);
      }
    }
    return matches.take(6).toList();
  }

  static List<GovernmentService> filter({
    String query = '',
    String? categoryId,
    bool popularOnly = false,
    ServiceDurationFilter duration = ServiceDurationFilter.any,
    ServiceSortOption sortBy = ServiceSortOption.relevance,
  }) {
    final normalized = query.trim().toLowerCase();
    final tokens = normalized
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();

    final results = services.where((service) {
      final matchesCategory =
          categoryId == null || service.categoryId == categoryId;
      final matchesPopular = !popularOnly || service.isPopular;
      final matchesTime = matchesDuration(service, duration);

      if (tokens.isEmpty) {
        return matchesCategory && matchesPopular && matchesTime;
      }

      final haystack = [
        service.title,
        service.department,
        service.categoryLabel,
        service.officeLocation,
        service.description,
      ].join(' ').toLowerCase();

      final matchesQuery = tokens.every(haystack.contains);
      return matchesCategory && matchesPopular && matchesTime && matchesQuery;
    }).toList();

    switch (sortBy) {
      case ServiceSortOption.relevance:
        if (normalized.isNotEmpty) {
          results.sort((a, b) {
            final aTitle = a.title.toLowerCase().contains(normalized) ? 0 : 1;
            final bTitle = b.title.toLowerCase().contains(normalized) ? 0 : 1;
            if (aTitle != bTitle) return aTitle.compareTo(bTitle);
            final aCat =
                a.categoryLabel.toLowerCase().contains(normalized) ? 0 : 1;
            final bCat =
                b.categoryLabel.toLowerCase().contains(normalized) ? 0 : 1;
            if (aCat != bCat) return aCat.compareTo(bCat);
            return (b.isPopular ? 1 : 0).compareTo(a.isPopular ? 1 : 0);
          });
        }
        break;
      case ServiceSortOption.nameAsc:
        results.sort((a, b) => a.title.compareTo(b.title));
        break;
      case ServiceSortOption.fastest:
        results.sort(
          (a, b) => _maxMinutes(a.estimatedTime)
              .compareTo(_maxMinutes(b.estimatedTime)),
        );
        break;
      case ServiceSortOption.fewestDocs:
        results.sort(
          (a, b) =>
              a.requiredDocuments.length.compareTo(b.requiredDocuments.length),
        );
        break;
    }

    return results;
  }
}
