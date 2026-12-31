import 'package:material_ui/material_ui.dart';

class OfficeHourRow {
  const OfficeHourRow({
    required this.days,
    required this.hours,
    this.isClosed = false,
  });

  final String days;
  final String hours;
  final bool isClosed;
}

class GovernmentOffice {
  const GovernmentOffice({
    required this.id,
    required this.departmentName,
    required this.officeName,
    required this.categoryId,
    required this.categoryLabel,
    required this.address,
    required this.landmark,
    required this.contactNumber,
    required this.helplineNumber,
    required this.email,
    required this.workingHoursSummary,
    required this.weeklySchedule,
    required this.bestVisitTip,
    required this.counterNote,
    required this.latitude,
    required this.longitude,
    required this.directionsSteps,
    required this.transitHint,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String departmentName;
  final String officeName;
  final String categoryId;
  final String categoryLabel;
  final String address;
  final String landmark;
  final String contactNumber;
  final String helplineNumber;
  final String email;
  final String workingHoursSummary;
  final List<OfficeHourRow> weeklySchedule;
  final String bestVisitTip;
  final String counterNote;
  final double latitude;
  final double longitude;
  final List<String> directionsSteps;
  final String transitHint;
  final IconData icon;
  final Color accentColor;

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(4)}° N, ${longitude.toStringAsFixed(4)}° E';

  String get mapDirectionsUrl =>
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
}
