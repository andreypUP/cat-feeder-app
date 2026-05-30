import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/feed_control/feed_control_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FeedNowCard extends StatelessWidget {
  const FeedNowCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedControlBloc, FeedControlState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final disabled = state.isDisabled;
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primaryContainer,
                  Theme.of(context).colorScheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.food_bank_rounded,
                    size: 64, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text('Feed Your Cat',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Tap the button below to dispense food',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.grey[700]),
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: disabled
                        ? null
                        : () => context
                            .read<FeedControlBloc>()
                            .add(const FeedNowPressed()),
                    icon: Icon(disabled ? Icons.timer : Icons.restaurant, size: 28),
                    label: Text(
                      disabled
                          ? 'Wait ${state.countdown} seconds...'
                          : 'Feed Now',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: disabled
                          ? Colors.grey
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
