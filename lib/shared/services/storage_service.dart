import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as path;

/// Cloud storage service for Firebase Storage operations
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload image to Firebase Storage
  Future<Either<String, String>> uploadImage({
    required String filePath,
    required String userId,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return const Left('File does not exist');
      }

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(filePath);
      final fileName = 'detection_$timestamp$extension';
      final storagePath = 'users/$userId/detections/$fileName';

      // Upload file
      final ref = _storage.ref().child(storagePath);
      final uploadTask = ref.putFile(file);

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return Right(downloadUrl);
    } on FirebaseException catch (e) {
      return Left('Upload failed: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Upload failed: $e');
    }
  }

  /// Delete image from Firebase Storage
  Future<Either<String, void>> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left('Delete failed: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Delete failed: $e');
    }
  }

  /// Get image metadata
  Future<Either<String, FullMetadata>> getImageMetadata(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      final metadata = await ref.getMetadata();
      return Right(metadata);
    } on FirebaseException catch (e) {
      return Left('Get metadata failed: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Get metadata failed: $e');
    }
  }
}
