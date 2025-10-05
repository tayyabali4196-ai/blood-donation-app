import 'package:blood_donation_app/data/services/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import 'components.dart' hide userStreamProvider;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authServiceProvider).currentUser;
    final userStream = ref.watch(userStreamProvider(currentUser?.uid ?? ''));
    final recentRequestsStream = ref.watch(recentRequestsStreamProvider);

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh data
        ref.invalidate(userStreamProvider(currentUser?.uid ?? ''));
        ref.invalidate(recentRequestsStreamProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            userStream.when(
              data: (user) => WelcomeCard(user: user),
              loading: () => const WelcomeCardSkeleton(),
              error: (error, stack) => ErrorCard(message: error.toString()),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            const QuickActionsSection(),
            const SizedBox(height: 24),

            // Statistics Section
            const StatisticsSection(),
            const SizedBox(height: 24),

            // Recent Requests
            Text(
              'Recent Blood Requests',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            recentRequestsStream.when(
              data: (requests) => requests.isEmpty
                  ? const EmptyRequestsCard()
                  : Column(
                      children: requests
                          .take(3)
                          .map((request) => RequestCard(request: request))
                          .toList(),
                    ),
              loading: () => const RequestCardSkeleton(),
              error: (error, stack) => ErrorCard(message: error.toString()),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
