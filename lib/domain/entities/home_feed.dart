import 'doctor.dart';

/// Entități Domain pentru ecranul principal (endpoint-ul /feed).

class AppUser {
  const AppUser({
    required this.name,
    required this.greeting,
    required this.subtitle,
    required this.avatarUrl,
  });

  final String name;
  final String greeting;
  final String subtitle;
  final String avatarUrl;
}

class AppointmentDoctor {
  const AppointmentDoctor({
    required this.name,
    required this.specialty,
    required this.avatarUrl,
  });

  final String name;
  final String specialty;
  final String avatarUrl;
}

class UpcomingAppointment {
  const UpcomingAppointment({
    required this.title,
    required this.date,
    required this.time,
    required this.doctor,
  });

  final String title;
  final String date;
  final String time;
  final AppointmentDoctor doctor;
}

class HealthService {
  const HealthService({
    required this.id,
    required this.name,
    required this.iconUrl,
  });

  final String id;
  final String name;

  /// Iconiță SVG din API.
  final String iconUrl;

  /// PNG local cu același id, folosit dacă iconița din API nu se încarcă.
  String get localIcon => 'assets/images/ic_$id.png';
}

/// Toate datele pentru ecranul principal.
class HomeFeed {
  const HomeFeed({
    required this.user,
    required this.hasUnreadNotifications,
    required this.searchHint,
    required this.appointment,
    required this.healthServices,
    required this.nearbyDoctors,
  });

  final AppUser user;
  final bool hasUnreadNotifications;
  final String searchHint;
  final UpcomingAppointment appointment;
  final List<HealthService> healthServices;
  final List<Doctor> nearbyDoctors;
}
