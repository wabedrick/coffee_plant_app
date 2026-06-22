import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Detection history entry stored in Firestore
class DetectionHistory extends Equatable {
  final String id;
  final String userId;
  final String imagePath;
  final String? imageUrl; // Cloud storage URL
  final String detectedDisease;
  final double confidence;
  final Map<String, double> allPredictions;
  final DateTime timestamp;

  const DetectionHistory({
    required this.id,
    required this.userId,
    required this.imagePath,
    this.imageUrl,
    required this.detectedDisease,
    required this.confidence,
    required this.allPredictions,
    required this.timestamp,
  });

  /// Create from Firestore document
  factory DetectionHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DetectionHistory(
      id: doc.id,
      userId: data['userId'] as String,
      imagePath: data['imagePath'] as String,
      imageUrl: data['imageUrl'] as String?,
      detectedDisease: data['detectedDisease'] as String,
      confidence: (data['confidence'] as num).toDouble(),
      allPredictions: Map<String, double>.from(
        (data['allPredictions'] as Map).map(
          (key, value) => MapEntry(key.toString(), (value as num).toDouble()),
        ),
      ),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'detectedDisease': detectedDisease,
      'confidence': confidence,
      'allPredictions': allPredictions,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Create from JSON
  factory DetectionHistory.fromJson(Map<String, dynamic> json) {
    return DetectionHistory(
      id: json['id'] as String,
      userId: json['userId'] as String,
      imagePath: json['imagePath'] as String,
      imageUrl: json['imageUrl'] as String?,
      detectedDisease: json['detectedDisease'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      allPredictions: Map<String, double>.from(json['allPredictions'] as Map),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'detectedDisease': detectedDisease,
      'confidence': confidence,
      'allPredictions': allPredictions,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Get formatted timestamp
  String get formattedTimestamp {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  /// Get confidence as percentage
  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  @override
  List<Object?> get props => [
    id,
    userId,
    imagePath,
    imageUrl,
    detectedDisease,
    confidence,
    allPredictions,
    timestamp,
  ];
}
