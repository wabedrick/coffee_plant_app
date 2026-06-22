import 'package:equatable/equatable.dart';

/// Disease entity representing a coffee plant disease
class DiseaseEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<String> symptoms;
  final List<String> treatments;
  final String severity;
  final String? imageUrl;
  final List<String> resources;

  const DiseaseEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.symptoms,
    required this.treatments,
    required this.severity,
    this.resources = const [],
    this.imageUrl,
  });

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
