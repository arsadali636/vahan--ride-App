import 'package:equatable/equatable.dart';

/// Domain entity representing summary statistics of a doctor's CME credits.
class CmeSummary extends Equatable {
  final double totalCredits;
  final double verifiedCredits;
  final double pendingCredits;
  final int totalEntries;

  const CmeSummary({
    required this.totalCredits,
    required this.verifiedCredits,
    required this.pendingCredits,
    required this.totalEntries,
  });

  @override
  List<Object?> get props => [
    totalCredits,
    verifiedCredits,
    pendingCredits,
    totalEntries,
  ];
}
