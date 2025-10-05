import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final bool isDonor;
  final DateTime? lastDonationDate;
  final String? profileImageUrl;
  final String? fcmToken;
  final DateTime createdAt;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? bloodGroup;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.isDonor,
    this.lastDonationDate,
    this.profileImageUrl,
    this.fcmToken,
    required this.createdAt,
    this.address,
    this.city,
    this.state,
    this.country,
    this.bloodGroup,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      isDonor: data['isDonor'] ?? false,
      lastDonationDate: data['lastDonationDate']?.toDate(),
      profileImageUrl: data['profileImageUrl'],
      fcmToken: data['fcmToken'],
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      address: data['address'],
      city: data['city'],
      state: data['state'],
      country: data['country'],
      bloodGroup: data['bloodGroup'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'isDonor': isDonor,
      'lastDonationDate': lastDonationDate != null
          ? Timestamp.fromDate(lastDonationDate!)
          : null,
      'profileImageUrl': profileImageUrl,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'bloodGroup': bloodGroup,
    };
  }

  UserModel copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? phone,
    bool? isDonor,
    DateTime? lastDonationDate,
    String? profileImageUrl,
    String? fcmToken,
    DateTime? createdAt,
    String? address,
    String? city,
    String? state,
    String? country,
    String? bloodGroup,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isDonor: isDonor ?? this.isDonor,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      bloodGroup: bloodGroup ?? this.bloodGroup,
    );
  }
}
