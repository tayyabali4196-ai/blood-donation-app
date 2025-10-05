import 'package:blood_donation_app/data/services/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user_model.dart';
import '../../core/constants.dart';

import 'components.dart';
import 'donor_detail.dart';

class DonorsScreen extends ConsumerStatefulWidget {
  const DonorsScreen({super.key});

  @override
  ConsumerState<DonorsScreen> createState() => _DonorsScreenState();
}

class _DonorsScreenState extends ConsumerState<DonorsScreen> {
  String _selectedBloodGroup = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> _filterDonors(List<UserModel> donors) {
    return donors.where((donor) {
      // Blood group filter
      if (_selectedBloodGroup != 'All') {
        if (donor.bloodGroup != _selectedBloodGroup) {
          return false;
        }
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return donor.fullName.toLowerCase().contains(query) ||
            donor.email.toLowerCase().contains(query);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final donorsStream = ref.watch(donorsStreamProvider);

    return Material(
      child: SafeArea(
        child: Column(
          children: [
            // Search Section
            Container(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search donors by name or email...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Blood Group Filter
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', ...AppConstants.bloodGroups]
                          .map((bloodGroup) {
                        final isSelected = _selectedBloodGroup == bloodGroup;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(bloodGroup),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() => _selectedBloodGroup = bloodGroup);
                            },
                            selectedColor: Colors.red.withOpacity(0.2),
                            checkmarkColor: Colors.red,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Donors List
            Expanded(
              child: donorsStream.when(
                data: (donors) {
                  final filteredDonors = _filterDonors(donors);

                  if (filteredDonors.isEmpty) {
                    return EmptyDonorsView(
                      hasFilters: _selectedBloodGroup != 'All' ||
                          _searchQuery.isNotEmpty,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(donorsStreamProvider);
                    },
                    child: ListView.builder(
                      padding:
                          const EdgeInsets.all(AppConstants.defaultPadding),
                      itemCount: filteredDonors.length,
                      itemBuilder: (context, index) {
                        final donor = filteredDonors[index];
                        return DonorCard(
                          donor: donor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DonorDetailScreen(donorId: donor.uid),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
                loading: () => const DonorsLoadingSkeleton(),
                error: (error, stack) => ErrorView(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(donorsStreamProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Provider for donors stream
final donorsStreamProvider = StreamProvider<List<UserModel>>((ref) {
  return ref.watch(firestoreServiceProvider).getDonorsStream();
});
