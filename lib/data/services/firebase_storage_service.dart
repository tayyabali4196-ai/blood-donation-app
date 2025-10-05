// import 'dart:io';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:path/path.dart' as path;

// final firebaseStorageServiceProvider = Provider<FirebaseStorageService>((ref) {
//   return FirebaseStorageService();
// });

// class FirebaseStorageService {
//   final FirebaseStorage _storage = FirebaseStorage.instance;

//   Future<String?> uploadProfileImageWithProgress(File imageFile,
//       {required String userId,
//       required Null Function(dynamic progress) onProgress}) async {
//     try {
//       // Create a unique filename
//       final String fileName =
//           'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';

//       // Create reference to Firebase Storage
//       final Reference ref =
//           _storage.ref().child('profile_images').child(fileName);

//       // Set metadata
//       final SettableMetadata metadata = SettableMetadata(
//         contentType: 'image/jpeg',
//         customMetadata: {
//           'userId': userId,
//           'uploadedAt': DateTime.now().toIso8601String(),
//         },
//       );

//       // Upload file
//       final UploadTask uploadTask = ref.putFile(imageFile, metadata);

//       // Listen to progress
//       uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
//         final progress = snapshot.bytesTransferred / snapshot.totalBytes;
//         onProgress(progress);
//       });

//       // Wait for upload to complete
//       final TaskSnapshot snapshot = await uploadTask;

//       // Get download URL
//       final String downloadUrl = await snapshot.ref.getDownloadURL();

//       return downloadUrl;
//     } on FirebaseException catch (e) {
//       throw Exception('Firebase Storage Error: ${e.message}');
//     } catch (e) {
//       throw Exception('Upload failed: $e');
//     }
//   }

//   Future<String?> uploadProfileImage(File imageFile, String userId) async {
//     try {
//       // Create a unique filename
//       final String fileName =
//           'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';

//       // Create reference to Firebase Storage
//       final Reference ref =
//           _storage.ref().child('profile_images').child(fileName);

//       // Set metadata
//       final SettableMetadata metadata = SettableMetadata(
//         contentType: 'image/jpeg',
//         customMetadata: {
//           'userId': userId,
//           'uploadedAt': DateTime.now().toIso8601String(),
//         },
//       );

//       // Upload file
//       final UploadTask uploadTask = ref.putFile(imageFile, metadata);

//       // Wait for upload to complete
//       final TaskSnapshot snapshot = await uploadTask;

//       // Get download URL
//       final String downloadUrl = await snapshot.ref.getDownloadURL();

//       return downloadUrl;
//     } on FirebaseException catch (e) {
//       throw Exception('Firebase Storage Error: ${e.message}');
//     } catch (e) {
//       throw Exception('Upload failed: $e');
//     }
//   }

//   Future<String?> uploadRequestImage(
//       File imageFile, String userId, String requestId) async {
//     try {
//       // Create a unique filename
//       final String fileName =
//           'request_${requestId}_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';

//       // Create reference to Firebase Storage
//       final Reference ref =
//           _storage.ref().child('request_images').child(fileName);

//       // Set metadata
//       final SettableMetadata metadata = SettableMetadata(
//         contentType: 'image/jpeg',
//         customMetadata: {
//           'userId': userId,
//           'requestId': requestId,
//           'uploadedAt': DateTime.now().toIso8601String(),
//         },
//       );

//       // Upload file
//       final UploadTask uploadTask = ref.putFile(imageFile, metadata);

//       // Wait for upload to complete
//       final TaskSnapshot snapshot = await uploadTask;

//       // Get download URL
//       final String downloadUrl = await snapshot.ref.getDownloadURL();

//       return downloadUrl;
//     } on FirebaseException catch (e) {
//       throw Exception('Firebase Storage Error: ${e.message}');
//     } catch (e) {
//       throw Exception('Upload failed: $e');
//     }
//   }

//   Future<void> deleteImage(String imageUrl) async {
//     try {
//       // Extract the path from the URL
//       final Reference ref = _storage.refFromURL(imageUrl);
//       await ref.delete();
//     } on FirebaseException catch (e) {
//       throw Exception('Failed to delete image: ${e.message}');
//     } catch (e) {
//       throw Exception('Delete failed: $e');
//     }
//   }

//   // Get upload progress stream
//   Stream<double> getUploadProgress(UploadTask uploadTask) {
//     return uploadTask.snapshotEvents.map((TaskSnapshot snapshot) {
//       return snapshot.bytesTransferred / snapshot.totalBytes;
//     });
//   }
// }
