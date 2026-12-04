import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cme_credit.dart';
import '../../domain/entities/cme_summary.dart';

enum CmeStatus { initial, loading, loaded, submitting, success, failure }

class CmeState extends Equatable {
  final CmeStatus status;
  final List<CmeCredit> credits;
  final CmeSummary? summary;
  final Failure? failure;
  final String? message;

  const CmeState({
    this.status = CmeStatus.initial,
    this.credits = const [],
    this.summary,
    this.failure,
    this.message,
  });

  bool get isLoading => status == CmeStatus.loading;
  bool get isSubmitting => status == CmeStatus.submitting;

  CmeState copyWith({
    CmeStatus? status,
    List<CmeCredit>? credits,
    CmeSummary? summary,
    Failure? failure,
    String? message,
    bool clearFailure = false,
  }) {
    return CmeState(
      status: status ?? this.status,
      credits: credits ?? this.credits,
      summary: summary ?? this.summary,
      failure: clearFailure ? null : (failure ?? this.failure),
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, credits, summary, failure, message];
}
