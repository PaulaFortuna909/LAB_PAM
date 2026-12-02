import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lab3/core/error/failures.dart';
import 'package:lab3/core/error/result.dart';
import 'package:lab3/core/network/api_client.dart';
import 'package:lab3/data/datasources/clinic_remote_data_source.dart';
import 'package:lab3/data/models/appointment_details_model.dart';
import 'package:lab3/data/models/home_feed_model.dart';
import 'package:lab3/data/repositories/clinic_repository_impl.dart';

import 'helpers.dart';

/// Repository real, dar cu un client HTTP simulat ([MockClient]).
ClinicRepositoryImpl repoWith(MockClientHandler handler) =>
    ClinicRepositoryImpl(
      ClinicRemoteDataSourceImpl(
        ApiClient(client: MockClient(handler), baseUrl: 'https://api.test'),
      ),
    );

Failure? failureOf(Result<Object?> r) =>
    r.when(success: (_) => null, failure: (f) => f);

void main() {
  group('JSON serialization', () {
    test('HomeFeedModel: fromJson -> toJson keeps the same JSON', () {
      final json = fixtureJson('feed.json');
      expect(HomeFeedModel.fromJson(json).toJson(), json);
    });

    test('AppointmentDetailsModel: fromJson -> toJson keeps the same JSON', () {
      final json = fixtureJson('feed_details.json');
      expect(AppointmentDetailsModel.fromJson(json).toJson(), json);
    });

    test('models map to domain entities', () {
      final feed = sampleFeed();
      expect(feed.user.greeting, 'Hi, Jonathan');
      expect(feed.nearbyDoctors.length, 2);
      expect(feed.nearbyDoctors.first.distanceMeters, 500);

      final details = sampleDetails();
      expect(details.doctorName, 'Dr.Upul');
      expect(details.paymentAmount, 120.0);
      expect(details.workingHours.initialIndex, 1);
    });
  });

  group('ClinicRepositoryImpl + ApiClient', () {
    test('200 -> Ok, calls the right endpoints', () async {
      final paths = <String>[];
      final repo = repoWith((req) async {
        paths.add(req.url.path);
        final body = req.url.path.endsWith('/details')
            ? fixture('feed_details.json')
            : fixture('feed.json');
        return http.Response(body, 200);
      });

      final feed = await repo.getHomeFeed();
      final details = await repo.getAppointmentDetails();

      expect(feed, isA<Ok>());
      expect(details, isA<Ok>());
      expect(paths, ['/feed', '/feed/details']);
    });

    test('500 -> ServerFailure', () async {
      final repo = repoWith((_) async => http.Response('oops', 500));
      final f = failureOf(await repo.getHomeFeed());
      expect(f, isA<ServerFailure>());
      expect((f as ServerFailure).statusCode, 500);
    });

    test('no internet -> NetworkFailure', () async {
      final repo = repoWith((_) => throw http.ClientException('offline'));
      expect(failureOf(await repo.getHomeFeed()), isA<NetworkFailure>());
    });

    test('invalid JSON -> ParsingFailure', () async {
      final repo = repoWith((_) async => http.Response('<html>', 200));
      expect(failureOf(await repo.getHomeFeed()), isA<ParsingFailure>());
    });

    test('missing required field -> ParsingFailure', () async {
      final repo = repoWith((_) async => http.Response('{"user": {}}', 200));
      expect(failureOf(await repo.getHomeFeed()), isA<ParsingFailure>());
    });

    test('timeout -> TimeoutFailure', () async {
      final repo = ClinicRepositoryImpl(
        ClinicRemoteDataSourceImpl(
          ApiClient(
            baseUrl: 'https://api.test',
            timeout: const Duration(milliseconds: 10),
            client: MockClient((_) async {
              await Future<void>.delayed(const Duration(milliseconds: 100));
              return http.Response('{}', 200);
            }),
          ),
        ),
      );
      expect(failureOf(await repo.getHomeFeed()), isA<TimeoutFailure>());
    });
  });
}
