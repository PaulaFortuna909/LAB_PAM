import '../../domain/entities/doctor.dart';
import '../../domain/entities/home_feed.dart';

/// Modele Data (DTO) pentru răspunsul GET /feed.
/// Fiecare model: fromJson (deserializare), toJson (serializare)
/// și toEntity (conversie către stratul Domain).

typedef Json = Map<String, dynamic>;

class UserModel {
  const UserModel({
    required this.name,
    required this.greeting,
    required this.subtitle,
    required this.avatarUrl,
  });

  final String name;
  final String greeting;
  final String subtitle;
  final String avatarUrl;

  factory UserModel.fromJson(Json json) => UserModel(
    name: json['name'] as String,
    greeting: json['greeting'] as String? ?? 'Hi, ${json['name']}',
    subtitle: json['subtitle'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String? ?? '',
  );

  Json toJson() => {
    'name': name,
    'greeting': greeting,
    'subtitle': subtitle,
    'avatarUrl': avatarUrl,
  };

  AppUser toEntity() => AppUser(
    name: name,
    greeting: greeting,
    subtitle: subtitle,
    avatarUrl: avatarUrl,
  );
}

class AppointmentDoctorModel {
  const AppointmentDoctorModel({
    required this.name,
    required this.specialty,
    required this.avatarUrl,
  });

  final String name;
  final String specialty;
  final String avatarUrl;

  factory AppointmentDoctorModel.fromJson(Json json) => AppointmentDoctorModel(
    name: json['name'] as String,
    specialty: json['specialty'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String? ?? '',
  );

  Json toJson() => {
    'name': name,
    'specialty': specialty,
    'avatarUrl': avatarUrl,
  };

  AppointmentDoctor toEntity() =>
      AppointmentDoctor(name: name, specialty: specialty, avatarUrl: avatarUrl);
}

class AppointmentModel {
  const AppointmentModel({
    required this.title,
    required this.date,
    required this.time,
    required this.doctor,
  });

  final String title;
  final String date;
  final String time;
  final AppointmentDoctorModel doctor;

  factory AppointmentModel.fromJson(Json json) => AppointmentModel(
    title: json['title'] as String? ?? 'Appointment',
    date: json['date'] as String,
    time: json['time'] as String,
    doctor: AppointmentDoctorModel.fromJson(json['doctor'] as Json),
  );

  Json toJson() => {
    'title': title,
    'date': date,
    'time': time,
    'doctor': doctor.toJson(),
  };

  UpcomingAppointment toEntity() => UpcomingAppointment(
    title: title,
    date: date,
    time: time,
    doctor: doctor.toEntity(),
  );
}

class HealthServiceModel {
  const HealthServiceModel({
    required this.id,
    required this.name,
    required this.iconUrl,
  });

  final String id;
  final String name;
  final String iconUrl;

  factory HealthServiceModel.fromJson(Json json) => HealthServiceModel(
    id: json['id'] as String,
    name: json['name'] as String,
    iconUrl: json['iconUrl'] as String? ?? '',
  );

  Json toJson() => {'id': id, 'name': name, 'iconUrl': iconUrl};

  HealthService toEntity() =>
      HealthService(id: id, name: name, iconUrl: iconUrl);
}

class DoctorModel {
  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.distance,
    required this.avatarUrl,
    required this.isFavorite,
  });

  final String id;
  final String name;
  final String specialty;
  final String distance;
  final String avatarUrl;
  final bool isFavorite;

  factory DoctorModel.fromJson(Json json) => DoctorModel(
    id: json['id'] as String,
    name: json['name'] as String,
    specialty: json['specialty'] as String,
    distance: json['distance'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String? ?? '',
    isFavorite: json['isFavorite'] as bool? ?? false,
  );

  Json toJson() => {
    'id': id,
    'name': name,
    'specialty': specialty,
    'distance': distance,
    'avatarUrl': avatarUrl,
    'isFavorite': isFavorite,
  };

  Doctor toEntity() => Doctor(
    id: id,
    name: name,
    specialty: specialty,
    distance: distance,
    avatarUrl: avatarUrl,
    isFavorite: isFavorite,
  );
}

/// Rădăcina răspunsului GET /feed.
class HomeFeedModel {
  const HomeFeedModel({
    required this.user,
    required this.hasUnread,
    required this.searchHint,
    required this.appointment,
    required this.healthServices,
    required this.nearbyDoctors,
  });

  final UserModel user;
  final bool hasUnread;
  final String searchHint;
  final AppointmentModel appointment;
  final List<HealthServiceModel> healthServices;
  final List<DoctorModel> nearbyDoctors;

  factory HomeFeedModel.fromJson(Json json) => HomeFeedModel(
    user: UserModel.fromJson(json['user'] as Json),
    hasUnread: (json['notifications'] as Json?)?['hasUnread'] as bool? ?? false,
    searchHint: (json['search'] as Json?)?['hint'] as String? ?? 'Search',
    appointment: AppointmentModel.fromJson(json['appointment'] as Json),
    healthServices: (json['healthServices'] as List<dynamic>? ?? [])
        .map((e) => HealthServiceModel.fromJson(e as Json))
        .toList(),
    nearbyDoctors: (json['nearbyDoctors'] as List<dynamic>? ?? [])
        .map((e) => DoctorModel.fromJson(e as Json))
        .toList(),
  );

  Json toJson() => {
    'user': user.toJson(),
    'notifications': {'hasUnread': hasUnread},
    'search': {'hint': searchHint},
    'appointment': appointment.toJson(),
    'healthServices': healthServices.map((e) => e.toJson()).toList(),
    'nearbyDoctors': nearbyDoctors.map((e) => e.toJson()).toList(),
  };

  HomeFeed toEntity() => HomeFeed(
    user: user.toEntity(),
    hasUnreadNotifications: hasUnread,
    searchHint: searchHint,
    appointment: appointment.toEntity(),
    healthServices: healthServices.map((e) => e.toEntity()).toList(),
    nearbyDoctors: nearbyDoctors.map((e) => e.toEntity()).toList(),
  );
}
