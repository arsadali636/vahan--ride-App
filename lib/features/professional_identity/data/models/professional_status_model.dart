import 'package:equatable/equatable.dart';

/// Wire and domain model for doctor's professional status.
///
/// Mirrors `ProfessionalStatusUpdate` in OpenAPI.
class ProfessionalStatusModel extends Equatable {
  final bool? openToOpportunities;
  final String? careerVisibility;

  const ProfessionalStatusModel({
    this.openToOpportunities,
    this.careerVisibility,
  });

  factory ProfessionalStatusModel.fromJson(Map<String, dynamic> json) {
    return ProfessionalStatusModel(
      openToOpportunities: json['open_to_opportunities'] as bool?,
      careerVisibility: json['career_visibility'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (openToOpportunities != null)
        'open_to_opportunities': openToOpportunities,
      if (careerVisibility != null) 'career_visibility': careerVisibility,
    };
  }

  @override
  List<Object?> get props => [openToOpportunities, careerVisibility];
}
