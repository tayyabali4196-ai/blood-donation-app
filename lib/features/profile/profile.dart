import 'package:blood_donation_app/data/services/cloudinary_service.dart';
import 'package:blood_donation_app/data/services/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../data/models/user_model.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import 'components.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  DateTime? _lastDonationDate;
  String? _selectedBloodGroup;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _cityController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _initializeControllers(UserModel user) {
    _nameController.text = user.fullName;
    _phoneController.text = user.phone;
    _addressController.text = user.address ?? '';
    _cityController.text = user.city ?? '';
    _lastDonationDate = user.lastDonationDate;
    _selectedBloodGroup = user.bloodGroup;
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return;

      final currentUser = ref.read(authServiceProvider).currentUser;
      if (currentUser == null) {
        if (mounted) {
          AppUtils.showSnackBar(
            context,
            'User not authenticated',
            isError: true,
          );
        }
        return;
      }

      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
      });

      // Use Cloudinary service
      final cloudinaryService = ref.read(cloudinaryServiceProvider);

      // Start upload (Cloudinary doesn’t give progress easily, so we’ll just show spinner)
      final String? imageUrl = await cloudinaryService.uploadProfileImage(
          File(image.path), currentUser.uid);

      if (imageUrl != null) {
        // Delete old profile image if exists (Cloudinary delete optional)
        final userDoc =
            await ref.read(firestoreServiceProvider).getUser(currentUser.uid);
        if (userDoc?.profileImageUrl != null &&
            userDoc!.profileImageUrl!.isNotEmpty) {
          try {
            // ⚠️ Only works if you save public_id alongside URL
            // await cloudinaryService.deleteImage(userDoc.profileImageUrl!);
          } catch (e) {
            print('[v0] Failed to delete old profile image: $e');
          }
        }

        // Update user profile with new image URL
        await ref.read(firestoreServiceProvider).updateUser(
          currentUser.uid,
          {'profileImageUrl': imageUrl},
        );

        if (mounted) {
          AppUtils.showSnackBar(
            context,
            'Profile picture updated successfully!',
          );
        }
      } else {
        throw Exception('Failed to upload image - no URL returned');
      }
    } on Exception catch (e) {
      if (mounted) {
        String errorMessage = 'Failed to upload image';
        if (e.toString().contains('Cloudinary')) {
          errorMessage = e.toString().replaceFirst('Exception: ', '');
        } else if (e.toString().contains('network')) {
          errorMessage = 'Network error. Please check your connection.';
        } else if (e.toString().contains('permission')) {
          errorMessage = 'Permission denied. Please try again.';
        }

        AppUtils.showSnackBar(context, errorMessage, isError: true);
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'Unexpected error occurred: ${e.toString()}',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = 0.0;
        });
      }
    }
  }

  Future<void> _saveProfile(UserModel currentUser) async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final updates = <String, dynamic>{
        'fullName': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'bloodGroup': _selectedBloodGroup,
      };

      if (currentUser.isDonor && _lastDonationDate != null) {
        updates['lastDonationDate'] = _lastDonationDate;
      }

      await ref.read(firestoreServiceProvider).updateUser(
            currentUser.uid,
            updates,
          );

      setState(() => _isEditing = false);

      if (mounted) {
        AppUtils.showSnackBar(context, 'Profile updated successfully!');
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'Failed to update profile: $e',
            isError: true);
      }
    }
  }

  Future<void> _showBecomeDonorDialog(UserModel user) async {
    DateTime? selectedDate;
    final addressController = TextEditingController(text: user.address ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Become a Blood Donor'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'To register as a blood donor, we need some additional information:',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: 'Complete Address',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate:
                          DateTime.now().subtract(const Duration(days: 56)),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Last Donation Date (Optional)',
                      prefixIcon: Icon(Icons.calendar_today),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      selectedDate != null
                          ? AppUtils.formatDate(selectedDate!)
                          : 'Select date (if you have donated before)',
                      style: TextStyle(
                        color: selectedDate != null ? null : Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: addressController.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Register as Donor'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      try {
        final updates = <String, dynamic>{
          'isDonor': true,
          'address': addressController.text.trim(),
        };

        if (selectedDate != null) {
          updates['lastDonationDate'] = selectedDate;
        }

        await ref.read(firestoreServiceProvider).updateUser(
              user.uid,
              updates,
            );

        if (mounted) {
          AppUtils.showSnackBar(
            context,
            'Congratulations! You are now registered as a blood donor.',
          );
        }
      } catch (e) {
        if (mounted) {
          AppUtils.showSnackBar(
            context,
            'Failed to register as donor: $e',
            isError: true,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authServiceProvider).currentUser;
    print('[v0] Profile screen - Current user: ${currentUser?.uid}');

    final userStream = ref.watch(userStreamProvider(currentUser?.uid ?? ''));

    return Scaffold(
      body: userStream.when(
        data: (user) {
          print('[v0] Profile screen - User data loaded: ${user?.uid}');

          if (user == null) {
            print('[v0] Profile screen - No user found in Firestore');
            return const Center(child: Text('User not found'));
          }

          // Initialize controllers when user data is available
          if (!_isEditing) {
            _initializeControllers(user);
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(userStreamProvider(currentUser?.uid ?? ''));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Picture Section
                    ProfilePictureSection(
                      user: user,
                      isUploading: _isUploading,
                      uploadProgress: _uploadProgress,
                      onImageTap: _pickAndUploadImage,
                    ),
                    const SizedBox(height: 32),

                    // Profile Information
                    _buildProfileInfoCard(user),
                    const SizedBox(height: 24),

                    // Action Buttons
                    if (_isEditing) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() => _isEditing = false);
                                _initializeControllers(user);
                              },
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _saveProfile(user),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Save Changes'),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => setState(() => _isEditing = true),
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Profile'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Statistics Section
                    if (user.isDonor) ...[
                      DonorStatsSection(user: user),
                      const SizedBox(height: 24),
                    ],

                    // Settings Section
                    const SettingsSection(),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const ProfileLoadingSkeleton(),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading profile: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(userStreamProvider(currentUser?.uid ?? ''));
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfoCard(UserModel user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Personal Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // Full Name
            if (_isEditing) ...[
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: AppUtils.validateName,
              ),
            ] else ...[
              ProfileInfoRow(
                icon: Icons.person,
                label: 'Full Name',
                value: user.fullName,
              ),
            ],
            const SizedBox(height: 16),

            // Email (non-editable)
            ProfileInfoRow(
              icon: Icons.email,
              label: 'Email',
              value: user.email,
            ),
            const SizedBox(height: 16),

            // Phone
            if (_isEditing) ...[
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: AppUtils.validatePhone,
              ),
            ] else ...[
              ProfileInfoRow(
                icon: Icons.phone,
                label: 'Phone',
                value: user.phone,
              ),
            ],
            const SizedBox(height: 16),

            // Blood Group
            if (_isEditing) ...[
              DropdownButtonFormField<String>(
                value: _selectedBloodGroup,
                decoration: const InputDecoration(
                  labelText: 'Blood Group',
                  prefixIcon: Icon(Icons.bloodtype),
                ),
                items: const [
                  DropdownMenuItem(value: 'A+', child: Text('A+')),
                  DropdownMenuItem(value: 'A-', child: Text('A-')),
                  DropdownMenuItem(value: 'B+', child: Text('B+')),
                  DropdownMenuItem(value: 'B-', child: Text('B-')),
                  DropdownMenuItem(value: 'AB+', child: Text('AB+')),
                  DropdownMenuItem(value: 'AB-', child: Text('AB-')),
                  DropdownMenuItem(value: 'O+', child: Text('O+')),
                  DropdownMenuItem(value: 'O-', child: Text('O-')),
                ],
                onChanged: (value) {
                  setState(() => _selectedBloodGroup = value);
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select your blood group';
                  }
                  return null;
                },
              ),
            ] else ...[
              ProfileInfoRow(
                icon: Icons.bloodtype,
                label: 'Blood Group',
                value: user.bloodGroup ?? 'Not specified',
              ),
            ],
            const SizedBox(height: 16),

            // Address
            if (_isEditing) ...[
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
              ),
            ] else ...[
              ProfileInfoRow(
                icon: Icons.location_on,
                label: 'Address',
                value: user.address ?? 'Not specified',
              ),
            ],
            const SizedBox(height: 16),

            // City
            if (_isEditing) ...[
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city),
                ),
              ),
            ] else ...[
              ProfileInfoRow(
                icon: Icons.location_city,
                label: 'City',
                value: user.city ?? 'Not specified',
              ),
            ],
            const SizedBox(height: 16),

            // Donor Status and Registration
            if (!user.isDonor) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.red.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.bloodtype,
                        color: Colors.red,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Become a Blood Donor',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Join our community of life-savers and help those in need.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _showBecomeDonorDialog(user),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Become a Donor'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              ProfileInfoRow(
                icon: user.isDonor ? Icons.bloodtype : Icons.favorite,
                label: 'Status',
                value: user.isDonor ? 'Blood Donor' : 'Community Member',
              ),
            ],

            const SizedBox(height: 16),

            // Last Donation Date (only for donors)
            if (user.isDonor) ...[
              const SizedBox(height: 16),
              if (_isEditing) ...[
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _lastDonationDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => _lastDonationDate = date);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Last Donation Date',
                      prefixIcon: Icon(Icons.calendar_today),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      _lastDonationDate != null
                          ? AppUtils.formatDate(_lastDonationDate!)
                          : 'Select date',
                      style: TextStyle(
                        color:
                            _lastDonationDate != null ? null : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ] else ...[
                ProfileInfoRow(
                  icon: Icons.calendar_today,
                  label: 'Last Donation',
                  value: user.lastDonationDate != null
                      ? AppUtils.formatDate(user.lastDonationDate!)
                      : 'Not specified',
                ),
              ],
            ],

            const SizedBox(height: 16),

            // Member Since
            ProfileInfoRow(
              icon: Icons.access_time,
              label: 'Member Since',
              value: AppUtils.formatDate(user.createdAt),
            ),
          ],
        ),
      ),
    );
  }
}

// Provider for user stream
final userStreamProvider =
    StreamProvider.family<UserModel?, String>((ref, uid) {
  if (uid.isEmpty) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).getUserStream(uid);
});
