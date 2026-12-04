/// Centralized API endpoint paths.
///
/// These values mirror the FastAPI OpenAPI contract
/// (http://65.1.134.1/api/docs) and must stay in sync with the backend. No
/// hostnames are hardcoded here — the host comes from `EnvironmentConfig`.
///
/// Every feature's data source references these constants instead of
/// scattering path strings. Feature blocks are added as features are
/// implemented (PHASE 1 → 7).
class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth (PHASE 1) ────────────────────────────────────────────────────────

  /// `POST /api/v1/auth/register/` — create a doctor or hospital account.
  static const String authRegister = '/api/v1/auth/register/';

  /// `POST /api/v1/auth/login/` — password login (public).
  static const String authLogin = '/api/v1/auth/login/';

  /// `POST /api/v1/auth/send-otp/` — request a one-time password (public).
  static const String authSendOtp = '/api/v1/auth/send-otp/';

  /// `POST /api/v1/auth/verify-otp/` — exchange an OTP for tokens (public).
  static const String authVerifyOtp = '/api/v1/auth/verify-otp/';

  /// `POST /api/v1/auth/refresh/` — exchange a refresh token (public).
  ///
  /// Also used by the refresh interceptor to identify the refresh request so
  /// it is never retried (and never triggers a refresh loop).
  static const String authRefresh = '/api/v1/auth/refresh/';

  /// `POST /api/v1/auth/logout/` — revoke the current session (authenticated).
  static const String authLogout = '/api/v1/auth/logout/';

  // ── Doctor profile (PHASE 2) ───────────────────────────────────────────────

  /// `POST /api/v1/doctors/profile/` — create the caller's doctor profile
  /// (authenticated).
  static const String doctorProfileCreate = '/api/v1/doctors/profile/';

  /// `GET`/`PATCH /api/v1/doctors/profile/me/` — read or update the caller's
  /// doctor profile (authenticated).
  static const String doctorProfileMe = '/api/v1/doctors/profile/me/';

  // ── Doctor professional profile (PHASE 6) ──────────────────────────────────

  /// `GET /api/v1/doctors/profile/{doctor_id}/` — public profile by id.
  static const String doctorProfileByIdPrefix = '/api/v1/doctors/profile/';

  /// `GET`/`POST /api/v1/doctors/profile/me/qualifications/` — list/add
  /// qualifications (authenticated).
  static const String doctorQualifications =
      '/api/v1/doctors/profile/me/qualifications/';

  /// `DELETE /api/v1/doctors/profile/me/qualifications/{qualification_id}/`
  /// (authenticated). 404 is expected when the id does not exist.
  static const String doctorQualificationByIdPrefix =
      '/api/v1/doctors/profile/me/qualifications/';

  /// `GET`/`POST /api/v1/doctors/profile/me/registrations/` — list/add
  /// registrations (authenticated).
  static const String doctorRegistrations =
      '/api/v1/doctors/profile/me/registrations/';

  /// `GET`/`POST /api/v1/doctors/profile/me/experiences/` — list/add work
  /// experience entries (authenticated).
  static const String doctorExperiences =
      '/api/v1/doctors/profile/me/experiences/';

  /// `DELETE /api/v1/doctors/profile/me/experiences/{exp_id}/` (authenticated,
  /// 204 on success).
  static const String doctorExperienceByIdPrefix =
      '/api/v1/doctors/profile/me/experiences/';

  /// `POST /api/v1/doctors/profile/me/photo/` — upload a profile photo
  /// (multipart, field name `file`).
  static const String doctorPhotoUpload = '/api/v1/doctors/profile/me/photo/';

  // ── Home dashboard (PHASE 3) ─────────────────────────────────────────────

  /// `GET /api/v1/feed/home/` — home dashboard: stats, urgent jobs,
  /// suggested doctors and unread counts (authenticated).
  static const String feedHome = '/api/v1/feed/home/';

  // ── Feed (PHASE 3) ────────────────────────────────────────────────────────

  /// `GET /api/v1/feed/` — paginated feed posts (authenticated).
  static const String feed = '/api/v1/feed/';

  /// `POST /api/v1/feed/posts/` — create a new feed post (multipart, authenticated).
  static const String feedPosts = '/api/v1/feed/posts/';

  /// Builds `POST /api/v1/feed/posts/{post_id}/like/` — toggle like on a post.
  static String feedPostLikeById(String postId) =>
      '/api/v1/feed/posts/$postId/like/';

  // ── Doctor network (PHASE 7) ───────────────────────────────────────────────

  /// `GET /api/v1/doctors/search/` — search discoverable doctors
  /// (authenticated). Paginated via `page` / `page_size` query parameters.
  static const String doctorSearch = '/api/v1/doctors/search/';

  /// Builds `GET /api/v1/doctors/profile/{doctor_id}/`.
  static String doctorProfileById(String doctorId) =>
      '$doctorProfileByIdPrefix$doctorId/';

  /// Builds `DELETE /api/v1/doctors/profile/me/qualifications/{id}/`.
  static String doctorQualificationById(String qualificationId) =>
      '$doctorQualificationByIdPrefix$qualificationId/';

  /// Builds `DELETE /api/v1/doctors/profile/me/experiences/{id}/`.
  static String doctorExperienceById(String experienceId) =>
      '$doctorExperienceByIdPrefix$experienceId/';

  // ── Doctor affiliations & status (PHASE 1 PROFILE) ─────────────────────────

  /// `GET`/`POST /api/v1/doctors/profile/me/affiliations/` — list/add hospital affiliations.
  static const String doctorAffiliations =
      '/api/v1/doctors/profile/me/affiliations/';

  /// Prefix for doctor affiliation operations by ID.
  static const String doctorAffiliationByIdPrefix =
      '/api/v1/doctors/profile/me/affiliations/';

  /// Builds `/api/v1/doctors/profile/me/affiliations/{aff_id}/` (PATCH / DELETE).
  static String doctorAffiliationById(String affiliationId) =>
      '$doctorAffiliationByIdPrefix$affiliationId/';

  /// `GET`/`PUT /api/v1/doctors/profile/me/status/` — professional status.
  static const String doctorStatus = '/api/v1/doctors/profile/me/status/';

  /// `GET`/`PUT /api/v1/doctors/profile/me/privacy/` — privacy settings.
  static const String doctorPrivacy = '/api/v1/doctors/profile/me/privacy/';

  /// `GET /api/v1/doctors/profile/me/verification/` — verification status.
  static const String doctorVerification =
      '/api/v1/doctors/profile/me/verification/';

  // ── CME Credits ────────────────────────────────────────────────────────────

  /// `GET`/`POST /api/v1/cme/credits/` — list/log CME credits.
  static const String cmeCredits = '/api/v1/cme/credits/';

  /// `GET /api/v1/cme/credits/summary/` — aggregate CME summary.
  static const String cmeCreditsSummary = '/api/v1/cme/credits/summary/';

  /// `GET /api/v1/cme/events/` — list upcoming CME events.
  static const String cmeEvents = '/api/v1/cme/events/';

  /// Builds `DELETE /api/v1/cme/credits/{credit_id}/`.
  static String cmeCreditById(String creditId) =>
      '/api/v1/cme/credits/$creditId/';

  // ── File storage service ───────────────────────────────────────────────────

  /// `POST /api/v1/files/upload/` — generic multipart file upload.
  static const String filesUpload = '/api/v1/files/upload/';

  /// Builds `GET`/`DELETE /api/v1/files/{file_id}/`.
  static String fileById(String fileId) => '/api/v1/files/$fileId/';

  /// Builds `GET /api/v1/files/{file_id}/signed-url/`.
  static String fileSignedUrl(String fileId) =>
      '/api/v1/files/$fileId/signed-url/';

  // ── Availability & Shifts ──────────────────────────────────────────────────

  /// `GET /api/v1/availability/me/` — doctor's active availabilities.
  static const String availabilityMe = '/api/v1/availability/me/';

  /// `POST /api/v1/availability/` — create availability with slots.
  static const String availability = '/api/v1/availability/';

  /// Builds `PATCH`/`DELETE /api/v1/availability/{availability_id}/`.
  static String availabilityById(String availabilityId) =>
      '/api/v1/availability/$availabilityId/';

  /// Builds `GET`/`POST /api/v1/availability/{availability_id}/slots/`.
  static String availabilitySlots(String availabilityId) =>
      '/api/v1/availability/$availabilityId/slots/';

  /// Builds `PATCH`/`DELETE /api/v1/availability/slots/{slot_id}/`.
  static String availabilitySlotById(String slotId) =>
      '/api/v1/availability/slots/$slotId/';

  /// `GET`/`PUT /api/v1/availability/preferences/` — availability preferences.
  static const String availabilityPreferences =
      '/api/v1/availability/preferences/';

  /// `GET /api/v1/shifts/requests/mine/` — shift requests sent to caller.
  static const String shiftRequestsMine = '/api/v1/shifts/requests/mine/';

  /// Builds `PATCH /api/v1/shifts/requests/{request_id}/respond/`.
  static String shiftRequestRespond(String requestId) =>
      '/api/v1/shifts/requests/$requestId/respond/';

  /// Builds `PATCH /api/v1/shifts/requests/{request_id}/confirm/`.
  static String shiftRequestConfirm(String requestId) =>
      '/api/v1/shifts/requests/$requestId/confirm/';

  /// Builds `PATCH /api/v1/shifts/requests/{request_id}/complete/`.
  static String shiftRequestComplete(String requestId) =>
      '/api/v1/shifts/requests/$requestId/complete/';

  /// Builds `PATCH /api/v1/shifts/requests/{request_id}/cancel/`.
  static String shiftRequestCancel(String requestId) =>
      '/api/v1/shifts/requests/$requestId/cancel/';

  // ── Job listings & applications ───────────────────────────────────────────

  /// `GET` / `POST /api/v1/jobs/` — list published jobs or create job posting.
  static const String jobs = '/api/v1/jobs/';

  /// Builds `GET`/`PATCH /api/v1/jobs/{job_id}/`.
  static String jobById(String jobId) => '/api/v1/jobs/$jobId/';

  /// Builds `POST /api/v1/jobs/{job_id}/apply/`.
  static String jobApply(String jobId) => '/api/v1/jobs/$jobId/apply/';

  /// Builds `POST /api/v1/jobs/{job_id}/withdraw/`.
  static String jobWithdraw(String jobId) => '/api/v1/jobs/$jobId/withdraw/';

  /// `GET /api/v1/jobs/my-applications/` — caller's job applications.
  static const String myApplications = '/api/v1/jobs/my-applications/';

  /// `GET /api/v1/doctors/me/saved-jobs/` — saved job listings.
  static const String savedJobs = '/api/v1/doctors/me/saved-jobs/';

  /// Builds `POST`/`DELETE /api/v1/jobs/{job_id}/save/`.
  static String jobSave(String jobId) => '/api/v1/jobs/$jobId/save/';

  // ── Hospital (Hospital Admin Portal) ────────────────────────────────────────

  /// `GET` / `PATCH /api/v1/hospitals/me/` — read or update caller's hospital profile.
  static const String hospitalsMe = '/api/v1/hospitals/me/';

  /// `GET /api/v1/hospitals/me/candidates/` — discover qualified doctor candidates.
  static const String hospitalsCandidates = '/api/v1/hospitals/me/candidates/';

  /// `GET /api/v1/shifts/requirements/mine/` — list hospital's posted shift requirements.
  static const String shiftsRequirementsMine =
      '/api/v1/shifts/requirements/mine/';

  // ── Shift Requirements ─────────────────────────────────────────────────────

  /// `GET` / `POST /api/v1/shifts/requirements/` — list or post shift requirements.
  static const String shiftRequirements = '/api/v1/shifts/requirements/';

  /// Builds `POST /api/v1/shifts/requirements/{requirement_id}/request/`.
  static String shiftRequirementRequest(String requirementId) =>
      '/api/v1/shifts/requirements/$requirementId/request/';

  // ── Network & Connections ──────────────────────────────────────────────────

  /// `GET /api/v1/network/connections/` — doctor connections.
  static const String networkConnections = '/api/v1/network/connections/';

  /// `POST /api/v1/network/connections/request/` — send connection request.
  static const String networkConnectionRequest =
      '/api/v1/network/connections/request/';

  /// Builds `POST /api/v1/network/connections/{connection_id}/accept/`.
  static String networkConnectionAccept(String connectionId) =>
      '/api/v1/network/connections/$connectionId/accept/';

  /// Builds `POST /api/v1/network/connections/{connection_id}/reject/`.
  static String networkConnectionReject(String connectionId) =>
      '/api/v1/network/connections/$connectionId/reject/';

  /// Builds `DELETE /api/v1/network/connections/{connection_id}/`.
  static String networkConnectionRemove(String connectionId) =>
      '/api/v1/network/connections/$connectionId/';

  /// `GET /api/v1/network/blocked/` — blocked users list.
  static const String networkBlocked = '/api/v1/network/blocked/';

  /// Builds `POST`/`DELETE /api/v1/network/block/{user_id}/`.
  static String networkBlockUser(String userId) =>
      '/api/v1/network/block/$userId/';

  /// Builds `POST`/`DELETE /api/v1/network/follow/{user_id}/`.
  static String networkFollowUser(String userId) =>
      '/api/v1/network/follow/$userId/';

  /// `GET`/`PUT /api/v1/notification-preferences/` — notification settings.
  static const String notificationPreferences =
      '/api/v1/notification-preferences/';

  /// `POST /api/v1/auth/password/change/` — change account password.
  static const String authPasswordChange = '/api/v1/auth/password/change/';

  /// `GET /api/v1/auth/mfa/status/` — two-factor authentication status.
  static const String authMfaStatus = '/api/v1/auth/mfa/status/';

  /// `POST /api/v1/auth/mfa/setup/` — setup TOTP MFA.
  static const String authMfaSetup = '/api/v1/auth/mfa/setup/';

  /// `POST /api/v1/auth/mfa/verify/` — verify and enable TOTP MFA.
  static const String authMfaVerify = '/api/v1/auth/mfa/verify/';

  /// `POST /api/v1/auth/mfa/disable/` — disable TOTP MFA.
  static const String authMfaDisable = '/api/v1/auth/mfa/disable/';

  /// `DELETE /api/v1/account/` — delete account.
  static const String accountDelete = '/api/v1/account/';

  // ── Feed posts CRUD ────────────────────────────────────────────────────────

  /// `PUT /api/v1/feed/posts/{postId}/` — edit a post.
  static const String editPost = '/api/v1/feed/posts';

  /// `DELETE /api/v1/feed/posts/{postId}/` — delete a post.
  static const String deletePost = '/api/v1/feed/posts';

  // ── Feed comments ──────────────────────────────────────────────────────────

  /// `GET /api/v1/feed/posts/{postId}/comments/` — get comments on a post.
  static const String getComments = '/api/v1/feed/posts';

  /// `POST /api/v1/feed/posts/{postId}/comments/` — post a comment on a post.
  static const String postComment = '/api/v1/feed/posts';

  /// `POST /api/v1/feed/comments/{commentId}/reply/` — reply to a comment.
  static const String replyComment = '/api/v1/feed/comments';

  /// `PUT /api/v1/feed/comments/{commentId}/` — edit a comment.
  static const String editComment = '/api/v1/feed/comments';

  /// `DELETE /api/v1/feed/comments/{commentId}/` — delete a comment.
  static const String deleteComment = '/api/v1/feed/comments';

  // ── Messaging ─────────────────────────────────────────────────────────────

  /// `GET` / `POST /api/v1/messages/conversations/` — list or start conversations.
  static const String messagingConversations =
      '/api/v1/messages/conversations/';

  /// Builds `GET`/`POST /api/v1/messages/conversations/{conv_id}/messages/`.
  static String messagingConversationMessages(String conversationId) =>
      '/api/v1/messages/conversations/$conversationId/messages/';

  /// Builds `POST /api/v1/messages/conversations/{conv_id}/read/`.
  static String messagingConversationRead(String conversationId) =>
      '/api/v1/messages/conversations/$conversationId/read/';

  /// Builds `POST /api/v1/messages/conversations/{conv_id}/report/`.
  static String messagingConversationReport(String conversationId) =>
      '/api/v1/messages/conversations/$conversationId/report/';

  /// Builds `POST`/`DELETE /api/v1/messages/conversations/{conv_id}/block/`.
  static String messagingConversationBlock(String conversationId) =>
      '/api/v1/messages/conversations/$conversationId/block/';

  // ── Notifications ─────────────────────────────────────────────────────────

  /// `GET /api/v1/notifications/` — list notifications.
  static const String notifications = '/api/v1/notifications/';

  /// `GET /api/v1/notifications/unread-count/` — unread notification count.
  static const String notificationsUnreadCount =
      '/api/v1/notifications/unread-count/';

  /// Builds `PATCH /api/v1/notifications/{notif_id}/read/`.
  static String notificationRead(String notificationId) =>
      '/api/v1/notifications/$notificationId/read/';

  /// `POST /api/v1/notifications/read-all/` — mark all notifications as read.
  static const String notificationsReadAll = '/api/v1/notifications/read-all/';

  // ── Devices (Push Notifications) ──────────────────────────────────────────

  /// `GET` / `POST /api/v1/devices/` — list or register device for push notifications.
  static const String devices = '/api/v1/devices/';

  /// Builds `DELETE /api/v1/devices/{device_id}/`.
  static String deviceById(String deviceId) => '/api/v1/devices/$deviceId/';
}
