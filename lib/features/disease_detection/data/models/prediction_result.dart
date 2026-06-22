import 'package:equatable/equatable.dart';

/// Prediction result from ML model
class PredictionResult extends Equatable {
  final String detectedDisease;
  final double confidence;
  final Map<String, double> allPredictions;
  final DateTime timestamp;

  const PredictionResult({
    required this.detectedDisease,
    required this.confidence,
    required this.allPredictions,
    required this.timestamp,
  });

  /// Create from predictions map
  factory PredictionResult.fromPredictions(Map<String, double> predictions) {
    // Find the disease with highest confidence
    var maxEntry = predictions.entries.first;
    for (var entry in predictions.entries) {
      if (entry.value > maxEntry.value) {
        maxEntry = entry;
      }
    }

    return PredictionResult(
      detectedDisease: maxEntry.key,
      confidence: maxEntry.value,
      allPredictions: predictions,
      timestamp: DateTime.now(),
    );
  }

  /// Get sorted predictions (highest to lowest)
  List<MapEntry<String, double>> get sortedPredictions {
    final entries = allPredictions.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  /// Format confidence as percentage
  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  /// Check if prediction is reliable (above threshold)
  bool get isReliable => confidence >= 0.7;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'detectedDisease': detectedDisease,
      'confidence': confidence,
      'allPredictions': allPredictions,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create from JSON
  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      detectedDisease: json['detectedDisease'] as String,
      confidence: json['confidence'] as double,
      allPredictions: Map<String, double>.from(json['allPredictions'] as Map),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  @override
  List<Object?> get props => [
    detectedDisease,
    confidence,
    allPredictions,
    timestamp,
  ];
}
