import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/cme/domain/entities/cme_credit.dart';
import 'package:doc_connect_app/features/cme/domain/entities/cme_summary.dart';
import 'package:doc_connect_app/features/cme/domain/repositories/cme_repository.dart';
import 'package:doc_connect_app/features/cme/presentation/bloc/cme_bloc.dart';
import 'package:doc_connect_app/features/cme/presentation/bloc/cme_event.dart';
import 'package:doc_connect_app/features/cme/presentation/bloc/cme_state.dart';
import 'package:doc_connect_app/features/cme/presentation/pages/cme_page.dart';

class _FakeCmeRepo implements CmeRepository {
  List<CmeCredit> credits = [
    const CmeCredit(
      id: 'cme-1',
      title: 'Pediatric Life Support',
      provider: 'AIIMS',
      credits: 4.0,
      completionDate: '2026-01-10',
      status: 'VERIFIED',
    ),
  ];
  CmeSummary summary = const CmeSummary(
    totalCredits: 4.0,
    verifiedCredits: 4.0,
    pendingCredits: 0.0,
    totalEntries: 1,
  );

  @override
  Future<List<CmeCredit>> listCredits({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async => credits;

  @override
  Future<CmeSummary> getSummary() async => summary;

  @override
  Future<CmeCredit> logCredit({
    required String title,
    required double credits,
    required String completionDate,
    String? provider,
    String? eventId,
    String? certificateFileId,
  }) async {
    final newCredit = CmeCredit(
      id: 'cme-new',
      title: title,
      provider: provider,
      credits: credits,
      completionDate: completionDate,
      status: 'PENDING',
      certificateFileId: certificateFileId,
    );
    this.credits.add(newCredit);
    return newCredit;
  }

  @override
  Future<void> deleteCredit(String creditId) async {
    credits.removeWhere((c) => c.id == creditId);
  }

  @override
  Future<String> uploadCertificate({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async => 'file-uuid-123';

  @override
  Future<void> rollbackUploadedFile(String fileId) async {}
}

void main() {
  test('CmeBloc loads credits and summary correctly', () async {
    final repo = _FakeCmeRepo();
    final bloc = CmeBloc(repository: repo);

    expect(bloc.state.status, CmeStatus.initial);
    bloc.add(const CmeLoadRequested());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate<CmeState>((s) => s.status == CmeStatus.loading),
        predicate<CmeState>(
          (s) =>
              s.status == CmeStatus.loaded &&
              s.credits.length == 1 &&
              s.summary?.totalCredits == 4.0,
        ),
      ]),
    );

    await bloc.close();
  });

  testWidgets('CmePage renders overview metrics and credit list', (
    tester,
  ) async {
    final repo = _FakeCmeRepo();
    final bloc = CmeBloc(repository: repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(MaterialApp(home: CmePage(bloc: bloc)));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('CME & Certifications'), findsOneWidget);
    expect(find.text('CME Overview'), findsOneWidget);
    expect(find.text('Pediatric Life Support'), findsOneWidget);
    expect(find.text('AIIMS'), findsOneWidget);
    expect(find.text('VERIFIED'), findsOneWidget);
  });
}
