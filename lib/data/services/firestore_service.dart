import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/request_model.dart';
import '../models/donation_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Users Collection
  Future<void> createUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(user.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      rethrow;
    }
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  Stream<List<UserModel>> getDonorsStream() {
    return _firestore
        .collection('users')
        .where('isDonor', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  // Requests Collection
  Future<String> createRequest(RequestModel request) async {
    try {
      final docRef =
          await _firestore.collection('requests').add(request.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateRequest(
      String requestId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('requests').doc(requestId).update(data);
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<RequestModel>> getRequestsStream() {
    return _firestore
        .collection('requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RequestModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<RequestModel>> getUserRequestsStream(String userId) {
    return _firestore
        .collection('requests')
        .where('createdBy', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RequestModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<RequestModel>> getUserAcceptedRequestsStream(String userId) {
    return _firestore
        .collection('requests')
        .where('responders', arrayContains: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RequestModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<RequestModel>> getActiveRequestsStream() {
    return _firestore
        .collection('requests')
        .where('status', whereIn: ['active', 'open'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RequestModel.fromFirestore(doc))
            .toList());
  }

  Future<bool> canDonorAcceptRequest(String donorUid) async {
    try {
      final donorDoc = await _firestore.collection('users').doc(donorUid).get();
      if (!donorDoc.exists) return false;

      final donor = UserModel.fromFirestore(donorDoc);
      
      // Check if donor has donated before
      if (donor.lastDonationDate == null) return true;

      // Check if 56 days (8 weeks) have passed since last donation
      final daysSinceLastDonation = DateTime.now().difference(donor.lastDonationDate!).inDays;
      return daysSinceLastDonation >= 56;
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getDaysUntilEligible(String donorUid) async {
    try {
      final donorDoc = await _firestore.collection('users').doc(donorUid).get();
      if (!donorDoc.exists) return 0;

      final donor = UserModel.fromFirestore(donorDoc);
      
      if (donor.lastDonationDate == null) return 0;

      final daysSinceLastDonation = DateTime.now().difference(donor.lastDonationDate!).inDays;
      if (daysSinceLastDonation >= 56) return 0;

      return 56 - daysSinceLastDonation;
    } catch (e) {
      rethrow;
    }
  }

  // Donations Collection
  Future<void> createDonation({
    required String requestId,
    required String donorUid,
  }) async {
    try {
      // Check if donor is eligible to donate
      final canAccept = await canDonorAcceptRequest(donorUid);
      if (!canAccept) {
        final daysUntilEligible = await getDaysUntilEligible(donorUid);
        throw Exception('You must wait $daysUntilEligible more days before donating again.');
      }

      // Get request details
      final requestDoc =
          await _firestore.collection('requests').doc(requestId).get();
      if (!requestDoc.exists) throw Exception('Request not found');

      final request = RequestModel.fromFirestore(requestDoc);

      // Get donor details
      final donorDoc = await _firestore.collection('users').doc(donorUid).get();
      if (!donorDoc.exists) throw Exception('Donor not found');

      final donor = UserModel.fromFirestore(donorDoc);

      // Create donation record
      final donation = DonationModel(
        id: '', // Will be set by Firestore
        requestId: requestId,
        donorUid: donorUid,
        donorName: donor.fullName,
        recipientUid: request.createdBy,
        recipientName: request.createdByName,
        bloodGroup: request.bloodGroup,
        units: request.units,
        hospital: request.hospital,
        status: DonationStatus.pending,
        acceptedAt: DateTime.now(),
      );

      // Add donor to request responders and update request status
      final updatedResponders = [...request.responders, donorUid];

      await _firestore.runTransaction((transaction) async {
        // Create donation
        final donationRef = _firestore.collection('donations').doc();
        transaction.set(donationRef, donation.toFirestore());

        // Update request with new responder
        transaction.update(
          _firestore.collection('requests').doc(requestId),
          {
            'responders': updatedResponders,
            'status': RequestStatus.accepted.name,
          },
        );

        // Update donor's last donation date
        transaction.update(
          _firestore.collection('users').doc(donorUid),
          {
            'lastDonationDate': Timestamp.fromDate(DateTime.now()),
          },
        );
      });
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<DonationModel>> getUserDonationsStream(String userId) {
    return _firestore
        .collection('donations')
        .where('donorUid', isEqualTo: userId)
        .orderBy('acceptedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DonationModel.fromFirestore(doc))
            .toList());
  }

  Future<void> updateDonation(
      String donationId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('donations').doc(donationId).update(data);
    } catch (e) {
      rethrow;
    }
  }

  // Community Impact Statistics Methods
  Future<Map<String, dynamic>> getCommunityImpactStats() async {
    try {
      // Get active donors count
      final donorsSnapshot = await _firestore
          .collection('users')
          .where('isDonor', isEqualTo: true)
          .get();
      final activeDonors = donorsSnapshot.docs.length;

      // Get total completed donations (lives saved)
      final donationsSnapshot = await _firestore
          .collection('donations')
          .where('status', isEqualTo: DonationStatus.completed.name)
          .get();
      final livesSaved = donationsSnapshot.docs.length;

      // Get active requests count
      final activeRequestsSnapshot = await _firestore
          .collection('requests')
          .where('status', whereIn: [
        RequestStatus.open.name,
        RequestStatus.accepted.name
      ]).get();
      final activeRequests = activeRequestsSnapshot.docs.length;

      // Get this month's donations
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final thisMonthSnapshot = await _firestore
          .collection('donations')
          .where('acceptedAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .get();
      final thisMonthDonations = thisMonthSnapshot.docs.length;

      return {
        'activeDonors': activeDonors,
        'livesSaved': livesSaved,
        'activeRequests': activeRequests,
        'thisMonthDonations': thisMonthDonations,
      };
    } catch (e) {
      rethrow;
    }
  }

  Stream<Map<String, dynamic>> getCommunityImpactStatsStream() {
    return Stream.periodic(const Duration(minutes: 5), (_) async {
      return await getCommunityImpactStats();
    }).asyncMap((future) => future);
  }
}
