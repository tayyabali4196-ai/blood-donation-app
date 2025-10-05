import 'package:cloud_firestore/cloud_firestore.dart';

enum DonationStatus { pending, confirmed, completed, cancelled }

class DonationModel {
  final String id;
  final String requestId;
  final String donorUid;
  final String donorName;
  final String recipientUid;
  final String recipientName;
  final String bloodGroup;
  final int units;
  final String hospital;
  final DonationStatus status;
  final DateTime acceptedAt;
  final DateTime? completedAt;
  final String? notes;
  final String? patientName;
  final String? location;

  DonationModel({
    required this.id,
    required this.requestId,
    required this.donorUid,
    required this.donorName,
    required this.recipientUid,
    required this.recipientName,
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.status,
    required this.acceptedAt,
    this.completedAt,
    this.notes,
    this.patientName,
    this.location,
  });

  factory DonationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DonationModel(
      id: doc.id,
      requestId: data['requestId'] ?? '',
      donorUid: data['donorUid'] ?? '',
      donorName: data['donorName'] ?? '',
      recipientUid: data['recipientUid'] ?? '',
      recipientName: data['recipientName'] ?? '',
      bloodGroup: data['bloodGroup'] ?? '',
      units: data['units'] ?? 1,
      hospital: data['hospital'] ?? '',
      status: DonationStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => DonationStatus.pending,
      ),
      acceptedAt: data['acceptedAt']?.toDate() ?? DateTime.now(),
      completedAt: data['completedAt']?.toDate(),
      notes: data['notes'],
      patientName: data['patientName'],
      location: data['location'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'requestId': requestId,
      'donorUid': donorUid,
      'donorName': donorName,
      'recipientUid': recipientUid,
      'recipientName': recipientName,
      'bloodGroup': bloodGroup,
      'units': units,
      'hospital': hospital,
      'status': status.name,
      'acceptedAt': Timestamp.fromDate(acceptedAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'notes': notes,
      'patientName': patientName,
      'location': location,
    };
  }

  DonationModel copyWith({
    DonationStatus? status,
    DateTime? completedAt,
    String? notes,
    String? patientName,
    String? location,
  }) {
    return DonationModel(
      id: id,
      requestId: requestId,
      donorUid: donorUid,
      donorName: donorName,
      recipientUid: recipientUid,
      recipientName: recipientName,
      bloodGroup: bloodGroup,
      units: units,
      hospital: hospital,
      status: status ?? this.status,
      acceptedAt: acceptedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      patientName: patientName ?? this.patientName,
      location: location ?? this.location,
    );
  }
}
