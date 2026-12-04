import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/core/api/api_client.dart';
import 'package:doc_connect_app/core/constants/api_endpoints.dart';
import 'package:doc_connect_app/core/models/user_model.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:doc_connect_app/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:doc_connect_app/features/feed/domain/usecases/get_feed_posts_usecase.dart';
import 'package:doc_connect_app/features/feed/domain/usecases/post_management_usecases.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/feed_bloc.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/post_composer_bloc.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/post_composer_event.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/post_composer_state.dart';
import 'package:doc_connect_app/features/home/presentation/widgets/post_composer_sheet.dart';

import '../helpers/fake_feed_repository.dart';

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc()
    : super(
        const AuthAuthenticated(
          user: UserModel(
            id: 'doc-42',
            firstName: 'Test',
            lastName: 'Doctor',
            email: 'doctor@docconnect.pro',
          ),
        ),
      );

  @override
  void handleSessionExpired() {}

  @override
  void signOut() {}
}

class _TestAdapter implements HttpClientAdapter {
  RequestOptions? lastRequestOptions;
  FormData? lastFormData;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequestOptions = options;
    if (options.data is FormData) {
      lastFormData = options.data as FormData;
    }
    return ResponseBody.fromString(
      '''
      {
        "success": true,
        "post_id": "test-post-123",
        "author": "Dr. Test Doctor",
        "post_type": "Update",
        "content": "Test content",
        "image": null,
        "pii_flagged": false,
        "created_at": "Just now"
      }
      ''',
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  group('Create Post Verification', () {
    test(
      'FeedRemoteDataSource.createPost sends correct multipart data',
      () async {
        final dio = Dio(
          BaseOptions(
            baseUrl: 'http://example.com',
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );
        final adapter = _TestAdapter();
        dio.httpClientAdapter = adapter;

        final dataSource = FeedRemoteDataSourceImpl(apiClient: ApiClient(dio));

        final result = await dataSource.createPost(
          content: 'Clinical breakthrough announcement',
          postType: 'UPDATE',
          isAnonymous: false,
          imageBytes: [1, 2, 3],
          imageName: 'scan_image_123', // missing extension should be sanitized
        );

        expect(result.success, isTrue);
        expect(result.postId, 'test-post-123');
        expect(result.author, 'Dr. Test Doctor');
        expect(result.content, 'Test content');

        expect(adapter.lastRequestOptions?.path, ApiEndpoints.feedPosts);
        expect(adapter.lastFormData, isNotNull);

        // Verify fields
        final fields = adapter.lastFormData!.fields;
        expect(
          fields.any(
            (f) =>
                f.key == 'content' &&
                f.value == 'Clinical breakthrough announcement',
          ),
          isTrue,
        );
        expect(
          fields.any((f) => f.key == 'post_type' && f.value == 'UPDATE'),
          isTrue,
        );
        expect(
          fields.any((f) => f.key == 'is_anonymous' && f.value == 'false'),
          isTrue,
        );
        expect(
          fields.any(
            (f) => f.key == 'patient_privacy_confirmed' && f.value == 'false',
          ),
          isTrue,
        );

        // Verify files
        final files = adapter.lastFormData!.files;
        expect(files.length, 1);
        expect(files.first.key, 'image');
        expect(files.first.value.filename, 'scan_image_123.jpg');
      },
    );

    test(
      'FeedRemoteDataSource.createPost handles CASE posts with privacy confirmed',
      () async {
        final dio = Dio(
          BaseOptions(
            baseUrl: 'http://example.com',
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );
        final adapter = _TestAdapter();
        dio.httpClientAdapter = adapter;

        final dataSource = FeedRemoteDataSourceImpl(apiClient: ApiClient(dio));

        await dataSource.createPost(
          content: 'Clinical case study description',
          postType: 'CASE',
          isAnonymous: true,
        );

        final fields = adapter.lastFormData!.fields;
        expect(
          fields.any((f) => f.key == 'post_type' && f.value == 'CASE'),
          isTrue,
        );
        expect(
          fields.any((f) => f.key == 'is_anonymous' && f.value == 'true'),
          isTrue,
        );
        expect(
          fields.any(
            (f) => f.key == 'patient_privacy_confirmed' && f.value == 'true',
          ),
          isTrue,
        );
      },
    );

    test('PostComposerBloc handles successful submission', () async {
      final fakeRepo = FakeFeedRepository();
      final bloc = PostComposerBloc(createPost: CreatePost(fakeRepo));

      bloc.add(const PostTypeChanged('CASE'));
      bloc.add(const AnonymousToggled(true));
      bloc.add(const PostSubmitted('An interesting clinical observation'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<PostComposerState>((s) => s.postType == 'CASE'),
          predicate<PostComposerState>((s) => s.isAnonymous == true),
          predicate<PostComposerState>(
            (s) => s.status == PostComposerStatus.submitting,
          ),
          predicate<PostComposerState>(
            (s) => s.status == PostComposerStatus.success,
          ),
        ]),
      );

      expect(fakeRepo.createPostCalls, 1);
      expect(
        fakeRepo.lastCreatedContent,
        'An interesting clinical observation',
      );
      expect(fakeRepo.lastCreatedPostType, 'CASE');
      expect(fakeRepo.lastCreatedIsAnonymous, isTrue);

      await bloc.close();
    });

    testWidgets(
      'PostComposerSheet submits post and triggers feed refresh callback',
      (tester) async {
        final fakeRepo = FakeFeedRepository();
        final composerBloc = PostComposerBloc(createPost: CreatePost(fakeRepo));
        final feedBloc = FeedBloc(
          getFeedPosts: GetFeedPosts(fakeRepo),
          createPost: CreatePost(fakeRepo),
          likePost: LikePost(fakeRepo),
          editPost: EditPost(fakeRepo),
          deletePost: DeletePost(fakeRepo),
        );
        final authBloc = _FakeAuthBloc();

        bool callbackFired = false;
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<FeedBloc>.value(value: feedBloc),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: PostComposerSheet(
                  composerBloc: composerBloc,
                  feedBloc: feedBloc,
                  onPostCreated: () {
                    callbackFired = true;
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final postButtonFinder = find.widgetWithText(ElevatedButton, 'Post');
        expect(postButtonFinder, findsOneWidget);
        await tester.enterText(
          find.byType(TextField),
          'Important clinical observation on myocardial infarction.',
        );
        await tester.pump();
        await tester.tap(postButtonFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(callbackFired, isTrue);
        expect(fakeRepo.createPostCalls, 1);
        expect(
          fakeRepo.lastCreatedContent,
          'Important clinical observation on myocardial infarction.',
        );

        // Unmount sheet and drain SnackBar timer
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));

        composerBloc.close();
        feedBloc.close();
      },
    );
  });
}
