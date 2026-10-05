// lib/models/scholarship.dart
// Represents a scholarship scheme from the 'schemes' table.

class SchemeModel {
  final String code;
  final String name;
  final double? maxIncomeLimit;
  final bool requiresNetJrf;
  final bool requiresTopInstitute;
  final bool requiresForeignAdmit;
  final double estimatedBenefitMin;
  final double estimatedBenefitMax;
  final String? description;
  final String? targetEducationLevel;
  final String legacySource;
  final bool isActive;

  const SchemeModel({
    required this.code,
    required this.name,
    this.description,
    this.targetEducationLevel,
    this.maxIncomeLimit,
    this.requiresNetJrf = false,
    this.requiresTopInstitute = false,
    this.requiresForeignAdmit = false,
    this.estimatedBenefitMin = 0,
    this.estimatedBenefitMax = 0,
    this.legacySource = 'NSP',
    this.isActive = true,
  });

  factory SchemeModel.fromJson(Map<String, dynamic> json) {
    return SchemeModel(
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      targetEducationLevel: json['target_education_level'] as String?,
      maxIncomeLimit: (json['max_income_limit'] as num?)?.toDouble(),
      requiresNetJrf: json['requires_net_jrf'] as bool? ?? false,
      requiresTopInstitute: json['requires_top_institute'] as bool? ?? false,
      requiresForeignAdmit: json['requires_foreign_admit'] as bool? ?? false,
      estimatedBenefitMin: (json['estimated_benefit_min'] as num?)?.toDouble() ?? 0,
      estimatedBenefitMax: (json['estimated_benefit_max'] as num?)?.toDouble() ?? 0,
      legacySource: json['legacy_source'] as String? ?? 'NSP',
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      if (description != null) 'description': description,
      if (targetEducationLevel != null) 'target_education_level': targetEducationLevel,
      'max_income_limit': maxIncomeLimit,
      'requires_net_jrf': requiresNetJrf,
      'requires_top_institute': requiresTopInstitute,
      'requires_foreign_admit': requiresForeignAdmit,
      'estimated_benefit_min': estimatedBenefitMin,
      'estimated_benefit_max': estimatedBenefitMax,
      'legacy_source': legacySource,
      'is_active': isActive,
    };
  }

  String get formattedBenefitRange {
    if (estimatedBenefitMin > 0 && estimatedBenefitMax > 0) {
      return '₹${estimatedBenefitMin.toInt().toString()} - ₹${estimatedBenefitMax.toInt().toString()}';
    } else if (estimatedBenefitMax > 0) {
      return 'Up to ₹${estimatedBenefitMax.toInt().toString()}';
    }
    return 'Full Financial Assistance';
  }
}

/// Backward compatibility alias
typedef ScholarshipModel = SchemeModel;

