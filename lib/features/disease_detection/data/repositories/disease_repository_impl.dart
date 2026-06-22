import 'package:dartz/dartz.dart';
import '../../domain/repositories/disease_repository.dart';
import '../../domain/entities/disease_entity.dart';
import '../models/prediction_result.dart';
import '../../../../shared/services/disease_classifier_service.dart';

/// Implementation of disease repository
class DiseaseRepositoryImpl implements DiseaseRepository {
  final DiseaseClassifierService _classifierService;

  DiseaseRepositoryImpl(this._classifierService);

  @override
  Future<Either<String, void>> initializeModel() async {
    try {
      await _classifierService.initialize();
      return const Right(null);
    } catch (e) {
      return Left('Failed to initialize model: $e');
    }
  }

  @override
  Future<Either<String, PredictionResult>> detectDisease(
    String imagePath,
  ) async {
    try {
      // Run ML inference
      final predictions = await _classifierService.classifyImage(imagePath);

      if (predictions.isEmpty) {
        return const Left('No predictions returned from model');
      }

      // Create prediction result
      final result = PredictionResult.fromPredictions(predictions);
      return Right(result);
    } catch (e) {
      return Left('Failed to detect disease: $e');
    }
  }

  @override
  Future<Either<String, DiseaseEntity>> getDiseaseInfo(
    String diseaseName,
  ) async {
    try {
      // Get disease information from the disease database
      final disease = _getDiseaseFromDatabase(diseaseName);

      if (disease == null) {
        return Left('Disease information not found for: $diseaseName');
      }

      return Right(disease);
    } catch (e) {
      return Left('Failed to get disease info: $e');
    }
  }

  @override
  Future<Either<String, List<DiseaseEntity>>> getAllDiseases() async {
    try {
      final diseases = _allDiseasesDatabase;
      return Right(diseases);
    } catch (e) {
      return Left('Failed to get all diseases: $e');
    }
  }

  /// Get disease information from local database
  DiseaseEntity? _getDiseaseFromDatabase(String diseaseName) {
    return _allDiseasesDatabase.firstWhere(
      (d) => d.name.toLowerCase() == diseaseName.toLowerCase(),
      orElse: () => _createDefaultDisease(diseaseName),
    );
  }

  /// Create default disease entity
  DiseaseEntity _createDefaultDisease(String diseaseName) {
    return DiseaseEntity(
      id: diseaseName.toLowerCase().replaceAll(' ', '_'),
      name: diseaseName,
      description: 'Information about $diseaseName',
      symptoms: ['Symptoms to be identified'],
      treatments: ['Treatment recommendations pending'],
      severity: 'Unknown',
    );
  }

  /// Local disease database - In production, this would come from Firebase/API
  static final List<DiseaseEntity> _allDiseasesDatabase = [
    const DiseaseEntity(
      id: 'health',
      name: 'Health',
      description:
          'The coffee plant appears to be healthy with no visible signs of disease. '
          'The leaves show normal color, texture, and growth patterns.',
      symptoms: [
        'Vibrant green leaves',
        'No spots or discoloration',
        'Normal leaf size and shape',
        'Good plant vigor',
        'Healthy stem and branches',
      ],
      treatments: [
        'Continue regular maintenance',
        'Monitor plant regularly for early disease detection',
        'Ensure proper watering and fertilization',
        'Maintain good air circulation',
        'Apply preventive measures during wet season',
      ],
      severity: 'None',
      resources: ['https://plantvillage.psu.edu/topics/coffee/infos'],
    ),
    const DiseaseEntity(
      id: 'leafrust',
      name: 'LeafRust',
      description:
          'Coffee leaf rust is driven by the fungus Hemileia vastatrix, which erupts as yellow-orange uredinia on the undersides of leaves, strips photosynthetic area, and can slash yields by 15–80% during epidemics like Sri Lanka\'s 19th-century collapse or the 2012 Central American outbreak. '
          'Spores germinate within 24–48 hours when leaves stay wet between 16–28 °C, so dense, humid canopies accelerate spread and defoliation. '
          'More info: https://en.wikipedia.org/wiki/Coffee_leaf_rust | https://plantvillage.psu.edu/topics/coffee/infos/diseases_and_pests_description_uses_propagation.',
      symptoms: [
        'Yellow-orange powdery spots on leaf undersides',
        'Circular lesions about 1-2 cm in diameter',
        'Premature leaf drop',
        'Reduced berry production',
        'Weakened plant vigor',
        'Rusty appearance on affected leaves',
      ],
      treatments: [
        'Apply copper-based fungicides (e.g., Copper hydroxide)',
        'Remove and destroy infected leaves immediately',
        'Improve air circulation by proper pruning',
        'Apply systemic fungicides (Triazoles) for severe cases',
        'Ensure proper nutrition with balanced fertilizers',
        'Plant resistant varieties if replanting',
        'Avoid overhead irrigation',
      ],
      severity: 'High',
      resources: [
        'https://en.wikipedia.org/wiki/Coffee_leaf_rust',
        'https://plantvillage.psu.edu/topics/coffee/infos/diseases_and_pests_description_uses_propagation',
      ],
    ),
    const DiseaseEntity(
      id: 'mealybugs',
      name: 'Mealybugs',
      description:
          'Mealybugs (Pseudococcidae) are wax-covered sap feeders that hide in crevices, tap phloem, and excrete honeydew that fuels sooty mold while attracting protective ants, which makes outbreaks persistent on shaded coffee. '
          'Heavy infestations stunt shoots, warp leaves, and can vector viruses while weakening flowering wood. '
          'More info: https://en.wikipedia.org/wiki/Mealybug | https://plantvillage.psu.edu/topics/coffee/infos.',
      symptoms: [
        'White cottony masses on stems, leaves, and berries',
        'Sticky honeydew secretions on leaves',
        'Black sooty mold on honeydew',
        'Yellowing and wilting of leaves',
        'Stunted plant growth',
        'Premature leaf and berry drop',
      ],
      treatments: [
        'Remove mealybugs manually with cotton swabs dipped in alcohol',
        'Spray with neem oil or insecticidal soap',
        'Apply systemic insecticides for severe infestations',
        'Introduce natural predators (ladybugs, lacewings)',
        'Prune heavily infested parts',
        'Maintain proper plant hygiene',
        'Monitor regularly for early detection',
      ],
      severity: 'Medium',
      resources: [
        'https://en.wikipedia.org/wiki/Mealybug',
        'https://plantvillage.psu.edu/topics/coffee/infos',
      ],
    ),
    const DiseaseEntity(
      id: 'twigborer',
      name: 'TwigBorer',
      description:
          'The black twig borer (Xylosandrus compactus) is a 2 mm ambrosia beetle that tunnels into pencil-sized coffee twigs, inoculates symbiotic fungi, and causes sudden “flagging” of the foliage beyond the gallery; repeated attacks kill bearing branches. '
          'Females carry spores to new twigs every ~30 days, so sanitation pruning and airflow are critical in dense plantings. '
          'More info: https://en.wikipedia.org/wiki/Xylosandrus_compactus | http://entnemdept.ufl.edu/creatures/trees/black_twig_borer.htm.',
      symptoms: [
        'Small entry holes on stems and branches',
        'Wilting of affected branches',
        'Dieback of stems and twigs',
        'Sawdust-like frass around entry holes',
        'Branch breakage at infested points',
        'Reduced plant vigor and yield',
      ],
      treatments: [
        'Prune and burn infested branches immediately',
        'Apply systemic insecticides to protect healthy wood',
        'Use contact insecticides at entry holes',
        'Remove and destroy severely infested plants',
        'Maintain plant health through proper fertilization',
        'Avoid plant stress from drought',
        'Regular monitoring and early intervention',
        'Use pheromone traps for monitoring beetle population',
      ],
      severity: 'High',
      resources: [
        'https://en.wikipedia.org/wiki/Xylosandrus_compactus',
        'http://entnemdept.ufl.edu/creatures/trees/black_twig_borer.htm',
      ],
    ),
  ];
}
