import '../entities/doctor_connection.dart';
import '../entities/doctor_search_query.dart';
import '../entities/doctor_search_result.dart';
import '../entities/paginated_result.dart';
import '../entities/public_doctor_profile.dart';

/// Repository for the doctor professional network (discovery and connections).
abstract class DoctorNetworkRepository {
  /// Searches discoverable doctors with [query] and returns one page of
  /// results plus pagination metadata.
  Future<PaginatedResult<DoctorSearchResult>> searchDoctors(
    DoctorSearchQuery query,
  );

  /// Fetches a doctor's public profile by [doctorId].
  Future<PublicDoctorProfile> getDoctorProfile(String doctorId);

  /// Sends a connection request to [doctorId].
  Future<DoctorConnection> sendConnectionRequest(String doctorId);

  /// Lists connections of type [type] ('accepted', 'received', 'sent').
  Future<List<DoctorConnection>> listConnections({
    String type = 'accepted',
    int page = 1,
    int pageSize = 20,
  });

  /// Accepts an incoming connection request.
  Future<bool> acceptConnection(String connectionId);

  /// Rejects an incoming connection request.
  Future<bool> rejectConnection(String connectionId);

  /// Removes an existing connection.
  Future<bool> removeConnection(String connectionId);
}
