import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/services/disease_classifier_service.dart';
import '../../domain/repositories/disease_repository.dart';
import '../../domain/usecases/detect_disease_usecase.dart';
import '../../domain/usecases/get_disease_info_usecase.dart';
import '../../domain/usecases/initialize_model_usecase.dart';
import '../../data/repositories/disease_repository_impl.dart';
import '../../data/models/prediction_result.dart';
import '../../domain/entities/disease_entity.dart';

// ========== Service Providers ==========

/// Disease classifier service provider
final diseaseClassifierServiceProvider = Provider<DiseaseClassifierService>((
  ref,
) {
  return DiseaseClassifierService();
});

// ========== Repository Providers ==========

/// Disease repository provider
final diseaseRepositoryProvider = Provider<DiseaseRepository>((ref) {
  final classifierService = ref.watch(diseaseClassifierServiceProvider);
  return DiseaseRepositoryImpl(classifierService);
});

// ========== Use Case Providers ==========

/// Initialize model use case provider
final initializeModelUseCaseProvider = Provider<InitializeModelUseCase>((ref) {
  final repository = ref.watch(diseaseRepositoryProvider);
  return InitializeModelUseCase(repository);
});

/// Detect disease use case provider
final detectDiseaseUseCaseProvider = Provider<DetectDiseaseUseCase>((ref) {
  final repository = ref.watch(diseaseRepositoryProvider);
  return DetectDiseaseUseCase(repository);
});

/// Get disease info use case provider
final getDiseaseInfoUseCaseProvider = Provider<GetDiseaseInfoUseCase>((ref) {
  final repository = ref.watch(diseaseRepositoryProvider);
  return GetDiseaseInfoUseCase(repository);
});

// ========== State Providers ==========

/// Detection state
class DetectionState {
  final bool isLoading;
  final PredictionResult? result;
  final String? error;

  const DetectionState({this.isLoading = false, this.result, this.error});

  DetectionState copyWith({
    bool? isLoading,
    PredictionResult? result,
    bool clearResult = false,
    String? error,
    bool clearError = false,
  }) {
    return DetectionState(
      isLoading: isLoading ?? this.isLoading,
      result: clearResult ? null : (result ?? this.result),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Detection notifier
class DetectionNotifier extends StateNotifier<DetectionState> {
  final DetectDiseaseUseCase _detectDiseaseUseCase;

  DetectionNotifier(this._detectDiseaseUseCase) : super(const DetectionState());

  /// Detect disease from image
  Future<void> detectDisease(String imagePath) async {
    state = state.copyWith(
      isLoading: true,
      clearResult: true,
      clearError: true,
    );

    final result = await _detectDiseaseUseCase(imagePath);

    result.fold(
      (error) => state = state.copyWith(
        isLoading: false,
        error: error,
        clearResult: true,
      ),
      (prediction) => state = state.copyWith(
        isLoading: false,
        result: prediction,
        clearError: true,
      ),
    );
  }

  /// Reset state
  void reset() {
    state = const DetectionState();
  }
}

/// Detection state provider
final detectionStateProvider =
    StateNotifierProvider<DetectionNotifier, DetectionState>((ref) {
      final useCase = ref.watch(detectDiseaseUseCaseProvider);
      return DetectionNotifier(useCase);
    });

// ========== Disease Info State ==========

/// Disease info state provider
final diseaseInfoProvider = FutureProvider.family<DiseaseEntity?, String>((
  ref,
  diseaseName,
) async {
  final useCase = ref.watch(getDiseaseInfoUseCaseProvider);
  final result = await useCase(diseaseName);

  return result.fold((error) {
    // Return null on error
    return null;
  }, (disease) => disease);
});

// ========== Model Initialization ==========

/// Model initialization provider
final modelInitializationProvider = FutureProvider<bool>((ref) async {
  final useCase = ref.watch(initializeModelUseCaseProvider);
  final result = await useCase();

  return result.fold(
    (error) {
      print('❌ Model initialization failed: $error');
      return false;
    },
    (_) {
      print('✅ Model initialized successfully');
      return true;
    },
  );
});
