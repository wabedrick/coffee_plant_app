import 'package:dartz/dartz.dart';
import '../repositories/disease_repository.dart';
import '../../data/models/prediction_result.dart';

/// Use case for detecting disease from an image
class DetectDiseaseUseCase {
  final DiseaseRepository _repository;

  DetectDiseaseUseCase(this._repository);

  /// Execute the use case
  Future<Either<String, PredictionResult>> call(String imagePath) async {
    // Validate input
    if (imagePath.isEmpty) {
      return const Left('Image path cannot be empty');
    }

    // Ensure model is initialized before detection
    final initResult = await _repository.initializeModel();
    if (initResult.isLeft()) {
      return Left(
        'Model initialization failed: ${initResult.fold((l) => l, (_) => "")}',
      );
    }

    // Perform disease detection
    return await _repository.detectDisease(imagePath);
  }
}
