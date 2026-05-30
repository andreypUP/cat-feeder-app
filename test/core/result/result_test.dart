import 'package:cat_feeder/core/error/failures.dart';
import 'package:cat_feeder/core/result/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Success holds a value', () {
    const Result<int> r = Success(42);
    expect(r, isA<Success<int>>());
    expect((r as Success<int>).value, 42);
  });

  test('FailureResult holds a Failure', () {
    const Result<int> r = FailureResult(ServerFailure('boom'));
    expect(r, isA<FailureResult<int>>());
    expect((r as FailureResult<int>).failure.message, 'boom');
  });

  test('fold runs the matching branch', () {
    const Result<int> ok = Success(1);
    const Result<int> bad = FailureResult(ServerFailure('x'));
    expect(ok.fold((f) => 'f', (v) => 'v$v'), 'v1');
    expect(bad.fold((f) => 'f', (v) => 'v$v'), 'f');
  });
}
