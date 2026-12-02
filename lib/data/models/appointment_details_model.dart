import '../../domain/entities/appointment_details.dart';
import 'home_feed_model.dart' show Json;

/// Modele Data (DTO) pentru răspunsul GET /feed/details.

class SlotModel {
  const SlotModel({
    required this.id,
    required this.label,
    required this.selected,
  });

  final String id;
  final String label;
  final bool selected;

  factory SlotModel.fromJson(Json json) => SlotModel(
    id: json['id'] as String,
    label: json['label'] as String,
    selected: json['selected'] as bool? ?? false,
  );

  Json toJson() => {'id': id, 'label': label, 'selected': selected};

  Slot toEntity() => Slot(id: id, label: label, selected: selected);
}

class SlotGroupModel {
  const SlotGroupModel({
    required this.title,
    required this.showAll,
    required this.slots,
  });

  final String title;
  final bool showAll;
  final List<SlotModel> slots;

  factory SlotGroupModel.fromJson(Json json) => SlotGroupModel(
    title: json['title'] as String,
    showAll: json['showAll'] as bool? ?? false,
    slots: (json['slots'] as List<dynamic>)
        .map((e) => SlotModel.fromJson(e as Json))
        .toList(),
  );

  Json toJson() => {
    'title': title,
    'showAll': showAll,
    'slots': slots.map((e) => e.toJson()).toList(),
  };

  SlotGroup toEntity() =>
      SlotGroup(title: title, slots: slots.map((e) => e.toEntity()).toList());
}

class DetailsDoctorModel {
  const DetailsDoctorModel({
    required this.name,
    required this.clinic,
    required this.avatarUrl,
    required this.actions,
  });

  final String name;
  final String clinic;
  final String avatarUrl;

  /// {"message": true, "call": true, "videoCall": true}
  final Map<String, bool> actions;

  factory DetailsDoctorModel.fromJson(Json json) => DetailsDoctorModel(
    name: json['name'] as String,
    clinic: json['clinic'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String? ?? '',
    actions: ((json['actions'] as Json?) ?? const {}).map(
      (k, v) => MapEntry(k, v as bool),
    ),
  );

  Json toJson() => {
    'name': name,
    'clinic': clinic,
    'avatarUrl': avatarUrl,
    'actions': actions,
  };
}

class PaymentModel {
  const PaymentModel({
    required this.label,
    required this.amount,
    required this.currency,
    required this.formatted,
  });

  final String label;
  final double amount;
  final String currency;
  final String formatted;

  factory PaymentModel.fromJson(Json json) {
    final amount = (json['amount'] as num?)?.toDouble() ?? 0;
    return PaymentModel(
      label: json['label'] as String? ?? 'Payment',
      amount: amount,
      currency: json['currency'] as String? ?? 'USD',
      formatted:
          json['formatted'] as String? ?? '\$${amount.toStringAsFixed(2)}',
    );
  }

  Json toJson() => {
    'label': label,
    'amount': amount,
    'currency': currency,
    'formatted': formatted,
  };
}

/// Rădăcina răspunsului GET /feed/details.
class AppointmentDetailsModel {
  const AppointmentDetailsModel({
    required this.title,
    required this.doctor,
    required this.payment,
    required this.detailsTitle,
    required this.description,
    required this.workingHours,
    required this.date,
    required this.bookLabel,
    required this.bookEnabled,
  });

  final String title;
  final DetailsDoctorModel doctor;
  final PaymentModel payment;
  final String detailsTitle;
  final String description;
  final SlotGroupModel workingHours;
  final SlotGroupModel date;
  final String bookLabel;
  final bool bookEnabled;

  factory AppointmentDetailsModel.fromJson(Json json) {
    final details = json['details'] as Json? ?? const {};
    final book =
        (json['actions'] as Json?)?['bookAppointment'] as Json? ?? const {};
    return AppointmentDetailsModel(
      title: json['title'] as String? ?? 'Appointment',
      doctor: DetailsDoctorModel.fromJson(json['doctor'] as Json),
      payment: PaymentModel.fromJson(json['payment'] as Json),
      detailsTitle: details['title'] as String? ?? 'Details',
      description: details['description'] as String? ?? '',
      workingHours: SlotGroupModel.fromJson(json['workingHours'] as Json),
      date: SlotGroupModel.fromJson(json['date'] as Json),
      bookLabel: book['label'] as String? ?? 'Book an Appointment',
      bookEnabled: book['enabled'] as bool? ?? true,
    );
  }

  Json toJson() => {
    'title': title,
    'doctor': doctor.toJson(),
    'payment': payment.toJson(),
    'details': {'title': detailsTitle, 'description': description},
    'workingHours': workingHours.toJson(),
    'date': date.toJson(),
    'actions': {
      'bookAppointment': {'label': bookLabel, 'enabled': bookEnabled},
    },
  };

  AppointmentDetails toEntity() => AppointmentDetails(
    title: title,
    doctorName: doctor.name,
    clinic: doctor.clinic,
    doctorAvatarUrl: doctor.avatarUrl,
    paymentLabel: payment.label,
    paymentAmount: payment.amount,
    paymentFormatted: payment.formatted,
    detailsTitle: detailsTitle,
    description: description,
    workingHours: workingHours.toEntity(),
    dates: date.toEntity(),
    bookLabel: bookLabel,
    bookEnabled: bookEnabled,
  );
}
