import 'package:dartz/dartz.dart';
import '../repositories/disease_repository.dart';

/// Use case for initializing the ML model
class InitializeModelUseCase {
  final DiseaseRepository _repository;

  InitializeModelUseCase(this._repository);

  /// Execute the use case
  Future<Either<String, void>> call() async {
    return await _repository.initializeModel();
  }
}
