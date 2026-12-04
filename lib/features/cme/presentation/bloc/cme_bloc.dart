import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/cme_repository.dart';
import 'cme_event.dart';
import 'cme_state.dart';

class CmeBloc extends Bloc<CmeEvent, CmeState> {
  final CmeRepository repository;

  CmeBloc({required this.repository}) : super(const CmeState()) {
    on<CmeLoadRequested>(_onLoadRequested);
    on<CmeLogRequested>(_onLogRequested);
    on<CmeUploadAndLogRequested>(_onUploadAndLogRequested);
    on<CmeDeleteRequested>(_onDeleteRequested);
  }

  Future<void> _onLoadRequested(
    CmeLoadRequested event,
    Emitter<CmeState> emit,
  ) async {
    emit(state.copyWith(status: CmeStatus.loading, clearFailure: true));
    try {
      final credits = await repository.listCredits();
      final summary = await repository.getSummary();
      emit(
        state.copyWith(
          status: CmeStatus.loaded,
          credits: credits,
          summary: summary,
          message: null,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(status: CmeStatus.failure, failure: e, message: null),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CmeStatus.failure,
          failure: UnexpectedFailure(e.toString()),
          message: null,
        ),
      );
    }
  }

  Future<void> _onLogRequested(
    CmeLogRequested event,
    Emitter<CmeState> emit,
  ) async {
    emit(state.copyWith(status: CmeStatus.submitting, clearFailure: true));
    try {
      await repository.logCredit(
        title: event.title,
        credits: event.credits,
        completionDate: event.completionDate,
        provider: event.provider,
        eventId: event.eventId,
        certificateFileId: event.certificateFileId,
      );
      final credits = await repository.listCredits();
      final summary = await repository.getSummary();
      emit(
        state.copyWith(
          status: CmeStatus.success,
          credits: credits,
          summary: summary,
          message: 'CME credit logged successfully',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(status: CmeStatus.failure, failure: e, message: null),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CmeStatus.failure,
          failure: UnexpectedFailure(e.toString()),
          message: null,
        ),
      );
    }
  }

  Future<void> _onUploadAndLogRequested(
    CmeUploadAndLogRequested event,
    Emitter<CmeState> emit,
  ) async {
    emit(state.copyWith(status: CmeStatus.submitting, clearFailure: true));
    String? uploadedFileId;
    try {
      uploadedFileId = await repository.uploadCertificate(
        bytes: event.bytes,
        filename: event.filename,
        contentType: event.contentType,
      );

      await repository.logCredit(
        title: event.title,
        credits: event.credits,
        completionDate: event.completionDate,
        provider: event.provider,
        certificateFileId: uploadedFileId,
      );

      final credits = await repository.listCredits();
      final summary = await repository.getSummary();
      emit(
        state.copyWith(
          status: CmeStatus.success,
          credits: credits,
          summary: summary,
          message: 'CME certificate uploaded and logged successfully',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(status: CmeStatus.failure, failure: e, message: null),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CmeStatus.failure,
          failure: UnexpectedFailure(e.toString()),
          message: null,
        ),
      );
    }
  }

  Future<void> _onDeleteRequested(
    CmeDeleteRequested event,
    Emitter<CmeState> emit,
  ) async {
    try {
      await repository.deleteCredit(event.creditId);
      final credits = await repository.listCredits();
      final summary = await repository.getSummary();
      emit(
        state.copyWith(
          status: CmeStatus.success,
          credits: credits,
          summary: summary,
          message: 'CME entry removed',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(status: CmeStatus.failure, failure: e, message: null),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CmeStatus.failure,
          failure: UnexpectedFailure(e.toString()),
          message: null,
        ),
      );
    }
  }
}
