import '../../../domain/entities/doctor.dart';
import '../../../domain/entities/home_feed.dart';

/// Stările principale ale ecranului.
enum HomeStatus { loading, success, empty, error }

/// Criterii de sortare pentru lista de doctori.
enum DoctorSort {
  nameAsc('Name (A-Z)'),
  nameDesc('Name (Z-A)'),
  distance('Nearest first');

  const DoctorSort(this.label);
  final String label;
}

class HomeState {
  const HomeState({
    this.status = HomeStatus.loading,
    this.data,
    this.errorMessage,
    this.refreshError,
    this.query = '',
    this.specialty,
    this.favoritesOnly = false,
    this.sort = DoctorSort.nameAsc,
    this.favoriteIds = const {},
    this.visibleDoctors = const [],
  });

  final HomeStatus status;
  final HomeFeed? data;
  final String? errorMessage;

  /// Eroare la pull-to-refresh (mesaj de unică folosință, pentru SnackBar).
  final String? refreshError;

  // --- căutare / filtrare / sortare ---
  final String query;

  /// `null` = toate specialitățile.
  final String? specialty;
  final bool favoritesOnly;
  final DoctorSort sort;

  final Set<String> favoriteIds;

  /// Lista finală afișată (după căutare, filtrare și sortare).
  final List<Doctor> visibleDoctors;

  bool isFavorite(String doctorId) => favoriteIds.contains(doctorId);

  /// Specialitățile disponibile pentru filtru.
  List<String> get specialties {
    final all =
        data?.nearbyDoctors.map((d) => d.specialty).toSet().toList() ??
        <String>[];
    return all..sort();
  }

  bool get hasActiveFilters =>
      query.isNotEmpty || specialty != null || favoritesOnly;

  HomeState copyWith({
    HomeStatus? status,
    HomeFeed? data,
    String? errorMessage,
    String? refreshError,
    String? query,
    String? Function()? specialty,
    bool? favoritesOnly,
    DoctorSort? sort,
    Set<String>? favoriteIds,
    List<Doctor>? visibleDoctors,
  }) {
    return HomeState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: errorMessage ?? this.errorMessage,
      refreshError: refreshError,
      query: query ?? this.query,
      specialty: specialty != null ? specialty() : this.specialty,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      sort: sort ?? this.sort,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      visibleDoctors: visibleDoctors ?? this.visibleDoctors,
    );
  }
}
