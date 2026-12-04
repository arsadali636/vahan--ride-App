import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/app/app_config.dart';
import 'package:doc_connect_app/app/environment_config.dart';
import 'package:doc_connect_app/core/api/api_client.dart';
import 'package:doc_connect_app/core/utils/url_utils.dart';
import 'package:doc_connect_app/features/availability/data/datasources/availability_remote_data_source.dart';
import 'package:doc_connect_app/features/availability/data/repositories/availability_repository_impl.dart';
import 'package:doc_connect_app/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:doc_connect_app/features/professional_identity/data/datasources/doctor_profile_remote_data_source.dart';
import 'package:doc_connect_app/features/professional_identity/domain/entities/doctor_profile.dart';

class FakeApiClient implements ApiClient {
  String? lastPostPath;
  dynamic lastPostData;
  Options? lastPostOptions;
  dynamic postResponse;

  String? lastPatchPath;
  dynamic lastPatchData;
  Options? lastPatchOptions;
  dynamic patchResponse;

  String? lastDeletePath;
  dynamic deleteResponse;

  @override
  Dio get dio => Dio();

  @override
  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPostPath = path;
    lastPostData = data;
    lastPostOptions = options;
    return postResponse;
  }

  @override
  Future<dynamic> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPatchPath = path;
    lastPatchData = data;
    lastPatchOptions = options;
    return patchResponse;
  }

  @override
  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastDeletePath = path;
    return deleteResponse;
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    return null;
  }

  @override
  Future<dynamic> put(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    return null;
  }
}

void main() {
  late FakeApiClient fakeApiClient;

  setUpAll(() {
    AppConfig.initialize(
      environmentConfig: const EnvironmentConfig.development(
        apiBaseUrl: 'http://3.111.58.158',
      ),
    );
  });

  setUp(() {
    fakeApiClient = FakeApiClient();
  });

  group('PRIORITY 0 — Comments & Replies Contract Verification', () {
    late FeedRemoteDataSourceImpl dataSource;

    setUp(() {
      dataSource = FeedRemoteDataSourceImpl(apiClient: fakeApiClient);
    });

    test(
      'postComment sends application/x-www-form-urlencoded with content payload',
      () async {
        fakeApiClient.postResponse = {
          'id': 'c-1',
          'author': 'Dr. Test',
          'initials': 'DT',
          'color': '#0066FF',
          'photo': null,
          'content': 'Test comment',
          'created_at': '2026-11-02T12:00:00Z',
          'count': 1,
        };

        final result = await dataSource.postComment(
          postId: 'post-123',
          content: 'Test comment',
        );

        expect(result.id, 'c-1');
        expect(
          fakeApiClient.lastPostPath,
          '/api/v1/feed/posts/post-123/comments/',
        );
        expect(fakeApiClient.lastPostData, {'content': 'Test comment'});
        expect(
          fakeApiClient.lastPostOptions?.contentType,
          Headers.formUrlEncodedContentType,
        );
      },
    );

    test('replyComment sends application/x-www-form-urlencoded', () async {
      fakeApiClient.postResponse = {
        'id': 'r-1',
        'author': 'Dr. Reply',
        'initials': 'DR',
        'color': '#0066FF',
        'photo': null,
        'content': 'Test reply',
        'created_at': '2026-11-02T12:05:00Z',
        'is_mine': true,
      };

      final result = await dataSource.replyComment(
        commentId: 'c-1',
        content: 'Test reply',
      );

      expect(result.id, 'r-1');
      expect(fakeApiClient.lastPostPath, '/api/v1/feed/comments/c-1/reply/');
      expect(fakeApiClient.lastPostData, {'content': 'Test reply'});
      expect(
        fakeApiClient.lastPostOptions?.contentType,
        Headers.formUrlEncodedContentType,
      );
    });

    test('editComment sends application/x-www-form-urlencoded', () async {
      fakeApiClient.patchResponse = {
        'success': true,
        'content': 'Edited comment',
      };

      final result = await dataSource.editComment(
        commentId: 'c-1',
        content: 'Edited comment',
      );

      expect(result.success, isTrue);
      expect(result.content, 'Edited comment');
      expect(fakeApiClient.lastPatchPath, '/api/v1/feed/comments/c-1/');
      expect(fakeApiClient.lastPatchData, {'content': 'Edited comment'});
      expect(
        fakeApiClient.lastPatchOptions?.contentType,
        Headers.formUrlEncodedContentType,
      );
    });

    test(
      'deleteComment handles Map and 204 non-Map responses safely',
      () async {
        fakeApiClient.deleteResponse = {'success': true};
        final result1 = await dataSource.deleteComment(commentId: 'c-1');
        expect(result1, isTrue);
        expect(fakeApiClient.lastDeletePath, '/api/v1/feed/comments/c-1/');

        fakeApiClient.deleteResponse = null;
        final result2 = await dataSource.deleteComment(commentId: 'c-2');
        expect(result2, isTrue);
      },
    );

    test('deletePost handles Map and 204 non-Map responses safely', () async {
      fakeApiClient.deleteResponse = {'success': true};
      final result1 = await dataSource.deletePost(postId: 'p-1');
      expect(result1, isTrue);
      expect(fakeApiClient.lastDeletePath, '/api/v1/feed/posts/p-1/');

      fakeApiClient.deleteResponse = null;
      final result2 = await dataSource.deletePost(postId: 'p-2');
      expect(result2, isTrue);
    });
  });

  group('PRIORITY 0 — Profile Photo Upload Response Parsing', () {
    late DoctorProfileRemoteDataSourceImpl profileDataSource;

    setUp(() {
      profileDataSource = DoctorProfileRemoteDataSourceImpl(
        apiClient: fakeApiClient,
      );
    });

    test('parses file_id correctly from PhotoUploadOut schema', () async {
      fakeApiClient.postResponse = {
        'success': true,
        'file_id': '550e8400-e29b-41d4-a716-446655440000',
      };

      final fileId = await profileDataSource.uploadPhoto(
        bytes: [1, 2, 3],
        filename: 'avatar.png',
        contentType: 'image/png',
      );

      expect(fileId, '550e8400-e29b-41d4-a716-446655440000');
    });

    test('falls back gracefully to photo_file_id or photo_url', () async {
      fakeApiClient.postResponse = {'photo_file_id': 'legacy-id-123'};

      final fileId = await profileDataSource.uploadPhoto(
        bytes: [1, 2, 3],
        filename: 'avatar.jpg',
        contentType: 'image/jpeg',
      );

      expect(fileId, 'legacy-id-123');
    });
  });

  group('PRIORITY 1 — Availability & Slots CRUD Contracts', () {
    late AvailabilityRemoteDataSourceImpl availDataSource;
    late AvailabilityRepositoryImpl availRepo;

    setUp(() {
      availDataSource = AvailabilityRemoteDataSourceImpl(
        apiClient: fakeApiClient,
      );
      availRepo = AvailabilityRepositoryImpl(remoteDataSource: availDataSource);
    });

    test('updateAvailability sends PATCH /api/v1/availability/{id}/', () async {
      fakeApiClient.patchResponse = {
        'id': 'avail-123',
        'availability_type': 'LOCUM',
        'available_from': '2026-11-05',
        'available_until': '2026-11-20',
        'minimum_compensation': '15000',
        'currency': 'INR',
        'is_active': true,
      };

      final result = await availRepo.updateAvailability(
        availabilityId: 'avail-123',
        update: {'minimum_compensation': '15000'},
      );

      expect(result.id, 'avail-123');
      expect(result.minimumCompensation, '15000');
      expect(fakeApiClient.lastPatchPath, '/api/v1/availability/avail-123/');
      expect(fakeApiClient.lastPatchData, {'minimum_compensation': '15000'});
    });

    test(
      'updateSlot sends PATCH /api/v1/availability/slots/{slot_id}/',
      () async {
        fakeApiClient.patchResponse = {
          'id': 'slot-123',
          'slot_date': '2026-11-10',
          'start_time': '10:00:00',
          'end_time': '18:00:00',
          'is_booked': false,
        };

        final result = await availRepo.updateSlot(
          slotId: 'slot-123',
          slotDate: '2026-11-10',
          startTime: '10:00:00',
          endTime: '18:00:00',
        );

        expect(result.id, 'slot-123');
        expect(result.startTime, '10:00:00');
        expect(
          fakeApiClient.lastPatchPath,
          '/api/v1/availability/slots/slot-123/',
        );
        expect(fakeApiClient.lastPatchData, {
          'slot_date': '2026-11-10',
          'start_time': '10:00:00',
          'end_time': '18:00:00',
        });
      },
    );
  });

  group('Profile Completion 9-Criteria Weighted Algorithm', () {
    test('calculates exact 100% when all 9 criteria are met', () {
      const profile = DoctorProfile(
        id: 'doc-1',
        userId: 'usr-1',
        firstName: 'Mohd',
        lastName: 'Ali',
        fullName: 'Dr. Mohd Ali',
        photoFileId: '550e8400-e29b-41d4-a716-446655440000',
        headline: 'Consultant Physician',
        about: 'Detailed professional summary with more than 20 chars.',
        primarySpecializationId: 'General Medicine',
        clinicalInterests: ['Internal Medicine', 'Cardiology'],
        languages: ['English', 'Hindi'],
        openToOpportunities: true,
      );

      final percentage = profile.calculateCompletionPercentage(
        qualifications: [1],
        registrations: [1],
        experiences: [1],
        affiliations: [1],
      );

      // 15% (Basic) + 10% (Headline/About) + 15% (Qual) + 15% (Reg) +
      // 15% (Exp) + 10% (Affil) + 10% (Spec/Interests) + 5% (Lang) + 5% (Status) = 100%
      expect(percentage, 100);
    });

    test('calculates correct partial scores and handles missing fields', () {
      const profile = DoctorProfile(
        id: 'doc-1',
        userId: 'usr-1',
        firstName: 'Mohd',
        lastName: 'Ali',
        fullName: 'Dr. Mohd Ali',
      );

      final percentage = profile.calculateCompletionPercentage();
      // Only name: 10%
      expect(percentage, 10);
    });
  });

  group('UrlUtils File ID Resolution', () {
    test('resolves UUID file ID to /api/v1/files/{file_id}/ path', () {
      final resolved = UrlUtils.resolveUrl(
        '550e8400-e29b-41d4-a716-446655440000',
      );
      expect(
        resolved,
        contains('/api/v1/files/550e8400-e29b-41d4-a716-446655440000/'),
      );
    });
  });
}
