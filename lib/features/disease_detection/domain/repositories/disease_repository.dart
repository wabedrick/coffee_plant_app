import 'package:dartz/dartz.dart';
import '../entities/disease_entity.dart';
import '../../data/models/prediction_result.dart';

/// Abstract repository for disease detection operations
abstract class DiseaseRepository {
  /// Detect disease from an image path
  Future<Either<String, PredictionResult>> detectDisease(String imagePath);

  /// Get detailed information about a specific disease
  Future<Either<String, DiseaseEntity>> getDiseaseInfo(String diseaseName);

  /// Get all diseases in the database
  Future<Either<String, List<DiseaseEntity>>> getAllDiseases();

  /// Initialize the ML model
  Future<Either<String, void>> initializeModel();
}
