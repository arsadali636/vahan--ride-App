import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/doctor_connection.dart';
import '../../domain/entities/doctor_search_query.dart';
import '../../domain/entities/doctor_search_result.dart';
import '../../domain/entities/paginated_result.dart';
import '../../domain/entities/public_doctor_profile.dart';
import '../../domain/repositories/doctor_network_repository.dart';
import '../datasources/doctor_network_remote_data_source.dart';
import '../models/doctor_search_query_model.dart';

class DoctorNetworkRepositoryImpl implements DoctorNetworkRepository {
  DoctorNetworkRepositoryImpl({required this.remoteDataSource});

  final DoctorNetworkRemoteDataSource remoteDataSource;

  @override
  Future<PaginatedResult<DoctorSearchResult>> searchDoctors(
    DoctorSearchQuery query,
  ) async {
    try {
      final response = await remoteDataSource.searchDoctors(
        DoctorSearchQueryModel.fromDomain(query),
      );
      return response.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<PublicDoctorProfile> getDoctorProfile(String doctorId) async {
    try {
      final response = await remoteDataSource.getDoctorProfile(doctorId);
      return response.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<DoctorConnection> sendConnectionRequest(String doctorId) async {
    try {
      final model = await remoteDataSource.sendConnectionRequest(doctorId);
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<List<DoctorConnection>> listConnections({
    String type = 'accepted',
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await remoteDataSource.listConnections(
        type: type,
        page: page,
        pageSize: pageSize,
      );
      return response.results.map((m) => m.toEntity()).toList();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> acceptConnection(String connectionId) async {
    try {
      return await remoteDataSource.acceptConnection(connectionId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> rejectConnection(String connectionId) async {
    try {
      return await remoteDataSource.rejectConnection(connectionId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> removeConnection(String connectionId) async {
    try {
      return await remoteDataSource.removeConnection(connectionId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }
}
