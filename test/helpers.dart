import 'dart:convert';
import 'dart:io';

import 'package:lab3/core/error/failures.dart';
import 'package:lab3/core/error/result.dart';
import 'package:lab3/data/models/appointment_details_model.dart';
import 'package:lab3/data/models/home_feed_model.dart';
import 'package:lab3/domain/entities/appointment_details.dart';
import 'package:lab3/domain/entities/home_feed.dart';
import 'package:lab3/domain/repositories/clinic_repository.dart';

/// Răspunsurile reale ale API-ului, salvate local (testele merg fără internet).
String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

Map<String, dynamic> fixtureJson(String name) =>
    jsonDecode(fixture(name)) as Map<String, dynamic>;

HomeFeed sampleFeed() =>
    HomeFeedModel.fromJson(fixtureJson('feed.json')).toEntity();

AppointmentDetails sampleDetails() =>
    AppointmentDetailsModel.fromJson(fixtureJson('feed_details.json'))
        .toEntity();

/// Repository fals: returnează datele de test sau un [Failure].
class FakeClinicRepository implements ClinicRepository {
  FakeClinicRepository({this.feedFailure, this.detailsFailure})
    : _feed = sampleFeed(),
      _details = sampleDetails();

  final HomeFeed _feed;
  final AppointmentDetails _details;
  Failure? feedFailure;
  Failure? detailsFailure;
  int feedCalls = 0;

  @override
  Future<Result<HomeFeed>> getHomeFeed() async {
    feedCalls++;
    return feedFailure != null ? Err(feedFailure!) : Ok(_feed);
  }

  @override
  Future<Result<AppointmentDetails>> getAppointmentDetails() async =>
      detailsFailure != null ? Err(detailsFailure!) : Ok(_details);
}
