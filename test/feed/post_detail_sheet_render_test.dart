import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/app/dependency_injection.dart';
import 'package:doc_connect_app/features/feed/domain/entities/comment.dart';
import 'package:doc_connect_app/features/feed/domain/entities/comment_reply.dart';
import 'package:doc_connect_app/features/feed/domain/entities/feed_post.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/comment_bloc.dart';
import 'package:doc_connect_app/features/home/presentation/widgets/post_detail_sheet.dart';
import 'package:doc_connect_app/design_system/components/app_bottom_sheet.dart';
import 'package:doc_connect_app/features/feed/domain/usecases/post_management_usecases.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MockGetComments implements GetComments {
  List<Comment> commentsToReturn = [];
  @override
  Future<List<Comment>> call({required String postId}) async =>
      commentsToReturn;
}

class MockPostComment implements PostComment {
  String? lastPostId;
  String? lastContent;
  @override
  Future<Comment> call({
    required String postId,
    required String content,
  }) async {
    lastPostId = postId;
    lastContent = content;
    return Comment(
      id: 'c-new',
      author: 'Dr. Test',
      initials: 'DT',
      color: '#0066FF',
      content: content,
      createdAt: '2026-11-02T12:00:00Z',
      isMine: true,
      replies: const [],
    );
  }
}

class MockReplyComment implements ReplyComment {
  String? lastCommentId;
  String? lastContent;
  @override
  Future<CommentReply> call({
    required String commentId,
    required String content,
  }) async {
    lastCommentId = commentId;
    lastContent = content;
    return CommentReply(
      id: 'r-new',
      author: 'Dr. Test',
      initials: 'DT',
      color: '#0066FF',
      content: content,
      createdAt: '2026-11-02T12:05:00Z',
      isMine: true,
    );
  }
}

class MockEditComment implements EditComment {
  String? lastCommentId;
  String? lastContent;
  @override
  Future<({bool success, String content})> call({
    required String commentId,
    required String content,
  }) async {
    lastCommentId = commentId;
    lastContent = content;
    return (success: true, content: content);
  }
}

class MockDeleteComment implements DeleteComment {
  String? lastCommentId;
  @override
  Future<bool> call({required String commentId}) async {
    lastCommentId = commentId;
    return true;
  }
}

class FakeAuthBloc extends Bloc<dynamic, AuthState> {
  FakeAuthBloc() : super(const AuthGuest());
}

void main() {
  late MockGetComments mockGetComments;
  late MockPostComment mockPostComment;
  late MockReplyComment mockReplyComment;
  late MockEditComment mockEditComment;
  late MockDeleteComment mockDeleteComment;

  const post = FeedPost(
    id: 'p-1',
    author: 'Dr. Arjun Sharma',
    authorId: 'doc-1',
    headline: 'Cardiologist',
    initials: 'AS',
    color: '#0066FF',
    content: 'Clinical breakthrough discussion post.',
    postType: 'GENERAL',
    postTypeDisplay: 'General',
    createdAt: '2026-11-02T10:00:00Z',
    likeCount: 5,
    commentCount: 2,
    liked: false,
    isMine: true,
    piiFlagged: false,
    isVerified: true,
    isBookmarked: false,
  );

  setUp(() {
    mockGetComments = MockGetComments();
    mockPostComment = MockPostComment();
    mockReplyComment = MockReplyComment();
    mockEditComment = MockEditComment();
    mockDeleteComment = MockDeleteComment();

    if (DependencyInjection.instance.isRegistered<CommentBloc>()) {
      DependencyInjection.instance.unregister<CommentBloc>();
    }
    DependencyInjection.instance.registerFactory<CommentBloc>(
      () => CommentBloc(
        getComments: mockGetComments,
        postComment: mockPostComment,
        replyComment: mockReplyComment,
        editComment: mockEditComment,
        deleteComment: mockDeleteComment,
      ),
    );
  });

  Widget buildTestApp() {
    return MaterialApp(
      home: BlocProvider<AuthBloc>(
        create: (_) => FakeAuthBloc() as dynamic,
        child: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                AppBottomSheet.show(
                  context: context,
                  isScrollControlled: true,
                  wrapInScrollView: false,
                  showDragHandle: false,
                  backgroundColor: Colors.transparent,
                  child: const PostDetailSheet(post: post),
                );
              },
              child: const Text('Open Comments'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders comments sheet without black screen or overflow', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open Comments'));
    await tester.pumpAndSettle();

    expect(find.text('Comments'), findsOneWidget);
    expect(find.text('Dr. Arjun Sharma'), findsOneWidget);
    expect(find.text('Clinical breakthrough discussion post.'), findsOneWidget);
    expect(find.text('No comments yet'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('displays comments and allows adding a comment', (tester) async {
    mockGetComments.commentsToReturn = [
      const Comment(
        id: 'c-1',
        author: 'Dr. Priya Patel',
        initials: 'PP',
        color: '#0066FF',
        content: 'Great insight, doctor!',
        createdAt: '2026-11-02T11:00:00Z',
        isMine: false,
        replies: [],
      ),
    ];

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open Comments'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Priya Patel'), findsOneWidget);
    expect(find.text('Great insight, doctor!'), findsOneWidget);

    // Enter a new comment
    await tester.enterText(
      find.byType(TextField),
      'I agree with this diagnosis.',
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(mockPostComment.lastPostId, 'p-1');
    expect(mockPostComment.lastContent, 'I agree with this diagnosis.');
    expect(find.text('I agree with this diagnosis.'), findsOneWidget);
  });

  testWidgets('allows replying to a comment', (tester) async {
    mockGetComments.commentsToReturn = [
      const Comment(
        id: 'c-1',
        author: 'Dr. Priya Patel',
        initials: 'PP',
        color: '#0066FF',
        content: 'Any updates?',
        createdAt: '2026-11-02T11:00:00Z',
        isMine: false,
        replies: [],
      ),
    ];

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open Comments'));
    await tester.pumpAndSettle();

    expect(find.text('Reply'), findsOneWidget);
    await tester.tap(find.text('Reply'));
    await tester.pump();

    expect(find.text('Replying to Dr. Priya Patel'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Here is the update.');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(mockReplyComment.lastCommentId, 'c-1');
    expect(mockReplyComment.lastContent, 'Here is the update.');
    expect(find.text('Here is the update.'), findsOneWidget);
  });

  testWidgets('allows editing own comment', (tester) async {
    mockGetComments.commentsToReturn = [
      const Comment(
        id: 'c-mine',
        author: 'Dr. Test Author',
        initials: 'TA',
        color: '#0066FF',
        content: 'Original comment text',
        createdAt: '2026-11-02T11:00:00Z',
        isMine: true,
        replies: [],
      ),
    ];

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open Comments'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pump();

    expect(find.text('Editing comment'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Edited comment text');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(mockEditComment.lastCommentId, 'c-mine');
    expect(mockEditComment.lastContent, 'Edited comment text');
    expect(find.text('Edited comment text'), findsOneWidget);
  });

  testWidgets('allows deleting own comment with confirmation dialog', (
    tester,
  ) async {
    mockGetComments.commentsToReturn = [
      const Comment(
        id: 'c-mine',
        author: 'Dr. Test Author',
        initials: 'TA',
        color: '#0066FF',
        content: 'Comment to be deleted',
        createdAt: '2026-11-02T11:00:00Z',
        isMine: true,
        replies: [],
      ),
    ];

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open Comments'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Delete'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete comment'), findsOneWidget);
    expect(
      find.text('Are you sure you want to delete this comment?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(mockDeleteComment.lastCommentId, 'c-mine');
    expect(find.text('Comment to be deleted'), findsNothing);
  });

  testWidgets('renders frosted comment blur UI with BackdropFilter', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Open Comments'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(PostDetailSheet),
        matching: find.byType(BackdropFilter),
      ),
      findsWidgets,
    );
  });
}
