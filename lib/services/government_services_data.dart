import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/government_service.dart';

abstract final class GovernmentServicesData {
  static const List<ServiceCategory> categories = [
    ServiceCategory(
      id: 'identity',
      name: 'Identity & IDs',
      subtitle: 'ID cards, passports',
      icon: Icons.badge_rounded,
      accentColor: AppColors.navyPrimary,
      serviceCount: 3,
    ),
    ServiceCategory(
      id: 'certificates',
      name: 'Certificates',
      subtitle: 'Birth, income, civic',
      icon: Icons.workspace_premium_rounded,
      accentColor: AppColors.tealPrimary,
      serviceCount: 2,
    ),
    ServiceCategory(
      id: 'transport',
      name: 'Transport & RTO',
      subtitle: 'License, vehicle RC',
      icon: Icons.directions_car_rounded,
      accentColor: AppColors.tealDark,
      serviceCount: 1,
    ),
    ServiceCategory(
      id: 'property',
      name: 'Land & Tax',
      subtitle: 'Property, records',
      icon: Icons.home_work_rounded,
      accentColor: AppColors.navyMedium,
      serviceCount: 1,
    ),
    ServiceCategory(
      id: 'welfare',
      name: 'Food & Welfare',
      subtitle: 'Ration, subsidies',
      icon: Icons.volunteer_activism_rounded,
      accentColor: AppColors.tealPrimary,
      serviceCount: 1,
    ),
    ServiceCategory(
      id: 'municipal',
      name: 'Civic Services',
      subtitle: 'Water, permits, desk',
      icon: Icons.account_balance_rounded,
      accentColor: AppColors.navyPrimary,
      serviceCount: 2,
    ),
  ];

  static const List<GovernmentService> services = [
    GovernmentService(
      id: 'srv-passport',
      title: 'Passport Application & Renewal',
      department: 'Regional Passport Office',
      officeLocation: 'Passport Seva Kendra, Counter 2',
      categoryId: 'identity',
      categoryLabel: 'Identity & IDs',
      description:
          'Submit fresh passport applications, renew expiring passports, or verify police clearance documents.',
      estimatedTime: '45–60 mins',
      icon: Icons.flight_takeoff_rounded,
      accentColor: AppColors.navyPrimary,
      isPopular: true,
      requiredDocuments: [
        'Original Government ID proof',
        'Current address proof (utility bill or bank passbook)',
        'Date of birth proof',
        'Appointment confirmation slip',
      ],
    ),
    GovernmentService(
      id: 'srv-id-update',
      title: 'National ID / Address Update',
      department: 'Citizen Enrollment Center',
      officeLocation: 'Ground Floor, Public Service Wing',
      categoryId: 'identity',
      categoryLabel: 'Identity & IDs',
      description:
          'Update mobile number, residential address, photograph, or biometric verification details.',
      estimatedTime: '20–30 mins',
      icon: Icons.fingerprint_rounded,
      accentColor: AppColors.tealPrimary,
      isPopular: true,
      requiredDocuments: [
        'Existing ID card copy',
        'Supporting address proof document',
        'Linked active mobile phone for OTP',
      ],
    ),
    GovernmentService(
      id: 'srv-birth-cert',
      title: 'Birth & Death Certificate',
      department: 'Municipal Civil Registrar',
      officeLocation: 'City Hall, Room 108',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Request certified copies, name corrections, or delayed registration records from the civic registrar.',
      estimatedTime: '25–40 mins',
      icon: Icons.article_rounded,
      accentColor: AppColors.tealDark,
      isPopular: true,
      requiredDocuments: [
        'Hospital discharge or issuance record',
        'Parents or applicant ID proof',
        'Completed application form',
      ],
    ),
    GovernmentService(
      id: 'srv-driving-license',
      title: 'Driving License & Vehicle RC',
      department: 'Transport Department (RTO)',
      officeLocation: 'Regional Transport Office, Bay 3',
      categoryId: 'transport',
      categoryLabel: 'Transport & RTO',
      description:
          'Handle learner permits, license renewals, ownership transfer, or duplicate RC requests.',
      estimatedTime: '40–75 mins',
      icon: Icons.directions_car_filled_rounded,
      accentColor: AppColors.navyMedium,
      isPopular: true,
      requiredDocuments: [
        'Existing license or learner slip',
        'Valid address and age proof',
        'Vehicle insurance & emission certificate',
        'Passport-size photographs (2)',
      ],
    ),
    GovernmentService(
      id: 'srv-property-tax',
      title: 'Property Tax & Land Record',
      department: 'Revenue & Municipal Office',
      officeLocation: 'Revenue Block, Window 5',
      categoryId: 'property',
      categoryLabel: 'Land & Tax',
      description:
          'Pay annual property tax, request encumbrance extracts, or verify mutation and title records.',
      estimatedTime: '30–45 mins',
      icon: Icons.real_estate_agent_rounded,
      accentColor: AppColors.navyPrimary,
      isPopular: true,
      requiredDocuments: [
        'Previous tax receipt or assessment number',
        'Property deed / ownership copy',
        'Owner government ID proof',
      ],
    ),
    GovernmentService(
      id: 'srv-income-cert',
      title: 'Income & Community Certificate',
      department: 'Taluk / Revenue Office',
      officeLocation: 'Citizen Desk, Counter 4',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Apply for official income, domicile, or community verification certificates for education and benefits.',
      estimatedTime: '30–50 mins',
      icon: Icons.verified_user_rounded,
      accentColor: AppColors.tealPrimary,
      isPopular: true,
      requiredDocuments: [
        'Salary slip or self-declaration proof',
        'Address and family card copy',
        'Applicant photo ID proof',
      ],
    ),
    GovernmentService(
      id: 'srv-ration-card',
      title: 'Ration Card & Family Update',
      department: 'Civil Supplies Department',
      officeLocation: 'Supply Office, Counter 1',
      categoryId: 'welfare',
      categoryLabel: 'Food & Welfare',
      description:
          'Add or remove family members, transfer jurisdiction, or request a duplicate smart family card.',
      estimatedTime: '25–35 mins',
      icon: Icons.groups_rounded,
      accentColor: AppColors.tealDark,
      isPopular: false,
      requiredDocuments: [
        'Existing ration card copy',
        'Proof of new family member (birth/marriage)',
        'Address proof document',
      ],
    ),
    GovernmentService(
      id: 'srv-voter-id',
      title: 'Voter ID Enrollment & Correction',
      department: 'Election Commission Office',
      officeLocation: 'Civic Annex, Room 204',
      categoryId: 'identity',
      categoryLabel: 'Identity & IDs',
      description:
          'Register as a new voter, correct spelling details, or shift constituency address.',
      estimatedTime: '20–30 mins',
      icon: Icons.how_to_vote_rounded,
      accentColor: AppColors.navyMedium,
      isPopular: false,
      requiredDocuments: [
        'Age proof document',
        'Residential address proof',
        'Passport-size photograph (1)',
      ],
    ),
    GovernmentService(
      id: 'srv-water-permit',
      title: 'Water Connection & Trade Permit',
      department: 'Municipal Corporation',
      officeLocation: 'Utility Wing, Desk 7',
      categoryId: 'municipal',
      categoryLabel: 'Civic Services',
      description:
          'Request new residential water connections, meter inspections, or local business license renewals.',
      estimatedTime: '35–50 mins',
      icon: Icons.water_drop_rounded,
      accentColor: AppColors.tealPrimary,
      isPopular: false,
      requiredDocuments: [
        'Property tax receipt',
        'Site layout or shop rental agreement',
        'Applicant ID proof',
      ],
    ),
    GovernmentService(
      id: 'srv-grievance',
      title: 'Public Grievance & Status Desk',
      department: 'Collectorate Facilitation Cell',
      officeLocation: 'Main Secretariat, Helpdesk A',
      categoryId: 'municipal',
      categoryLabel: 'Civic Services',
      description:
          'File citizen service complaints, track pending petitions, and follow up with department officers.',
      estimatedTime: '15–25 mins',
      icon: Icons.support_agent_rounded,
      accentColor: AppColors.navyPrimary,
      isPopular: false,
      requiredDocuments: [
        'Petition / grievance summary copy',
        'Previous reference or token number',
        'Applicant contact ID',
      ],
    ),
  ];

  static List<GovernmentService> filter({
    String query = '',
    String? categoryId,
    bool popularOnly = false,
  }) {
    final normalized = query.trim().toLowerCase();
    return services.where((service) {
      final matchesCategory =
          categoryId == null || service.categoryId == categoryId;
      final matchesPopular = !popularOnly || service.isPopular;
      final matchesQuery = normalized.isEmpty ||
          service.title.toLowerCase().contains(normalized) ||
          service.department.toLowerCase().contains(normalized) ||
          service.categoryLabel.toLowerCase().contains(normalized) ||
          service.description.toLowerCase().contains(normalized);
      return matchesCategory && matchesPopular && matchesQuery;
    }).toList();
  }
}
