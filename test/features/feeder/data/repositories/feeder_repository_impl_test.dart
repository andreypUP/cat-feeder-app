import 'package:cat_feeder/core/error/exceptions.dart';
import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/features/feeder/data/datasources/feeder_remote_data_source.dart';
import 'package:cat_feeder/features/feeder/data/repositories/feeder_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDs extends Mock implements FeederRemoteDataSource {}

void main() {
  late _MockDs ds;
  late FeederRepositoryImpl repo;

  setUp(() {
    ds = _MockDs();
    repo = FeederRepositoryImpl(ds);
  });

  test('feedNow returns Success on success', () async {
    when(() => ds.feedNow()).thenAnswer((_) async {});
    final result = await repo.feedNow();
    expect(result, isA<Success>());
  });

  test('feedNow maps ServerException to ServerFailure', () async {
    when(() => ds.feedNow()).thenThrow(ServerException('boom'));
    final result = await repo.feedNow();
    expect(result, isA<FailureResult>());
    expect((result as FailureResult).failure.message, 'boom');
  });

  test('deleteSchedule delegates to data source', () async {
    when(() => ds.deleteSchedule('s1')).thenAnswer((_) async {});
    final result = await repo.deleteSchedule('s1');
    expect(result, isA<Success>());
    verify(() => ds.deleteSchedule('s1')).called(1);
  });
}
