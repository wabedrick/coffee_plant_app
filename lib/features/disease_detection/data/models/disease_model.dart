import 'package:equatable/equatable.dart';
import '../../domain/entities/disease_entity.dart';

/// Data model for disease information
class DiseaseModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<String> symptoms;
  final List<String> treatments;
  final String severity;
  final String? imageUrl;
  final List<String> resources;

  const DiseaseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.symptoms,
    required this.treatments,
    required this.severity,
    this.resources = const [],
    this.imageUrl,
  });

  /// Convert to domain entity
  DiseaseEntity toEntity() {
    return DiseaseEntity(
      id: id,
      name: name,
      description: description,
      symptoms: symptoms,
      treatments: treatments,
      severity: severity,
      resources: resources,
      imageUrl: imageUrl,
    );
  }

  /// Create from domain entity
  factory DiseaseModel.fromEntity(DiseaseEntity entity) {
    return DiseaseModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      symptoms: entity.symptoms,
      treatments: entity.treatments,
      severity: entity.severity,
      resources: entity.resources,
      imageUrl: entity.imageUrl,
    );
  }

  /// Create from JSON
  factory DiseaseModel.fromJson(Map<String, dynamic> json) {
    return DiseaseModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      symptoms: (json['symptoms'] as List<dynamic>).cast<String>(),
      treatments: (json['treatments'] as List<dynamic>).cast<String>(),
      severity: json['severity'] as String,
      resources:
          (json['resources'] as List<dynamic>?)?.cast<String>() ?? const [],
      imageUrl: json['imageUrl'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'symptoms': symptoms,
      'treatments': treatments,
      'severity': severity,
      'resources': resources,
      'imageUrl': imageUrl,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    symptoms,
    treatments,
    severity,
    imageUrl,
    resources,
  ];
}
