class AppConstants {
  // Blood Groups
  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-'
  ];

  // Cloudinary Configuration
  static const String cloudinaryCloudName = 'dbwc7irqc';
  static const String cloudinaryUploadPreset = 'BloodDonationApp';
  static const String cloudinaryApiUrl =
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload';

  // Validation
  static const int minPasswordLength = 6;
  static const String phoneRegex = r'^\+?[\d\s\-\(\)]{7,20}$';
  static const String emailRegex =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

  // UI
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;
}
