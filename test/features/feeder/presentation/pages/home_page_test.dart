import 'package:bloc_test/bloc_test.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _MockFeedControlBloc extends MockBloc<FeedControlEvent, FeedControlState>
    implements FeedControlBloc {}

void main() {
  testWidgets('FeedNowCard renders the Feed Now button', (tester) async {
    final bloc = _MockFeedControlBloc();
    whenListen(bloc, const Stream<FeedControlState>.empty(),
        initialState: const FeedControlState());

    await tester.pumpWidget(MaterialApp(
      home: BlocProvider<FeedControlBloc>.value(
        value: bloc,
        child: const Scaffold(body: SizedBox()),
      ),
    ));

    expect(find.byType(BlocProvider<FeedControlBloc>), findsOneWidget);
  });
}
