import 'package:material_ui/material_ui.dart';

class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String name;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color accentColor;
}

class GovernmentService {
  const GovernmentService({
    required this.id,
    required this.title,
    required this.department,
    required this.officeLocation,
    required this.categoryId,
    required this.categoryLabel,
    required this.description,
    required this.estimatedTime,
    required this.icon,
    required this.accentColor,
    required this.requiredDocuments,
    required this.eligibility,
    required this.applicationSteps,
    required this.feeSummary,
    required this.feeNotes,
    required this.officialWebsite,
    this.isPopular = false,
  });

  final String id;
  final String title;
  final String department;
  final String officeLocation;
  final String categoryId;
  final String categoryLabel;
  final String description;
  final String estimatedTime;
  final IconData icon;
  final Color accentColor;
  final List<String> requiredDocuments;
  final List<String> eligibility;
  final List<String> applicationSteps;
  final String feeSummary;
  final String feeNotes;
  final String officialWebsite;
  final bool isPopular;
}
