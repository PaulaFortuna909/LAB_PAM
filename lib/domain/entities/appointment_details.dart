// Entități Domain pentru pagina de detalii (endpoint-ul /feed/details).

class AppointmentDetails {
  const AppointmentDetails({
    required this.title,
    required this.doctorName,
    required this.clinic,
    required this.doctorAvatarUrl,
    required this.paymentLabel,
    required this.paymentAmount,
    required this.paymentFormatted,
    required this.detailsTitle,
    required this.description,
    required this.workingHours,
    required this.dates,
    required this.bookLabel,
    required this.bookEnabled,
  });

  final String title;
  final String doctorName;
  final String clinic;
  final String doctorAvatarUrl;
  final String paymentLabel;
  final double paymentAmount;
  final String paymentFormatted;
  final String detailsTitle;
  final String description;
  final SlotGroup workingHours;
  final SlotGroup dates;
  final String bookLabel;
  final bool bookEnabled;
}

class SlotGroup {
  const SlotGroup({required this.title, required this.slots});

  final String title;
  final List<Slot> slots;

  /// Indexul slotului marcat "selected" (sau 0).
  int get initialIndex {
    final i = slots.indexWhere((s) => s.selected);
    return i < 0 ? 0 : i;
  }
}

class Slot {
  const Slot({required this.id, required this.label, required this.selected});

  final String id;
  final String label;
  final bool selected;
}
