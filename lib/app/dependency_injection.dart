import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/api/api_client.dart';
import '../core/auth/auth_gate.dart';
import '../core/network/dio_factory.dart';
import '../core/network/network_info.dart';
import '../core/network/network_info_impl.dart';
import '../core/storage/secure_storage_service.dart';
import '../core/storage/session_service.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/domain/usecases/password_login_usecase.dart';
import '../features/auth/domain/usecases/refresh_token_usecase.dart';
import '../features/auth/domain/usecases/register_user_usecase.dart';
import '../features/auth/domain/usecases/restore_session_usecase.dart';
import '../features/auth/domain/usecases/send_otp_usecase.dart';
import '../features/auth/domain/usecases/verify_otp_usecase.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/feed/data/datasources/feed_bookmark_local_data_source.dart';
import '../features/feed/data/datasources/feed_remote_data_source.dart';
import '../features/feed/data/repositories/feed_repository_impl.dart';
import '../features/feed/domain/repositories/feed_repository.dart';
import '../features/feed/domain/usecases/bookmark_usecases.dart';
import '../features/feed/domain/usecases/get_feed_posts_usecase.dart';
import '../features/feed/domain/usecases/post_management_usecases.dart';
import '../features/feed/presentation/bloc/comment_bloc.dart';
import '../features/feed/presentation/bloc/feed_bloc.dart';
import '../features/feed/presentation/bloc/post_composer_bloc.dart';
import '../features/home/data/datasources/home_remote_data_source.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/home/domain/usecases/get_home_data_usecase.dart';
import '../features/home/presentation/bloc/home_bloc.dart';
import '../features/doctor_network/data/datasources/doctor_network_remote_data_source.dart';
import '../features/doctor_network/data/repositories/doctor_network_repository_impl.dart';
import '../features/doctor_network/domain/repositories/doctor_network_repository.dart';
import '../features/doctor_network/domain/usecases/get_public_doctor_profile.dart';
import '../features/doctor_network/domain/usecases/search_doctors.dart';
import '../features/doctor_network/presentation/bloc/doctor_network_bloc.dart';
import '../features/professional_identity/data/datasources/doctor_profile_remote_data_source.dart';
import '../features/professional_identity/data/repositories/doctor_profile_repository_impl.dart';
import '../features/professional_identity/domain/repositories/doctor_profile_repository.dart';
import '../features/professional_identity/domain/usecases/add_affiliation_usecase.dart';
import '../features/professional_identity/domain/usecases/add_experience_usecase.dart';
import '../features/professional_identity/domain/usecases/add_qualification_usecase.dart';
import '../features/professional_identity/domain/usecases/add_registration_usecase.dart';
import '../features/professional_identity/domain/usecases/create_doctor_profile_usecase.dart';
import '../features/professional_identity/domain/usecases/delete_affiliation_usecase.dart';
import '../features/professional_identity/domain/usecases/delete_experience_usecase.dart';
import '../features/professional_identity/domain/usecases/delete_qualification_usecase.dart';
import '../features/professional_identity/domain/usecases/get_doctor_profile_usecase.dart';
import '../features/professional_identity/domain/usecases/list_affiliations_usecase.dart';
import '../features/professional_identity/domain/usecases/list_experiences_usecase.dart';
import '../features/professional_identity/domain/usecases/list_qualifications_usecase.dart';
import '../features/professional_identity/domain/usecases/list_registrations_usecase.dart';
import '../features/professional_identity/domain/usecases/update_doctor_profile_usecase.dart';
import '../features/professional_identity/domain/usecases/upload_profile_photo_usecase.dart';
import '../features/professional_identity/presentation/bloc/doctor_profile_bloc.dart';
import '../features/cme/data/datasources/cme_remote_data_source.dart';
import '../features/cme/data/repositories/cme_repository_impl.dart';
import '../features/cme/domain/repositories/cme_repository.dart';
import '../features/cme/presentation/bloc/cme_bloc.dart';
import '../features/jobs/data/datasources/jobs_remote_data_source.dart';
import '../features/jobs/data/repositories/jobs_repository_impl.dart';
import '../features/jobs/domain/repositories/jobs_repository.dart';
import '../features/jobs/presentation/bloc/jobs_bloc.dart';
import '../features/availability/data/datasources/availability_remote_data_source.dart';
import '../features/availability/data/repositories/availability_repository_impl.dart';
import '../features/availability/domain/repositories/availability_repository.dart';
import '../features/availability/presentation/bloc/availability_bloc.dart';
import '../features/applications/data/datasources/applications_remote_data_source.dart';
import '../features/applications/data/repositories/applications_repository_impl.dart';
import '../features/applications/domain/repositories/applications_repository.dart';
import '../features/applications/presentation/bloc/applications_bloc.dart';
import '../features/privacy/data/datasources/privacy_remote_data_source.dart';
import '../features/privacy/data/repositories/privacy_repository_impl.dart';
import '../features/privacy/domain/repositories/privacy_repository.dart';
import '../features/privacy/presentation/bloc/privacy_bloc.dart';
import '../features/notifications/data/datasources/notifications_remote_data_source.dart';
import '../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../features/notifications/domain/repositories/notifications_repository.dart';
import '../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../features/messaging/data/datasources/messaging_remote_data_source.dart';
import '../features/messaging/data/repositories/messaging_repository_impl.dart';
import '../features/messaging/domain/repositories/messaging_repository.dart';
import '../features/messaging/presentation/bloc/messaging_bloc.dart';
import '../features/hospital/data/datasources/hospital_remote_data_source.dart';
import '../features/hospital/data/repositories/hospital_repository_impl.dart';
import '../features/hospital/domain/repositories/hospital_repository.dart';
import '../features/hospital/presentation/bloc/hospital_bloc.dart';
import '../core/notifications/device_registration_service.dart';
import 'app_config.dart';
import 'app_router.dart';

/// Service locator for the whole app.
///
/// Core infrastructure is registered here during bootstrap; each feature
/// registers its own models/repositories/usecases/blocs via
/// `DependencyInjection.instance` (e.g. `FeatureInjector().register()`).
class DependencyInjection {
  DependencyInjection._();

  static final GetIt _getIt = GetIt.instance;

  static GetIt get instance => _getIt;

  static Future<void> init() async {
    _registerCore();
    _registerFeatures();
  }

  static void _registerCore() {
    final config = AppConfig.instance.environmentConfig;

    _getIt
      ..registerLazySingleton<SecureStorageService>(
        SecureStorageServiceImpl.new,
      )
      ..registerLazySingleton<SessionService>(
        () => SessionServiceImpl(_getIt<SecureStorageService>()),
      )
      ..registerLazySingleton<AuthGate>(AuthGate.new)
      ..registerLazySingleton<NetworkInfo>(NetworkInfoImpl.new)
      ..registerLazySingleton<Dio>(() => _createDio(config.apiBaseUrl))
      ..registerLazySingleton<ApiClient>(() => ApiClient(_getIt<Dio>()))
      ..registerLazySingleton<GoRouter>(
        () => AppRouter(authGate: _getIt<AuthGate>()).router,
      );
  }

  /// Feature registrations. Each feature adds its own injector here as it is
  /// implemented.
  static void _registerFeatures() {
    _getIt
      ..registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(
          apiClient: _getIt<ApiClient>(),
          sessionService: _getIt<SessionService>(),
        ),
      )
      ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
          remoteDataSource: _getIt<AuthRemoteDataSource>(),
        ),
      )
      ..registerLazySingleton<SendOtpUseCase>(
        () => SendOtpUseCase(_getIt<AuthRepository>()),
      )
      ..registerLazySingleton<RegisterUser>(
        () => RegisterUser(_getIt<AuthRepository>()),
      )
      ..registerLazySingleton<PasswordLogin>(
        () => PasswordLogin(_getIt<AuthRepository>()),
      )
      ..registerLazySingleton<VerifyOtp>(
        () => VerifyOtp(_getIt<AuthRepository>()),
      )
      ..registerLazySingleton<Logout>(
        () => Logout(_getIt<AuthRepository>(), _getIt<SessionService>()),
      )
      ..registerLazySingleton<RestoreSession>(
        () => RestoreSession(_getIt<SessionService>()),
      )
      ..registerLazySingleton<RefreshToken>(
        () => RefreshToken(_getIt<AuthRepository>()),
      )
      ..registerLazySingleton<AuthBloc>(
        () => AuthBloc(
          sessionService: _getIt<SessionService>(),
          authGate: _getIt<AuthGate>(),
          restoreSession: _getIt<RestoreSession>(),
          registerUser: _getIt<RegisterUser>(),
          passwordLogin: _getIt<PasswordLogin>(),
          sendOtp: _getIt<SendOtpUseCase>(),
          verifyOtp: _getIt<VerifyOtp>(),
          logout: _getIt<Logout>(),
        ),
      )
      ..registerLazySingleton<DoctorProfileRemoteDataSource>(
        () => DoctorProfileRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<DoctorProfileRepository>(
        () => DoctorProfileRepositoryImpl(
          remoteDataSource: _getIt<DoctorProfileRemoteDataSource>(),
        ),
      )
      ..registerLazySingleton<CreateDoctorProfile>(
        () => CreateDoctorProfile(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<GetDoctorProfile>(
        () => GetDoctorProfile(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<UpdateDoctorProfile>(
        () => UpdateDoctorProfile(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<UploadProfilePhoto>(
        () => UploadProfilePhoto(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<ListQualifications>(
        () => ListQualifications(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<AddQualification>(
        () => AddQualification(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<DeleteQualification>(
        () => DeleteQualification(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<ListRegistrations>(
        () => ListRegistrations(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<AddRegistration>(
        () => AddRegistration(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<ListExperiences>(
        () => ListExperiences(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<AddExperience>(
        () => AddExperience(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<DeleteExperience>(
        () => DeleteExperience(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<ListAffiliations>(
        () => ListAffiliations(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<AddAffiliation>(
        () => AddAffiliation(_getIt<DoctorProfileRepository>()),
      )
      ..registerLazySingleton<DeleteAffiliation>(
        () => DeleteAffiliation(_getIt<DoctorProfileRepository>()),
      )
      // ── CME Credits ────────────────────────────────────────────────────────
      ..registerLazySingleton<CmeRemoteDataSource>(
        () => CmeRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<CmeRepository>(
        () =>
            CmeRepositoryImpl(remoteDataSource: _getIt<CmeRemoteDataSource>()),
      )
      ..registerFactory<CmeBloc>(
        () => CmeBloc(repository: _getIt<CmeRepository>()),
      )
      // ── Jobs ───────────────────────────────────────────────────────────────
      ..registerLazySingleton<JobsRemoteDataSource>(
        () => JobsRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<JobsRepository>(
        () => JobsRepositoryImpl(
          remoteDataSource: _getIt<JobsRemoteDataSource>(),
        ),
      )
      ..registerFactory<JobsBloc>(
        () => JobsBloc(repository: _getIt<JobsRepository>()),
      )
      // ── Availability & Shifts ──────────────────────────────────────────────
      ..registerLazySingleton<AvailabilityRemoteDataSource>(
        () => AvailabilityRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<AvailabilityRepository>(
        () => AvailabilityRepositoryImpl(
          remoteDataSource: _getIt<AvailabilityRemoteDataSource>(),
        ),
      )
      ..registerFactory<AvailabilityBloc>(
        () => AvailabilityBloc(repository: _getIt<AvailabilityRepository>()),
      )
      // ── Applications ───────────────────────────────────────────────────────
      ..registerLazySingleton<ApplicationsRemoteDataSource>(
        () => ApplicationsRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<ApplicationsRepository>(
        () => ApplicationsRepositoryImpl(
          remoteDataSource: _getIt<ApplicationsRemoteDataSource>(),
        ),
      )
      ..registerFactory<ApplicationsBloc>(
        () => ApplicationsBloc(repository: _getIt<ApplicationsRepository>()),
      )
      // ── Privacy & Settings ─────────────────────────────────────────────────
      ..registerLazySingleton<PrivacyRemoteDataSource>(
        () => PrivacyRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<PrivacyRepository>(
        () => PrivacyRepositoryImpl(
          remoteDataSource: _getIt<PrivacyRemoteDataSource>(),
        ),
      )
      ..registerFactory<PrivacyBloc>(
        () => PrivacyBloc(repository: _getIt<PrivacyRepository>()),
      )
      ..registerLazySingleton<DoctorProfileBloc>(
        () => DoctorProfileBloc(
          sessionService: _getIt<SessionService>(),
          getDoctorProfile: _getIt<GetDoctorProfile>(),
          createDoctorProfile: _getIt<CreateDoctorProfile>(),
          updateDoctorProfile: _getIt<UpdateDoctorProfile>(),
          uploadProfilePhoto: _getIt<UploadProfilePhoto>(),
          listQualifications: _getIt<ListQualifications>(),
          addQualification: _getIt<AddQualification>(),
          deleteQualification: _getIt<DeleteQualification>(),
          listRegistrations: _getIt<ListRegistrations>(),
          addRegistration: _getIt<AddRegistration>(),
          listExperiences: _getIt<ListExperiences>(),
          addExperience: _getIt<AddExperience>(),
          deleteExperience: _getIt<DeleteExperience>(),
          listAffiliations: _getIt<ListAffiliations>(),
          addAffiliation: _getIt<AddAffiliation>(),
          deleteAffiliation: _getIt<DeleteAffiliation>(),
        ),
      )
      ..registerLazySingleton<DoctorNetworkRemoteDataSource>(
        () => DoctorNetworkRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<DoctorNetworkRepository>(
        () => DoctorNetworkRepositoryImpl(
          remoteDataSource: _getIt<DoctorNetworkRemoteDataSource>(),
        ),
      )
      ..registerLazySingleton<SearchDoctors>(
        () => SearchDoctors(_getIt<DoctorNetworkRepository>()),
      )
      ..registerLazySingleton<GetPublicDoctorProfile>(
        () => GetPublicDoctorProfile(_getIt<DoctorNetworkRepository>()),
      )
      ..registerFactory<DoctorNetworkBloc>(
        () => DoctorNetworkBloc(
          searchDoctors: _getIt<SearchDoctors>(),
          getDoctorProfile: _getIt<GetPublicDoctorProfile>(),
          repository: _getIt<DoctorNetworkRepository>(),
        ),
      )
      // ── Feed ─────────────────────────────────────────────────────────────
      ..registerLazySingleton<FeedRemoteDataSource>(
        () => FeedRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<FeedBookmarkLocalDataSource>(
        () => FeedBookmarkLocalDataSourceImpl(
          secureStorage: _getIt<SecureStorageService>(),
        ),
      )
      ..registerLazySingleton<FeedRepository>(
        () => FeedRepositoryImpl(
          remoteDataSource: _getIt<FeedRemoteDataSource>(),
          bookmarkLocalDataSource: _getIt<FeedBookmarkLocalDataSource>(),
        ),
      )
      ..registerLazySingleton<GetFeedPosts>(
        () => GetFeedPosts(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<CreatePost>(
        () => CreatePost(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<LikePost>(
        () => LikePost(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<GetBookmarkedPostIds>(
        () => GetBookmarkedPostIds(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<ToggleBookmarkPost>(
        () => ToggleBookmarkPost(_getIt<FeedRepository>()),
      )
      // Post management use cases
      ..registerLazySingleton<EditPost>(
        () => EditPost(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<DeletePost>(
        () => DeletePost(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<GetComments>(
        () => GetComments(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<PostComment>(
        () => PostComment(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<ReplyComment>(
        () => ReplyComment(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<EditComment>(
        () => EditComment(_getIt<FeedRepository>()),
      )
      ..registerLazySingleton<DeleteComment>(
        () => DeleteComment(_getIt<FeedRepository>()),
      )
      // Comment BLoC
      ..registerFactory<CommentBloc>(
        () => CommentBloc(
          getComments: _getIt<GetComments>(),
          postComment: _getIt<PostComment>(),
          replyComment: _getIt<ReplyComment>(),
          editComment: _getIt<EditComment>(),
          deleteComment: _getIt<DeleteComment>(),
        ),
      )
      ..registerFactory<FeedBloc>(
        () => FeedBloc(
          getFeedPosts: _getIt<GetFeedPosts>(),
          createPost: _getIt<CreatePost>(),
          likePost: _getIt<LikePost>(),
          editPost: _getIt<EditPost>(),
          deletePost: _getIt<DeletePost>(),
          getBookmarkedPostIds: _getIt<GetBookmarkedPostIds>(),
          toggleBookmarkPost: _getIt<ToggleBookmarkPost>(),
        ),
      )
      ..registerFactory<PostComposerBloc>(
        () => PostComposerBloc(createPost: _getIt<CreatePost>()),
      )
      // ── Home dashboard ───────────────────────────────────────────────────
      ..registerLazySingleton<HomeRemoteDataSource>(
        () => HomeRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<HomeRepository>(
        () => HomeRepositoryImpl(
          remoteDataSource: _getIt<HomeRemoteDataSource>(),
        ),
      )
      ..registerLazySingleton<GetHomeData>(
        () => GetHomeData(_getIt<HomeRepository>()),
      )
      ..registerFactory<HomeBloc>(
        () => HomeBloc(getHomeData: _getIt<GetHomeData>()),
      )
      // ── Notifications ────────────────────────────────────────────────────
      ..registerLazySingleton<NotificationsRemoteDataSource>(
        () => NotificationsRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<NotificationsRepository>(
        () => NotificationsRepositoryImpl(
          remoteDataSource: _getIt<NotificationsRemoteDataSource>(),
        ),
      )
      ..registerFactory<NotificationsBloc>(
        () => NotificationsBloc(repository: _getIt<NotificationsRepository>()),
      )
      // ── Messaging ────────────────────────────────────────────────────────
      ..registerLazySingleton<MessagingRemoteDataSource>(
        () => MessagingRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<MessagingRepository>(
        () => MessagingRepositoryImpl(
          remoteDataSource: _getIt<MessagingRemoteDataSource>(),
        ),
      )
      ..registerFactory<MessagingBloc>(
        () => MessagingBloc(repository: _getIt<MessagingRepository>()),
      )
      // ── Push Device Registration ─────────────────────────────────────────
      ..registerLazySingleton<DeviceRegistrationService>(
        () => DeviceRegistrationService(apiClient: _getIt<ApiClient>()),
      )
      // ── Hospital Admin ───────────────────────────────────────────────────
      ..registerLazySingleton<HospitalRemoteDataSource>(
        () => HospitalRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
      )
      ..registerLazySingleton<HospitalRepository>(
        () => HospitalRepositoryImpl(
          remoteDataSource: _getIt<HospitalRemoteDataSource>(),
        ),
      )
      ..registerFactory<HospitalBloc>(
        () => HospitalBloc(repository: _getIt<HospitalRepository>()),
      );
  }

  static Dio _createDio(String apiBaseUrl) {
    return DioFactory.create(
      baseUrl: apiBaseUrl,
      sessionService: _getIt<SessionService>(),
      refreshHandler: (refreshToken) =>
          _getIt<RefreshToken>().call(refreshToken),
      networkInfo: _getIt<NetworkInfo>(),
      onSessionExpired: () async {
        _getIt<AuthBloc>().handleSessionExpired();
      },
    );
  }

  /// Convenience accessor for registered dependencies.
  static T get<T extends Object>() => _getIt<T>();

  /// Returns true if [T] has been registered in the service locator.
  static bool isRegistered<T extends Object>() => _getIt.isRegistered<T>();
}
