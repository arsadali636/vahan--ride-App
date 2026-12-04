import 'package:equatable/equatable.dart';

import '../../domain/entities/cme_summary.dart';

/// Wire model for `CMESummaryOut`.
class CmeSummaryModel extends Equatable {
  final double totalCredits;
  final double verifiedCredits;
  final double pendingCredits;
  final int totalEntries;

  const CmeSummaryModel({
    required this.totalCredits,
    required this.verifiedCredits,
    required this.pendingCredits,
    required this.totalEntries,
  });

  factory CmeSummaryModel.fromJson(Map<String, dynamic> json) {
    return CmeSummaryModel(
      totalCredits: (json['total_credits'] as num? ?? 0).toDouble(),
      verifiedCredits: (json['verified_credits'] as num? ?? 0).toDouble(),
      pendingCredits: (json['pending_credits'] as num? ?? 0).toDouble(),
      totalEntries: json['total_entries'] as int? ?? 0,
    );
  }

  CmeSummary toEntity() {
    return CmeSummary(
      totalCredits: totalCredits,
      verifiedCredits: verifiedCredits,
      pendingCredits: pendingCredits,
      totalEntries: totalEntries,
    );
  }

  @override
  List<Object?> get props => [
    totalCredits,
    verifiedCredits,
    pendingCredits,
    totalEntries,
  ];
}
