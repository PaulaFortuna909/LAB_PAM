import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lab3/core/di/injection.dart';
import 'package:lab3/core/error/failures.dart';
import 'package:lab3/domain/usecases/get_appointment_details.dart';
import 'package:lab3/domain/usecases/get_home_feed.dart';
import 'package:lab3/main.dart';
import 'package:lab3/presentation/cubits/details/details_cubit.dart';
import 'package:lab3/presentation/cubits/home/home_cubit.dart';
import 'package:lab3/presentation/cubits/home/home_state.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('HomeCubit', () {
    Future<HomeCubit> loaded([FakeClinicRepository? repo]) async {
      final cubit = HomeCubit(GetHomeFeed(repo ?? FakeClinicRepository()));
      await cubit.load();
      return cubit;
    }

    test('load -> success with 2 doctors', () async {
      final cubit = await loaded();
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.visibleDoctors.length, 2);
    });

    test('load failure -> error with friendly message', () async {
      final cubit = await loaded(
        FakeClinicRepository(feedFailure: const NetworkFailure()),
      );
      expect(cubit.state.status, HomeStatus.error);
      expect(cubit.state.errorMessage, contains('No internet'));
    });

    test('search, filter, sort, favorites', () async {
      final cubit = await loaded();

      cubit.search('sonja');
      expect(cubit.state.visibleDoctors.single.id, 'doctor-002');
      cubit.search('zzz');
      expect(cubit.state.status, HomeStatus.empty);
      cubit.clearFilters();
      expect(cubit.state.status, HomeStatus.success);

      cubit.filterBySpecialty('Dental Specialist');
      expect(cubit.state.visibleDoctors.single.id, 'doctor-002');
      cubit.filterBySpecialty(null);

      cubit.sortBy(DoctorSort.distance);
      expect(cubit.state.visibleDoctors.first.id, 'doctor-001');
      cubit.sortBy(DoctorSort.nameDesc);
      expect(cubit.state.visibleDoctors.first.id, 'doctor-002');

      cubit.setFavoritesOnly(true);
      expect(cubit.state.status, HomeStatus.empty);
      cubit.toggleFavorite('doctor-001');
      expect(cubit.state.visibleDoctors.single.id, 'doctor-001');
    });

    test('refresh keeps filters; failed refresh keeps old data', () async {
      final repo = FakeClinicRepository();
      final cubit = await loaded(repo);
      cubit.search('sonja');
      cubit.toggleFavorite('doctor-002');

      await cubit.refresh();
      expect(repo.feedCalls, 2);
      expect(cubit.state.visibleDoctors.single.id, 'doctor-002');
      expect(cubit.state.isFavorite('doctor-002'), isTrue);

      repo.feedFailure = const TimeoutFailure();
      await cubit.refresh();
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.data, isNotNull);
      expect(cubit.state.refreshError, isNotNull);
    });
  });

  group('DetailsCubit', () {
    test('success', () async {
      final cubit = DetailsCubit(GetAppointmentDetails(FakeClinicRepository()));
      await cubit.load();
      expect(cubit.state.status, DetailsStatus.success);
      expect(cubit.state.details!.paymentFormatted, '\$120.00');
    });

    test('failure', () async {
      final cubit = DetailsCubit(
        GetAppointmentDetails(
          FakeClinicRepository(detailsFailure: const ServerFailure(503)),
        ),
      );
      await cubit.load();
      expect(cubit.state.status, DetailsStatus.error);
    });
  });

  Widget app(FakeClinicRepository repo) =>
      ClinicApp(dependencies: AppDependencies.withRepository(repo));

  testWidgets('loading -> home -> details (data from repository)', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeClinicRepository()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Hi, Jonathan'), findsOneWidget);
    expect(find.text('Dr. Emmly Lestiryno'), findsOneWidget);

    await tester.tap(find.text('Dr. Emmly Lestiryno'));
    await tester.pumpAndSettle();
    expect(find.text('Book an Appointment'), findsOneWidget);
    expect(find.text('General Practitioner'), findsOneWidget);
    expect(find.text('\$120.00'), findsOneWidget);
  });

  testWidgets('appointment card opens details with doctor from API', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeClinicRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dr. Richar Kandowen'));
    await tester.pumpAndSettle();
    expect(find.text('Dr.Upul'), findsOneWidget);
    expect(find.text('Denteeth'), findsOneWidget);
  });

  testWidgets('home error -> Retry -> success', (tester) async {
    final repo = FakeClinicRepository(feedFailure: const NetworkFailure());
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);

    repo.feedFailure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Jonathan'), findsOneWidget);
  });

  testWidgets('details error shows Retry', (tester) async {
    await tester.pumpWidget(
      app(FakeClinicRepository(detailsFailure: const ServerFailure(500))),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dr. Sonja Litel'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Dr. Sonja Litel'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Book an Appointment'), findsNothing);
  });
}
