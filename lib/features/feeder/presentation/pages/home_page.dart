import 'package:cat_feeder/core/di/injection.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_event.dart';
import 'package:cat_feeder/features/feeder/presentation/widgets/feed_now_card.dart';
import 'package:cat_feeder/features/feeder/presentation/widgets/history_list.dart';
import 'package:cat_feeder/features/feeder/presentation/widgets/schedule_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<FeedControlBloc>()),
        BlocProvider(
            create: (_) =>
                sl<ScheduleBloc>()..add(const ScheduleSubscriptionRequested())),
        BlocProvider(
            create: (_) =>
                sl<HistoryBloc>()..add(const HistorySubscriptionRequested())),
      ],
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Row(children: [
            Icon(Icons.pets, size: 28),
            SizedBox(width: 12),
            Text('Cat Feeder', style: TextStyle(fontWeight: FontWeight.bold)),
          ]),
          elevation: 0,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          actions: [
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ],
        ),
        body: const SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FeedNowCard(),
              SizedBox(height: 24),
              ScheduleList(),
              SizedBox(height: 24),
              HistoryList(),
            ],
          ),
        ),
      ),
    );
  }
}
