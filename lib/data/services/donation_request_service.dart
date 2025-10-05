import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/donation_model.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';

class DonationRequestService {
  static final DonationRequestService _instance = DonationRequestService._internal();
  factory DonationRequestService() => _instance;
  DonationRequestService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Donation Management
  Future<void> addDonation(DonationModel donation) async {
    try {
      await _firestore.collection('donations').add(donation.toFirestore());
      
      // Update user's last donation date
      await _firestore.collection('users').doc(donation.donorUid).update({
        'lastDonationDate': donation.acceptedAt.toIso8601String(),
        'totalDonations': FieldValue.increment(1),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> createDonationFromAcceptedRequest(
    String requestId,
    String donorId,
    DateTime donationDate,
  ) async {
    try {
      final requestDoc = await _firestore.collection('requests').doc(requestId).get();
      if (!requestDoc.exists) throw Exception('Request not found');

      final requestData = requestDoc.data()!;
      final donation = DonationModel(
        id: '',
        requestId: requestId,
        donorUid: donorId,
        donorName: '', // Will be filled from user data
        recipientUid: requestData['createdBy'] ?? '',
        recipientName: requestData['createdByName'] ?? '',
        bloodGroup: requestData['bloodGroup'] ?? '',
        units: requestData['units'] ?? 1,
        hospital: requestData['hospital'] ?? '',
        status: DonationStatus.completed,
        acceptedAt: donationDate,
        patientName: requestData['patientName'] ?? '',
        location: requestData['location'] ?? '',
      );

      await addDonation(donation);
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> canUserDonate(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      final lastDonationDate = userDoc.data()?['lastDonationDate'];
      if (lastDonationDate == null) return true;

      final lastDonation = DateTime.parse(lastDonationDate);
      final daysSinceLastDonation = DateTime.now().difference(lastDonation).inDays;
      
      return daysSinceLastDonation >= 56; // 8 weeks minimum
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getDaysUntilCanDonate(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return 0;

      final lastDonationDate = userDoc.data()?['lastDonationDate'];
      if (lastDonationDate == null) return 0;

      final lastDonation = DateTime.parse(lastDonationDate);
      final daysSinceLastDonation = DateTime.now().difference(lastDonation).inDays;
      final daysUntilCanDonate = 56 - daysSinceLastDonation;
      
      return daysUntilCanDonate > 0 ? daysUntilCanDonate : 0;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DonationModel>> getUserDonations(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('donations')
          .where('donorUid', isEqualTo: userId)
          .orderBy('acceptedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => DonationModel.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserDonationStats(String userId) async {
    try {
      final donations = await getUserDonations(userId);
      final totalDonations = donations.length;
      final lastDonation = donations.isNotEmpty ? donations.first.acceptedAt : null;
      final canDonate = await canUserDonate(userId);
      final daysUntilCanDonate = await getDaysUntilCanDonate(userId);

      return {
        'totalDonations': totalDonations,
        'lastDonation': lastDonation,
        'canDonate': canDonate,
        'daysUntilCanDonate': daysUntilCanDonate,
      };
    } catch (e) {
      rethrow;
    }
  }

  // Request Management
  Future<void> addRequest(RequestModel request) async {
    try {
      await _firestore.collection('requests').add(request.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  Future<List<RequestModel>> getRequests({
    String? bloodGroup,
    String? city,
    String? state,
    RequestStatus? status,
    int limit = 50,
  }) async {
    try {
      Query query = _firestore.collection('requests').limit(limit);

      if (bloodGroup != null) {
        query = query.where('bloodGroup', isEqualTo: bloodGroup);
      }
      if (city != null) {
        query = query.where('city', isEqualTo: city);
      }
      if (state != null) {
        query = query.where('state', isEqualTo: state);
      }
      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      final snapshot = await query.orderBy('createdAt', descending: true).get();
      return snapshot.docs.map((doc) => RequestModel.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<RequestModel>> getUserRequests(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('requests')
          .where('createdBy', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => RequestModel.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<RequestModel>> getAcceptedRequests(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('requests')
          .where('responders', arrayContains: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => RequestModel.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<UserModel>> getResponderDetails(String requestId) async {
    try {
      final requestDoc = await _firestore.collection('requests').doc(requestId).get();
      if (!requestDoc.exists) return [];

      final responders = List<String>.from(requestDoc.data()?['responders'] ?? []);
      if (responders.isEmpty) return [];

      final users = <UserModel>[];
      for (final responderId in responders) {
        final userDoc = await _firestore.collection('users').doc(responderId).get();
        if (userDoc.exists) {
          users.add(UserModel.fromFirestore(userDoc));
        }
      }

      return users;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateRequestStatus(String requestId, RequestStatus status) async {
    try {
      await _firestore.collection('requests').doc(requestId).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addResponderToRequest(String requestId, String responderId) async {
    try {
      await _firestore.collection('requests').doc(requestId).update({
        'responders': FieldValue.arrayUnion([responderId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> acceptRequest(String requestId, String responderId) async {
    try {
      await addResponderToRequest(requestId, responderId);
      await updateRequestStatus(requestId, RequestStatus.accepted);
    } catch (e) {
      rethrow;
    }
  }

  Future<String?> getRequesterId(String requestId) async {
    try {
      final doc = await _firestore.collection('requests').doc(requestId).get();
      return doc.data()?['createdBy'];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> closeRequest(String requestId) async {
    try {
      await updateRequestStatus(requestId, RequestStatus.closed);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<RequestModel>> getOpenRequests() async {
    try {
      return await getRequests(status: RequestStatus.open);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> closeExpiredRequests() async {
    try {
      final now = DateTime.now();
      final snapshot = await _firestore
          .collection('requests')
          .where('status', isEqualTo: RequestStatus.open.name)
          .where('requiredDate', isLessThan: now.toIso8601String())
          .get();

      for (final doc in snapshot.docs) {
        await updateRequestStatus(doc.id, RequestStatus.expired);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<RequestModel?> getRequestById(String requestId) async {
    try {
      final doc = await _firestore.collection('requests').doc(requestId).get();
      if (doc.exists) {
        return RequestModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> syncUserLastDonationDate(String userId) async {
    try {
      final donations = await getUserDonations(userId);
      if (donations.isNotEmpty) {
        final lastDonation = donations.first.acceptedAt;
        await _firestore.collection('users').doc(userId).update({
          'lastDonationDate': lastDonation.toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<DateTime?> getLastDonationDateFromHistory(String userId) async {
    try {
      final donations = await getUserDonations(userId);
      return donations.isNotEmpty ? donations.first.acceptedAt : null;
    } catch (e) {
      rethrow;
    }
  }
}
