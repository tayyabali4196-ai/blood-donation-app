import 'package:riverpod/riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/donation_model.dart';
import '../models/request_model.dart';
import 'firestore_service.dart';
import 'donation_request_service.dart';
import 'auth_service.dart';

// Firestore Service Provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// Auth Service Provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Donation Request Service Provider
final donationRequestServiceProvider = Provider<DonationRequestService>((ref) {
  return DonationRequestService();
});

// Auth State Provider - listens to FirebaseAuth authStateChanges
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Current User Stream Provider
final currentUserStreamProvider = StreamProvider<UserModel?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges.asyncMap((user) async {
    if (user != null) {
      return await authService.getCurrentUser();
    }
    return null;
  });
});

// Current User Provider
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getCurrentUser();
});

// User Donations Stream Provider
final userDonationsStreamProvider = StreamProvider.family<List<DonationModel>, String>((ref, userId) {
  final firestore = FirebaseFirestore.instance;
  return firestore
      .collection('donations')
      .where('donorUid', isEqualTo: userId)
      .orderBy('acceptedAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => DonationModel.fromFirestore(doc)).toList());
});

// User Requests Stream Provider
final userRequestsStreamProvider = StreamProvider.family<List<RequestModel>, String>((ref, userId) {
  final firestore = FirebaseFirestore.instance;
  return firestore
      .collection('requests')
      .where('createdBy', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => RequestModel.fromFirestore(doc)).toList());
});

// User Accepted Requests Stream Provider
final userAcceptedRequestsStreamProvider = StreamProvider.family<List<RequestModel>, String>((ref, userId) {
  if (userId.isEmpty) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).getUserAcceptedRequestsStream(userId);
});

// Active Requests Stream Provider
final activeRequestsStreamProvider = StreamProvider<List<RequestModel>>((ref) {
  return ref.watch(firestoreServiceProvider).getActiveRequestsStream();
});

// Open Requests Stream Provider
final openRequestsStreamProvider = StreamProvider<List<RequestModel>>((ref) {
  final firestore = FirebaseFirestore.instance;
  return firestore
      .collection('requests')
      .where('status', isEqualTo: 'open')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => RequestModel.fromFirestore(doc)).toList());
});

// Donors Stream Provider
final donorsStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final firestore = FirebaseFirestore.instance;
  return firestore
      .collection('users')
      .where('isDonor', isEqualTo: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
});

// User Donation Stats Provider
final userDonationStatsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final donationRequestService = ref.watch(donationRequestServiceProvider);
  return await donationRequestService.getUserDonationStats(userId);
});

// Can User Donate Provider
final canUserDonateProvider = FutureProvider.family<bool, String>((ref, userId) async {
  final donationRequestService = ref.watch(donationRequestServiceProvider);
  return await donationRequestService.canUserDonate(userId);
});

// Days Until Can Donate Provider
final daysUntilCanDonateProvider = FutureProvider.family<int, String>((ref, userId) async {
  final donationRequestService = ref.watch(donationRequestServiceProvider);
  return await donationRequestService.getDaysUntilCanDonate(userId);
});

// Community Impact Statistics Providers
final communityImpactStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return await firestoreService.getCommunityImpactStats();
});

final communityImpactStatsStreamProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getCommunityImpactStatsStream();
});

// User Stream Provider for home screen
final userStreamProvider =
    StreamProvider.family<UserModel?, String>((ref, uid) {
  if (uid.isEmpty) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).getUserStream(uid);
});

// Recent Requests Stream Provider for home screen
final recentRequestsStreamProvider = StreamProvider<List<RequestModel>>((ref) {
  return ref.watch(firestoreServiceProvider).getRequestsStream();
});
