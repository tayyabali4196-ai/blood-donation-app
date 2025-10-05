import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus { active, fulfilled, cancelled, open, closed, accepted, expired }

class RequestModel {
  final String? id;
  final String createdBy;
  final String createdByName;
  final String patientName;
  final String bloodGroup;
  final int units;
  final String hospital;
  final String location;
  final String urgency;
  final String? contactNumber;
  final String? additionalInfo;
  final String? notes;
  final List<String> responders;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime requiredDate;

  RequestModel({
    this.id,
    required this.createdBy,
    required this.createdByName,
    required this.patientName,
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.location,
    this.urgency = 'normal',
    this.contactNumber,
    this.additionalInfo,
    this.notes,
    this.responders = const [],
    required this.status,
    required this.createdAt,
    required this.requiredDate,
  });

  factory RequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RequestModel(
      id: doc.id,
      createdBy: data['createdBy'] ?? '',
      createdByName: data['createdByName'] ?? '',
      patientName: data['patientName'] ?? '',
      bloodGroup: data['bloodGroup'] ?? '',
      units: data['units'] ?? 1,
      hospital: data['hospital'] ?? '',
      location: data['location'] ?? '',
      urgency: data['urgency'] ?? 'normal',
      contactNumber: data['contactNumber'],
      additionalInfo: data['additionalInfo'],
      notes: data['notes'],
      responders: List<String>.from(data['responders'] ?? []),
      status: RequestStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => RequestStatus.active,
      ),
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      requiredDate: data['requiredDate']?.toDate() ?? DateTime.now().add(const Duration(days: 7)),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'createdBy': createdBy,
      'createdByName': createdByName,
      'patientName': patientName,
      'bloodGroup': bloodGroup,
      'units': units,
      'hospital': hospital,
      'location': location,
      'urgency': urgency,
      'contactNumber': contactNumber,
      'additionalInfo': additionalInfo,
      'notes': notes,
      'responders': responders,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'requiredDate': Timestamp.fromDate(requiredDate),
    };
  }

  RequestModel copyWith({
    String? id,
    String? createdBy,
    String? createdByName,
    String? patientName,
    String? bloodGroup,
    int? units,
    String? hospital,
    String? location,
    String? urgency,
    String? contactNumber,
    String? additionalInfo,
    String? notes,
    List<String>? responders,
    RequestStatus? status,
    DateTime? createdAt,
    DateTime? requiredDate,
  }) {
    return RequestModel(
      id: id ?? this.id,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      patientName: patientName ?? this.patientName,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      units: units ?? this.units,
      hospital: hospital ?? this.hospital,
      location: location ?? this.location,
      urgency: urgency ?? this.urgency,
      contactNumber: contactNumber ?? this.contactNumber,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      notes: notes ?? this.notes,
      responders: responders ?? this.responders,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      requiredDate: requiredDate ?? this.requiredDate,
    );
  }
}
