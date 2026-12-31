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
          'Update your residential address, name spelling, gender, or date of birth with verified supporting documents at an authorized Aadhaar Seva Kendra.',
      estimatedTime: '20–30 mins',
      icon: Icons.home_outlined,
      accentColor: AppColors.navyPrimary,
      isPopular: true,
      eligibility: [
        'Indian resident holding a valid 12-digit Aadhaar number.',
        'Must carry original supporting document matching the updated detail.',
        'Update limits apply for name and date of birth changes.',
      ],
      requiredDocuments: [
        'Existing Aadhaar card copy',
        'Valid address proof (passport, utility bill, or bank passbook)',
        'Linked mobile number for OTP verification',
      ],
      applicationSteps: [
        'Book an appointment slot online or collect a token at the kiosk.',
        'Fill the Aadhaar update form with the exact spelling from your proof.',
        'Hand over original documents for scanning and officer verification.',
        'Complete fingerprint or iris authentication and pay the update fee.',
        'Collect the URN acknowledgement slip to track status online.',
      ],
      feeSummary: '₹50 per update request',
      feeNotes: 'Official UIDAI demographic update fee (cash or UPI at desk).',
      officialWebsite: 'https://uidai.gov.in',
    ),
    GovernmentService(
      id: 'srv-aadhaar-mobile',
      title: 'Mobile Number & Email Linking',
      department: 'Aadhaar Seva Kendra',
      officeLocation: 'Public Service Wing, Desk 3',
      categoryId: 'aadhaar',
      categoryLabel: 'Aadhaar',
      description:
          'Link or update your active mobile number and email ID through mandatory in-person biometric authentication for OTP-based services.',
      estimatedTime: '15–20 mins',
      icon: Icons.phonelink_setup_rounded,
      accentColor: AppColors.tealPrimary,
      eligibility: [
        'Any Aadhaar holder wishing to register or change a mobile number/email.',
        'In-person visit is mandatory because OTP authentication requires biometrics.',
      ],
      requiredDocuments: [
        'Original Aadhaar card or e-Aadhaar',
        'Active mobile phone with new SIM',
        'In-person fingerprint verification',
      ],
      applicationSteps: [
        'Visit the nearest Aadhaar Seva Kendra with your active phone.',
        'Request the mobile/email update token at the reception desk.',
        'Verify your identity using fingerprint or iris scan.',
        'Confirm the new number and email displayed on the operator screen.',
        'Pay the fee and retain the acknowledgement slip with your URN.',
      ],
      feeSummary: '₹50 flat fee',
      feeNotes: 'No additional document fee required for mobile/email linking.',
      officialWebsite: 'https://myaadhaar.uidai.gov.in',
    ),
    GovernmentService(
      id: 'srv-aadhaar-biometric',
      title: 'Biometric Update & PVC Card Order',
      department: 'Citizen Enrollment Center',
      officeLocation: 'Biometric Booth 2',
      categoryId: 'aadhaar',
      categoryLabel: 'Aadhaar',
      description:
          'Refresh photograph, fingerprint, or iris records (mandatory updates at ages 5 and 15) and request a durable tamper-resistant PVC card.',
      estimatedTime: '25–35 mins',
      icon: Icons.fingerprint_rounded,
      accentColor: AppColors.navyMedium,
      eligibility: [
        'All Aadhaar holders needing photo or biometric renewal.',
        'Children reaching age 5 or 15 qualify for free mandatory updates.',
        'PVC card requests are open to any resident with a valid Aadhaar number.',
      ],
      requiredDocuments: [
        'Existing Aadhaar number / card',
        'Parent ID (for minor mandatory update)',
        'Fee receipt for biometric/PVC request',
      ],
      applicationSteps: [
        'Check whether your update qualifies under the free age-band update.',
        'Capture fresh photograph, fingerprints, and iris scan at the booth.',
        'Review captured details on screen before final submission.',
        'Request a PVC card dispatch via Speed Post if needed.',
        'Save the receipt with update number for online tracking.',
      ],
      feeSummary: '₹100 biometric (Free at ages 5 & 15) • ₹50 PVC card',
      feeNotes: 'PVC card is delivered by Speed Post to the registered address.',
      officialWebsite: 'https://myaadhaar.uidai.gov.in',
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
          'Apply for a new Permanent Account Number (Form 49A) with identity, address, and date of birth verification for banking and tax filings.',
      estimatedTime: '20–30 mins',
      icon: Icons.credit_card_rounded,
      accentColor: AppColors.tealPrimary,
      isPopular: true,
      eligibility: [
        'Indian citizens, minors (via guardian), HUFs, and registered entities.',
        'Applicant must not already hold an active PAN number.',
      ],
      requiredDocuments: [
        'Identity proof (Aadhaar, Voter ID, or Passport)',
        'Address proof and date of birth proof',
        'Two recent passport-size photographs',
      ],
      applicationSteps: [
        'Collect or download Form 49A and enter details matching your ID proof.',
        'Paste two photographs and sign cleanly inside the designated boxes.',
        'Submit the form and self-attested copies at the TIN-FC counter.',
        'Pay the processing fee and receive your 15-digit acknowledgement number.',
        'Track card dispatch online or download the e-PAN once allotted.',
      ],
      feeSummary: '₹107 (Domestic physical + e-PAN) • ₹72 (e-PAN only)',
      feeNotes: 'Higher fee applies for dispatch to foreign communication addresses.',
      officialWebsite: 'https://www.incometax.gov.in',
    ),
    GovernmentService(
      id: 'srv-pan-correction',
      title: 'PAN Correction & Card Reprint',
      department: 'Income Tax Facilitation Center',
      officeLocation: 'TIN-FC Desk, Window 4',
      categoryId: 'pan',
      categoryLabel: 'PAN',
      description:
          'Fix name, father’s name, date of birth, photo, or signature mismatches on an existing PAN card or request a replacement card reprint.',
      estimatedTime: '20–35 mins',
      icon: Icons.edit_document,
      accentColor: AppColors.navyPrimary,
      eligibility: [
        'Existing PAN card holders with incorrect details or lost/damaged cards.',
        'Must attach valid documentary proof for every field marked for change.',
      ],
      requiredDocuments: [
        'Existing PAN card copy or number',
        'Proof supporting corrected detail',
        'Passport-size photographs (2)',
      ],
      applicationSteps: [
        'Fill the Changes/Correction in PAN Data request form.',
        'Tick only the specific boxes for fields requiring updates.',
        'Attach self-attested proof copies supporting the corrections.',
        'Submit at the counter, pay the fee, and keep the acknowledgement slip.',
        'Receive updated e-PAN by email followed by physical card delivery.',
      ],
      feeSummary: '₹107 (Indian dispatch) • ₹50 (Reprint without changes)',
      feeNotes: 'Instant e-PAN updates require Aadhaar e-KYC OTP verification.',
      officialWebsite: 'https://www.onlineservices.nsdl.com',
    ),
    GovernmentService(
      id: 'srv-pan-aadhaar-link',
      title: 'PAN–Aadhaar Linking Assistance',
      department: 'Taxpayer Service Counter',
      officeLocation: 'Revenue Annex, Counter 6',
      categoryId: 'pan',
      categoryLabel: 'PAN',
      description:
          'Verify PAN–Aadhaar linking status, resolve name or date-of-birth mismatch errors, and submit late fee challan confirmation.',
      estimatedTime: '15–25 mins',
      icon: Icons.link_rounded,
      accentColor: AppColors.tealDark,
      eligibility: [
        'Every individual allotted a PAN who holds a valid Aadhaar number.',
        'Exempt categories include specified non-residents and senior citizens (80+).',
      ],
      requiredDocuments: [
        'PAN card and Aadhaar card copies',
        'Registered mobile phone for OTP',
        'Challan payment receipt (if applicable)',
      ],
      applicationSteps: [
        'Check existing link status using PAN and Aadhaar numbers.',
        'Compare exact name spelling and DOB on both documents.',
        'Generate and pay the applicable e-Pay Tax challan if not linked.',
        'Submit the Link Aadhaar request once payment reflects on the portal.',
        'Re-check link status after 4–5 working days for confirmation.',
      ],
      feeSummary: 'Up to ₹1,000 (Applicable late linking fee)',
      feeNotes: 'Confirm exact exemption/fee status directly on the Income Tax portal.',
      officialWebsite: 'https://www.incometax.gov.in',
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
          'Obtain certified birth or death extracts, child name inclusion updates, or delayed registration copies from the municipal civil registrar.',
      estimatedTime: '25–40 mins',
      icon: Icons.article_rounded,
      accentColor: AppColors.tealDark,
      isPopular: true,
      eligibility: [
        'Parents, immediate family members, or authorized legal representatives.',
        'Events must have occurred within the municipal registrar jurisdiction.',
      ],
      requiredDocuments: [
        'Hospital discharge or issuance record',
        'Applicant or parent government ID proof',
        'Completed registrar request form',
      ],
      applicationSteps: [
        'Confirm registration date and hospital/ward record number.',
        'Submit the certified copy or name-inclusion form at Room 108.',
        'Verify draft details carefully before final printing.',
        'Pay the statutory copy fee at the municipal treasury window.',
        'Download the digitally signed PDF or collect the stamped extract.',
      ],
      feeSummary: '₹20 – ₹100 (Varies by delay & copy count)',
      feeNotes: 'Free registration if reported within 21 days in most states.',
      officialWebsite: 'https://crsorgi.gov.in',
    ),
    GovernmentService(
      id: 'srv-cert-income',
      title: 'Income Certificate',
      department: 'Taluk / Revenue Office',
      officeLocation: 'Citizen Desk, Counter 4',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Apply for an official annual family income certificate required for scholarships, fee concessions, housing aid, and welfare schemes.',
      estimatedTime: '30–45 mins',
      icon: Icons.receipt_long_rounded,
      accentColor: AppColors.navyPrimary,
      eligibility: [
        'Residents of the respective taluk/district needing official income proof.',
        'Income declarations must include all earning family members.',
      ],
      requiredDocuments: [
        'Salary slip or self-declaration form',
        'Ration card / family card copy',
        'Applicant Aadhaar and photo',
      ],
      applicationSteps: [
        'Gather income proofs for all adult earning members in the household.',
        'Submit the application via e-District kiosk or Counter 4.',
        'Allow field verification by the Village Administrative Officer/Revenue Inspector.',
        'Track approval status using the application reference number.',
        'Download the signed certificate from the e-District portal.',
      ],
      feeSummary: '₹60 (e-District service charge)',
      feeNotes: 'Valid for 1 financial year unless stated otherwise by the state.',
      officialWebsite: 'https://edistrict.gov.in',
    ),
    GovernmentService(
      id: 'srv-cert-community',
      title: 'Community / Caste Certificate',
      department: 'Taluk / Revenue Office',
      officeLocation: 'Citizen Desk, Counter 5',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Submit verification for permanent community or caste certificate issuance, digital signing, and re-verification for admissions or jobs.',
      estimatedTime: '35–50 mins',
      icon: Icons.verified_user_rounded,
      accentColor: AppColors.tealPrimary,
      eligibility: [
        'Permanent residents belonging to a recognized community category.',
        'Parent or close blood relative proof speeds up verification.',
      ],
      requiredDocuments: [
        'Parent or sibling community certificate copy',
        'School transfer certificate showing community',
        'Address and identity proof',
      ],
      applicationSteps: [
        'Verify applicant family records and parent certificate copies.',
        'File the online/kiosk application with scanned supporting proofs.',
        'Complete local revenue inquiry and acknowledgement sign-off.',
        'Monitor approval workflow (VAO → Revenue Inspector → Tahsildar).',
        'Download the QR-verified digital certificate upon approval.',
      ],
      feeSummary: '₹60 (Service center fee)',
      feeNotes: 'Permanent certificates typically do not require annual renewal.',
      officialWebsite: 'https://edistrict.gov.in',
    ),
    GovernmentService(
      id: 'srv-cert-domicile',
      title: 'Domicile / Nativity Certificate',
      department: 'District Revenue Office',
      officeLocation: 'Verification Cell, Room 112',
      categoryId: 'certificates',
      categoryLabel: 'Certificates',
      description:
          'Certify state or district residency duration for higher-education quotas, government recruitment, and regional welfare schemes.',
      estimatedTime: '30–45 mins',
      icon: Icons.location_city_rounded,
      accentColor: AppColors.navyMedium,
      eligibility: [
        'Residents living continuously in the state/district for the required period.',
        'Birth-based nativity applicants may submit local school/birth records.',
      ],
      requiredDocuments: [
        'Continuous residence proof (5+ years)',
        'Birth certificate or school record',
        'Ration card / voter ID copy',
      ],
      applicationSteps: [
        'Compile sequential address proofs covering the required duration.',
        'Submit the nativity/domicile form at Room 112 or e-District center.',
        'Complete officer verification and retain the receipt number.',
        'Receive SMS confirmation once digitally signed.',
        'Save a printed copy and digital PDF for future applications.',
      ],
      feeSummary: '₹60 (Typical e-District fee)',
      feeNotes: 'Minimum residency duration varies slightly by state rules.',
      officialWebsite: 'https://edistrict.gov.in',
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
          'Apply for a new household smart ration card with family member Aadhaar verification, address proof, and LPG gas connection details.',
      estimatedTime: '30–45 mins',
      icon: Icons.local_grocery_store_rounded,
      accentColor: AppColors.navyMedium,
      isPopular: true,
      eligibility: [
        'Resident households not currently enrolled on another active ration card.',
        'Valid address proof inside the supply office jurisdiction.',
      ],
      requiredDocuments: [
        'Aadhaar copies of all family members',
        'Address proof (rental agreement or EB bill)',
        'LPG gas consumer bill copy',
        'Head of family passport photo',
      ],
      applicationSteps: [
        'Ensure family members are not listed on any parent/previous card.',
        'Submit the household enrollment application with LPG details.',
        'Await field inspection by the Civil Supplies officer if required.',
        'Track approval status using the reference number via SMS.',
        'Collect the printed smart card from the Taluk Supply Office.',
      ],
      feeSummary: 'Free application (Nominal card fee in some states)',
      feeNotes: 'Smart card replacement charges apply only for re-issues.',
      officialWebsite: 'https://nfsa.gov.in',
    ),
    GovernmentService(
      id: 'srv-ration-member',
      title: 'Add / Remove Family Member',
      department: 'Civil Supplies Department',
      officeLocation: 'Supply Office, Counter 2',
      categoryId: 'ration_card',
      categoryLabel: 'Ration Card',
      description:
          'Add a newborn or newly married member, or remove shifted/deceased members from your existing household smart ration card.',
      estimatedTime: '20–30 mins',
      icon: Icons.group_add_rounded,
      accentColor: AppColors.tealPrimary,
      eligibility: [
        'Active smart ration card holders updating household membership.',
        'Supporting civil certificate (birth, marriage, or death) is mandatory.',
      ],
      requiredDocuments: [
        'Existing smart ration card copy',
        'Birth, marriage, or death certificate',
        'Member Aadhaar card copy',
      ],
      applicationSteps: [
        'Select Add Member or Remove Member request at Counter 2.',
        'Upload/submit the civil certificate alongside the member’s Aadhaar.',
        'Confirm updated family names and relationship labels.',
        'Save the reference ID for online approval tracking.',
        'Verify the updated e-Ration card after approval.',
      ],
      feeSummary: 'Free (Online / CSC nominal fee may apply)',
      feeNotes: 'Approved member changes update automatically on the smart card.',
      officialWebsite: 'https://nfsa.gov.in',
    ),
    GovernmentService(
      id: 'srv-ration-transfer',
      title: 'Address Change & Duplicate Card',
      department: 'Civil Supplies Department',
      officeLocation: 'Public Distribution Desk 3',
      categoryId: 'ration_card',
      categoryLabel: 'Ration Card',
      description:
          'Transfer your fair-price shop jurisdiction after relocation or request a replacement smart card for a lost or damaged card.',
      estimatedTime: '20–30 mins',
      icon: Icons.sync_alt_rounded,
      accentColor: AppColors.navyPrimary,
      eligibility: [
        'Existing card holders relocating within state or needing a reprint.',
        'Registered mobile number must be active to receive OTP confirmation.',
      ],
      requiredDocuments: [
        'Existing card number / copy',
        'New residential address proof',
        'Registered mobile OTP confirmation',
      ],
      applicationSteps: [
        'Verify current card number and fair-price shop code.',
        'Submit the address transfer or duplicate card request form.',
        'Complete OTP verification with the head of family’s phone.',
        'Pay the nominal reprint fee if ordering a physical card.',
        'Collect the re-issued card or verify updated shop assignment.',
      ],
      feeSummary: '₹20 – ₹50 (Duplicate smart card reprint)',
      feeNotes: 'Address transfer requests are free in most state PDS portals.',
      officialWebsite: 'https://nfsa.gov.in',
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
          'Complete document verification, photo capture, and biometrics for a new Indian passport booklet at your scheduled Passport Seva Kendra.',
      estimatedTime: '45–60 mins',
      icon: Icons.flight_takeoff_rounded,
      accentColor: AppColors.navyPrimary,
      isPopular: true,
      eligibility: [
        'Indian citizens applying for the first time (Normal or Tatkaal).',
        'Minors require consent and annexures signed by parents/guardians.',
      ],
      requiredDocuments: [
        'Online appointment confirmation slip',
        'Original DOB proof (birth cert / 10th marksheet)',
        'Current address proof & Aadhaar / PAN',
      ],
      applicationSteps: [
        'Register on Passport Seva portal, fill the form, and book a slot.',
        'Arrive 15 minutes early at PSK with all original documents.',
        'Complete Counter A (scanning & biometrics), B (verification), and C (granting).',
        'Cooperate with local police verification after the PSK visit.',
        'Receive your passport by Speed Post at the registered address.',
      ],
      feeSummary: '₹1,500 (36 pages) • ₹2,000 (60 pages)',
      feeNotes: 'Tatkaal service carries an additional ₹2,000 fee.',
      officialWebsite: 'https://www.passportindia.gov.in',
    ),
    GovernmentService(
      id: 'srv-passport-renew',
      title: 'Passport Renewal & Re-issue',
      department: 'Regional Passport Office',
      officeLocation: 'Passport Seva Kendra, Counter 4',
      categoryId: 'passport',
      categoryLabel: 'Passport',
      description:
          'Renew expiring passport booklets, update address or spouse details, replace exhausted pages, or re-issue a damaged passport.',
      estimatedTime: '40–55 mins',
      icon: Icons.autorenew_rounded,
      accentColor: AppColors.tealPrimary,
      eligibility: [
        'Existing Indian passport holders (valid, expiring within 1 year, or expired).',
        'Damaged or lost booklets require additional declaration annexures.',
      ],
      requiredDocuments: [
        'Original old passport + self-attested copies',
        'Appointment confirmation slip',
        'Updated address/spouse proof (if changed)',
      ],
      applicationSteps: [
        'Select Re-issue of Passport online and specify the exact reason.',
        'Pay the online fee and schedule your PSK appointment.',
        'Present your old passport and supporting copies at Counters A–C.',
        'Complete police verification if address or details changed.',
        'Track booklet dispatch until Speed Post delivery.',
      ],
      feeSummary: '₹1,500 (36 pages) • ₹2,000 (60 pages)',
      feeNotes: 'Lost/damaged booklets may have higher statutory re-issue fees.',
      officialWebsite: 'https://www.passportindia.gov.in',
    ),
    GovernmentService(
      id: 'srv-passport-pcc',
      title: 'Police Clearance Certificate (PCC)',
      department: 'Regional Passport Office',
      officeLocation: 'Verification Bay 1',
      categoryId: 'passport',
      categoryLabel: 'Passport',
      description:
          'Obtain an official Police Clearance Certificate required for overseas employment, residency permits, immigration, or long-stay visas.',
      estimatedTime: '30–45 mins',
      icon: Icons.shield_rounded,
      accentColor: AppColors.tealDark,
      eligibility: [
        'Indian passport holders seeking clearance for foreign travel/employment.',
        'Destination country and purpose must be declared on the application.',
      ],
      requiredDocuments: [
        'Valid passport original & photocopy',
        'Current address proof document',
        'Purpose letter / visa checklist copy',
      ],
      applicationSteps: [
        'Submit the PCC application on the Passport Seva portal.',
        'Book an appointment at your designated PSK/POPSK.',
        'Present passport, address proof, and visa/employment letter.',
        'Complete police verification if requested by the granting officer.',
        'Collect or receive the stamped PCC by post.',
      ],
      feeSummary: '₹500 flat fee',
      feeNotes: 'Paid online while booking the PSK appointment slot.',
      officialWebsite: 'https://www.passportindia.gov.in',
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
          'Submit institute-verified documents for pre-matric, post-matric, or merit scholarship approvals and Direct Benefit Transfer (DBT).',
      estimatedTime: '25–40 mins',
      icon: Icons.school_rounded,
      accentColor: AppColors.tealPrimary,
      isPopular: true,
      eligibility: [
        'Students enrolled in recognized schools, colleges, or universities.',
        'Must meet scheme-specific family income and academic marks thresholds.',
      ],
      requiredDocuments: [
        'Bonafide & fee receipt from institution',
        'Income & community certificate copies',
        'Student bank passbook & Aadhaar copy',
      ],
      applicationSteps: [
        'Register on the National Scholarship Portal (or state portal).',
        'Upload marksheets, bonafide, income, and bank details.',
        'Submit the printed form to your institution nodal officer for endorsement.',
        'Check District Education Office verification status if escalated.',
        'Confirm DBT credit directly in the Aadhaar-seeded bank account.',
      ],
      feeSummary: 'Free (No government fee)',
      feeNotes: 'Scholarship amounts are credited directly via DBT.',
      officialWebsite: 'https://scholarships.gov.in',
    ),
    GovernmentService(
      id: 'srv-edu-records',
      title: 'Duplicate Marksheet & Migration',
      department: 'State Examination Board Desk',
      officeLocation: 'Academic Records Wing, Desk 2',
      categoryId: 'education',
      categoryLabel: 'Education',
      description:
          'Request certified duplicate marksheets, migration certificates, or name/DOB correction endorsements from the education board.',
      estimatedTime: '30–45 mins',
      icon: Icons.menu_book_rounded,
      accentColor: AppColors.navyPrimary,
      eligibility: [
        'Former or current students who appeared for recognized board exams.',
        'Lost marksheets may require an affidavit or non-traceable report.',
      ],
      requiredDocuments: [
        'Hall ticket / register number details',
        'Signed application form & fee challan',
        'Government photo ID proof',
      ],
      applicationSteps: [
        'Confirm your exam year, roll number, and school code.',
        'Pay the board record fee via treasury challan or online gateway.',
        'Submit the signed application and affidavit (if lost) at Desk 2.',
        'Collect the stamped acknowledgement slip with expected dispatch date.',
        'Verify details carefully upon receiving the duplicate certificate.',
      ],
      feeSummary: '₹150 – ₹500 (Depends on record age & urgency)',
      feeNotes: 'Digital marksheets are also accessible instantly via DigiLocker.',
      officialWebsite: 'https://www.digilocker.gov.in',
    ),
    GovernmentService(
      id: 'srv-edu-hostel',
      title: 'Hostel & Fee Reimbursement Desk',
      department: 'Backward Classes & Welfare Wing',
      officeLocation: 'Student Support Counter 3',
      categoryId: 'education',
      categoryLabel: 'Education',
      description:
          'Apply for government student hostel admission, annual seat renewal, or tuition fee reimbursement checks through the welfare wing.',
      estimatedTime: '20–35 mins',
      icon: Icons.apartment_rounded,
      accentColor: AppColors.navyMedium,
      eligibility: [
        'Eligible students studying away from home district in approved courses.',
        'Priority allocation based on distance, merit, and household income.',
      ],
      requiredDocuments: [
        'Admission allotment order copy',
        'Previous semester attendance/marksheet',
        'Income certificate & bank details',
      ],
      applicationSteps: [
        'Check hostel vacancy or reimbursement eligibility window.',
        'Complete the student application and attach institution endorsement.',
        'Submit verification proofs at Counter 3 before the deadline.',
        'Review selection list notification published by the welfare office.',
        'Report to the assigned hostel warden for allotment confirmation.',
      ],
      feeSummary: 'Free application',
      feeNotes: 'Eligible hostel boarding and tuition support are subsidized.',
      officialWebsite: 'https://scholarships.gov.in',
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
          'Register educational qualifications, renew your seniority card on time, or add newly earned degrees and professional certifications.',
      estimatedTime: '20–30 mins',
      icon: Icons.work_rounded,
      accentColor: AppColors.navyMedium,
      isPopular: true,
      eligibility: [
        'Indian citizens of working age seeking registered jobseeker status.',
        'Permanent residence proof inside the district jurisdiction is required.',
      ],
      requiredDocuments: [
        'Educational qualification certificates',
        'Aadhaar card & residence proof',
        'Existing employment card (for renewal)',
      ],
      applicationSteps: [
        'Bring original marksheets from 10th onward for qualification tagging.',
        'Create or update your jobseeker profile at Desk 1 or online.',
        'Confirm your registration number and next renewal due date.',
        'Download the printed registration card for recruitment references.',
      ],
      feeSummary: 'Free (No registration fee)',
      feeNotes: 'Renew on time before expiry to preserve seniority.',
      officialWebsite: 'https://www.ncs.gov.in',
    ),
    GovernmentService(
      id: 'srv-emp-skill',
      title: 'Skill Training & Youth Placement',
      department: 'Skill Development Corporation',
      officeLocation: 'Counseling Room, First Floor',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      description:
          'Enroll in government-certified technical, digital, healthcare, or trade courses bundled with job fair and placement assistance.',
      estimatedTime: '25–35 mins',
      icon: Icons.engineering_rounded,
      accentColor: AppColors.tealPrimary,
      eligibility: [
        'Unemployed youth or career switchers meeting course age/grade criteria.',
        'Priority batches available for first-time jobseekers and women.',
      ],
      requiredDocuments: [
        'Age and education proof copy',
        'Aadhaar & active mobile number',
        'Passport-size photograph (1)',
      ],
      applicationSteps: [
        'Speak with a counselor to shortlist accredited training centers.',
        'Select course batch, schedule, and preferred placement sector.',
        'Submit enrollment form with Aadhaar and qualification copies.',
        'Attend orientation and complete assessment for certification.',
      ],
      feeSummary: 'Free (Government-sponsored training)',
      feeNotes: 'Shortlisted courses may offer travel or stipend support.',
      officialWebsite: 'https://www.skillindiadigital.gov.in',
    ),
    GovernmentService(
      id: 'srv-emp-allowance',
      title: 'Unemployment Allowance Claim',
      department: 'Labor & Employment Department',
      officeLocation: 'Benefit Counter 4',
      categoryId: 'employment',
      categoryLabel: 'Employment',
      description:
          'Verify eligibility and submit quarterly self-declaration renewals for eligible jobseekers registered on the live employment roll.',
      estimatedTime: '20–30 mins',
      icon: Icons.account_balance_wallet_rounded,
      accentColor: AppColors.tealDark,
      eligibility: [
        'Registered continuously on the live employment roll (state minimum period).',
        'Family income below the prescribed scheme limit and not currently employed.',
      ],
      requiredDocuments: [
        'Active employment exchange card',
        'Bank passbook linked to Aadhaar',
        'Self-declaration & income certificate',
      ],
      applicationSteps: [
        'Confirm your live registration duration meets the state cutoff.',
        'Submit the allowance claim form with bank passbook copy at Counter 4.',
        'Verify quarterly self-declaration reminders to avoid pauses.',
        'Track monthly DBT credit status with your acknowledgement number.',
      ],
      feeSummary: 'Free application',
      feeNotes: 'Benefit amount and duration depend on state labor rules.',
      officialWebsite: 'https://www.ncs.gov.in',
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
          'Apply for monthly social security pensions, submit annual life certificate renewals, or update your Aadhaar-linked bank payout account.',
      estimatedTime: '25–40 mins',
      icon: Icons.volunteer_activism_rounded,
      accentColor: AppColors.tealDark,
      isPopular: true,
      eligibility: [
        'Senior citizens (age 60+), widows, or eligible differently-abled residents.',
        'Household must meet state BPL or annual income ceiling criteria.',
      ],
      requiredDocuments: [
        'Age proof / relevant eligibility certificate',
        'Aadhaar & ration card copy',
        'Bank passbook front page copy',
      ],
      applicationSteps: [
        'Verify eligibility category and collect the pension scheme form.',
        'Attach age/status proof, ration card, and bank passbook copies.',
        'Submit at Counter 1 and obtain the acknowledgement receipt.',
        'Complete local verification inquiry when contacted by the officer.',
        'Track approval and monthly DBT pension deposits.',
      ],
      feeSummary: 'Free (No application fee)',
      feeNotes: 'Monthly pension is deposited directly to the beneficiary account.',
      officialWebsite: 'https://www.myscheme.gov.in',
    ),
    GovernmentService(
      id: 'srv-welfare-health',
      title: 'Health Insurance Smart Card',
      department: 'State Health Agency Desk',
      officeLocation: 'District Hospital Kiosk, Gate 2',
      categoryId: 'welfare',
      categoryLabel: 'Welfare Schemes',
      description:
          'Verify family eligibility and enroll for cashless inpatient hospital coverage under public health protection schemes (PM-JAY / State).',
      estimatedTime: '20–35 mins',
      icon: Icons.health_and_safety_rounded,
      accentColor: AppColors.tealPrimary,
      eligibility: [
        'Families listed in eligible SECC, ration card, or senior citizen (70+) rolls.',
        'Each covered family member requires e-KYC verification.',
      ],
      requiredDocuments: [
        'Ration card / family ID card',
        'Aadhaar cards of enrolled members',
        'Income certificate (if requested)',
      ],
      applicationSteps: [
        'Check family name and eligibility ID at the hospital kiosk.',
        'Complete Aadhaar e-KYC for every eligible household member.',
        'Capture live photograph for the digital health smart card.',
        'Download the Ayushman / state health e-card immediately after approval.',
      ],
      feeSummary: 'Free enrollment & e-Card',
      feeNotes: 'Present the e-card at any empanelled hospital for cashless care.',
      officialWebsite: 'https://pmjay.gov.in',
    ),
    GovernmentService(
      id: 'srv-welfare-housing',
      title: 'Housing & Subsidy Assistance',
      department: 'Urban / Rural Housing Cell',
      officeLocation: 'Scheme Desk, Room 305',
      categoryId: 'welfare',
      categoryLabel: 'Welfare Schemes',
      description:
          'Check subsidy eligibility, submit geo-tagged construction inspection proofs, or track installment approvals under public housing schemes.',
      estimatedTime: '30–45 mins',
      icon: Icons.cottage_rounded,
      accentColor: AppColors.navyPrimary,
      eligibility: [
        'Eligible low/middle-income families without a permanent pucca house.',
        'Applicant or co-applicant must satisfy scheme income slab guidelines.',
      ],
      requiredDocuments: [
        'Land/ownership or allotment document',
        'Income & family ID verification',
        'Bank account & Aadhaar copies',
      ],
      applicationSteps: [
        'Verify scheme eligibility and income slab at Room 305.',
        'Submit land/allotment documents alongside Aadhaar and bank details.',
        'Schedule site verification/geo-tagging inspection if applicable.',
        'Track stage-wise sanction orders and DBT installment releases.',
      ],
      feeSummary: 'Free application (Nominal CSC fee if assisted)',
      feeNotes: 'Subsidy installments release directly upon milestone verification.',
      officialWebsite: 'https://www.myscheme.gov.in',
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

  static final Map<String, String> _searchHaystackCache = {
    for (final service in services)
      service.id: [
        service.title,
        service.department,
        service.categoryLabel,
        service.officeLocation,
        service.description,
      ].join(' ').toLowerCase(),
  };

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

      final haystack = _searchHaystackCache[service.id] ??
          service.title.toLowerCase();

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
