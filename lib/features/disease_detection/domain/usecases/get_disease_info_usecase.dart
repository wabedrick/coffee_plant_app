import 'package:dartz/dartz.dart';
import '../repositories/disease_repository.dart';
import '../entities/disease_entity.dart';

/// Use case for getting detailed disease information
class GetDiseaseInfoUseCase {
  final DiseaseRepository _repository;

  GetDiseaseInfoUseCase(this._repository);

  /// Execute the use case
  Future<Either<String, DiseaseEntity>> call(String diseaseName) async {
    // Validate input
    if (diseaseName.isEmpty) {
      return const Left('Disease name cannot be empty');
    }

    // Get disease information
    return await _repository.getDiseaseInfo(diseaseName);
  }
}
