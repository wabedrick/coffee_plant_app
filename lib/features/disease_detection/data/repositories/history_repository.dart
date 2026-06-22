import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../models/detection_history.dart';
import '../models/prediction_result.dart';

/// Repository for managing detection history in Firestore
class HistoryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'detection_history';

  /// Save detection to history
  Future<Either<String, DetectionHistory>> saveDetection({
    required String userId,
    required String imagePath,
    String? imageUrl,
    required PredictionResult prediction,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();

      final history = DetectionHistory(
        id: docRef.id,
        userId: userId,
        imagePath: imagePath,
        imageUrl: imageUrl,
        detectedDisease: prediction.detectedDisease,
        confidence: prediction.confidence,
        allPredictions: prediction.allPredictions,
        timestamp: prediction.timestamp,
      );

      await docRef.set(history.toFirestore());

      return Right(history);
    } on FirebaseException catch (e) {
      return Left('Failed to save detection: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Failed to save detection: $e');
    }
  }

  /// Get user's detection history
  Future<Either<String, List<DetectionHistory>>> getUserHistory(
    String userId, {
    int limit = 50,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      final history = querySnapshot.docs
          .map((doc) => DetectionHistory.fromFirestore(doc))
          .toList();

      return Right(history);
    } on FirebaseException catch (e) {
      return Left('Failed to get history: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Failed to get history: $e');
    }
  }

  /// Get history stream for real-time updates
  Stream<List<DetectionHistory>> getUserHistoryStream(
    String userId, {
    int limit = 50,
  }) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DetectionHistory.fromFirestore(doc))
              .toList(),
        );
  }

  /// Delete a detection from history
  Future<Either<String, void>> deleteDetection(String detectionId) async {
    try {
      await _firestore.collection(_collection).doc(detectionId).delete();
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left('Failed to delete: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Failed to delete: $e');
    }
  }

  /// Get detection by ID
  Future<Either<String, DetectionHistory>> getDetectionById(
    String detectionId,
  ) async {
    try {
      final doc = await _firestore
          .collection(_collection)
          .doc(detectionId)
          .get();

      if (!doc.exists) {
        return const Left('Detection not found');
      }

      return Right(DetectionHistory.fromFirestore(doc));
    } on FirebaseException catch (e) {
      return Left('Failed to get detection: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Failed to get detection: $e');
    }
  }

  /// Get statistics for user
  Future<Either<String, Map<String, dynamic>>> getUserStatistics(
    String userId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      final totalDetections = querySnapshot.docs.length;

      // Count diseases
      final diseaseCounts = <String, int>{};
      for (final doc in querySnapshot.docs) {
        final history = DetectionHistory.fromFirestore(doc);
        diseaseCounts[history.detectedDisease] =
            (diseaseCounts[history.detectedDisease] ?? 0) + 1;
      }

      // Find most common disease
      String? mostCommonDisease;
      int maxCount = 0;
      diseaseCounts.forEach((disease, count) {
        if (count > maxCount) {
          maxCount = count;
          mostCommonDisease = disease;
        }
      });

      return Right({
        'totalDetections': totalDetections,
        'diseaseCounts': diseaseCounts,
        'mostCommonDisease': mostCommonDisease,
      });
    } on FirebaseException catch (e) {
      return Left('Failed to get statistics: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Failed to get statistics: $e');
    }
  }

  /// Clear all user history
  Future<Either<String, void>> clearUserHistory(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      // Delete in batch
      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      return const Right(null);
    } on FirebaseException catch (e) {
      return Left('Failed to clear history: ${e.message ?? e.code}');
    } catch (e) {
      return Left('Failed to clear history: $e');
    }
  }
}
