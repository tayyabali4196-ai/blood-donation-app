import 'package:blood_donation_app/data/services/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/user_model.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';

class DonorDetailScreen extends ConsumerWidget {
  final String donorId;

  const DonorDetailScreen({super.key, required this.donorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donorStream = ref.watch(donorStreamProvider(donorId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donor Profile'),
        elevation: 0,
      ),
      body: donorStream.when(
        data: (donor) {
          if (donor == null) {
            return const Center(
              child: Text('Donor not found'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              children: [
                // Profile Header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Profile Picture
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.red.withOpacity(0.1),
                          backgroundImage: donor.profileImageUrl != null
                              ? CachedNetworkImageProvider(
                                  donor.profileImageUrl!)
                              : null,
                          child: donor.profileImageUrl == null
                              ? Text(
                                  donor.fullName.isNotEmpty
                                      ? donor.fullName[0].toUpperCase()
                                      : 'D',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Name
                        Text(
                          donor.fullName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Blood Group Badge
                        if (donor.bloodGroup != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.bloodtype,
                                  size: 16,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${donor.bloodGroup} Blood Donor',
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Availability Status
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                _getAvailabilityColor(donor).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getAvailabilityIcon(donor),
                                size: 16,
                                color: _getAvailabilityColor(donor),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getAvailabilityText(donor),
                                style: TextStyle(
                                  color: _getAvailabilityColor(donor),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Donor Information
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Donor Information',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        _InfoRow(
                          icon: Icons.email,
                          label: 'Email',
                          value: donor.email,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _InfoRow(
                                icon: Icons.phone,
                                label: 'Phone',
                                value: donor.phone,
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  AppUtils.makePhoneCall(donor.phone, context),
                              icon: const Icon(Icons.call,
                                  color: Colors.green, size: 20),
                              tooltip: 'Call ${donor.phone}',
                              constraints: const BoxConstraints(
                                  minWidth: 32, minHeight: 32),
                              padding: const EdgeInsets.all(4),
                            ),
                          ],
                        ),
                        if (donor.address != null &&
                            donor.address!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _InfoRow(
                            icon: Icons.location_on,
                            label: 'Address',
                            value:
                                '${donor.address}${donor.city != null && donor.city!.isNotEmpty ? ', ${donor.city}' : ''}',
                          ),
                        ],
                        const SizedBox(height: 12),
                        _InfoRow(
                          icon: Icons.calendar_today,
                          label: 'Last Donation',
                          value: donor.lastDonationDate != null
                              ? AppUtils.formatDate(donor.lastDonationDate!)
                              : 'No previous donations',
                        ),
                        const SizedBox(height: 12),
                        _InfoRow(
                          icon: Icons.access_time,
                          label: 'Member Since',
                          value: AppUtils.formatDate(donor.createdAt),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Statistics
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Donation Statistics',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),

                        // Use real donation data
                        Consumer(
                          builder: (context, ref, child) {
                            final userDonationsStream = ref
                                .watch(userDonationsStreamProvider(donor.uid));

                            return userDonationsStream.when(
                              data: (donations) {
                                final totalDonations = donations.length;
                                final thisYearDonations = donations
                                    .where((d) =>
                                        d.acceptedAt.year ==
                                        DateTime.now().year)
                                    .length;
                                final livesSaved = totalDonations *
                                    3; // Each donation can save up to 3 lives

                                return Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _StatCard(
                                            title: 'Total Donations',
                                            value: totalDonations.toString(),
                                            icon: Icons.bloodtype,
                                            color: Colors.red,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _StatCard(
                                            title: 'Lives Saved',
                                            value: livesSaved.toString(),
                                            icon: Icons.favorite,
                                            color: Colors.pink,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _StatCard(
                                            title: 'This Year',
                                            value: thisYearDonations.toString(),
                                            icon: Icons.calendar_today,
                                            color: Colors.blue,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _StatCard(
                                            title: 'Next Eligible',
                                            value: _getNextEligibleText(donor),
                                            icon: Icons.schedule,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                              loading: () => const DonorStatsLoadingSkeleton(),
                              error: (error, stack) => Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.error_outline,
                                        color: Colors.red[600], size: 32),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Failed to load statistics',
                                      style: TextStyle(color: Colors.red[600]),
                                    ),
                                    const SizedBox(height: 8),
                                    TextButton(
                                      onPressed: () => ref.invalidate(
                                          userDonationsStreamProvider(
                                              donor.uid)),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Contact Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            AppUtils.makePhoneCall(donor.phone, context),
                        icon: const Icon(Icons.call),
                        label: const Text('Call Donor'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isAvailable(donor)
                            ? () => _showContactDialog(context, donor)
                            : null,
                        icon: const Icon(Icons.message),
                        label: Text(_isAvailable(donor)
                            ? 'Contact Donor'
                            : 'Not Available'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _isAvailable(donor) ? Colors.red : Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading donor: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(donorStreamProvider(donorId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isAvailable(UserModel donor) {
    if (donor.lastDonationDate == null) return true;
    final daysSinceLastDonation =
        DateTime.now().difference(donor.lastDonationDate!).inDays;
    return daysSinceLastDonation >= 56; // 8 weeks
  }

  Color _getAvailabilityColor(UserModel donor) {
    return _isAvailable(donor) ? Colors.green : Colors.orange;
  }

  IconData _getAvailabilityIcon(UserModel donor) {
    return _isAvailable(donor) ? Icons.check_circle : Icons.schedule;
  }

  String _getAvailabilityText(UserModel donor) {
    if (donor.lastDonationDate == null) return 'Available to Donate';

    final daysSinceLastDonation =
        DateTime.now().difference(donor.lastDonationDate!).inDays;
    if (daysSinceLastDonation >= 56) {
      return 'Available to Donate';
    } else {
      final daysUntilEligible = 56 - daysSinceLastDonation;
      return 'Eligible in $daysUntilEligible days';
    }
  }

  String _getNextEligibleText(UserModel donor) {
    if (donor.lastDonationDate == null) return 'Now';

    final daysSinceLastDonation =
        DateTime.now().difference(donor.lastDonationDate!).inDays;
    if (daysSinceLastDonation >= 56) {
      return 'Now';
    } else {
      final daysUntilEligible = 56 - daysSinceLastDonation;
      return '$daysUntilEligible days';
    }
  }

  void _showContactDialog(BuildContext context, UserModel donor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Donor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contact ${donor.fullName} for blood donation:'),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.email, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(donor.email)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.phone, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(donor.phone)),
              ],
            ),
            if (donor.address != null && donor.address!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(
                          '${donor.address}${donor.city != null && donor.city!.isNotEmpty ? ', ${donor.city}' : ''}')),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              AppUtils.makePhoneCall(donor.phone, context);
            },
            icon: const Icon(Icons.call),
            label: const Text('Call Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.grey[600],
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DonorStatsLoadingSkeleton extends StatelessWidget {
  const DonorStatsLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _StatCardSkeleton(color: Colors.red)),
            const SizedBox(width: 16),
            Expanded(child: _StatCardSkeleton(color: Colors.pink)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _StatCardSkeleton(color: Colors.blue)),
            const SizedBox(width: 16),
            Expanded(child: _StatCardSkeleton(color: Colors.green)),
          ],
        ),
      ],
    );
  }
}

class _StatCardSkeleton extends StatelessWidget {
  final Color color;

  const _StatCardSkeleton({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 20,
            decoration: BoxDecoration(
              color: color.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 60,
            height: 12,
            decoration: BoxDecoration(
              color: color.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Provider for donor stream
final donorStreamProvider =
    StreamProvider.family<UserModel?, String>((ref, donorId) {
  return ref.watch(firestoreServiceProvider).getUserStream(donorId);
});
