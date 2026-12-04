import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/availability_item.dart';
import '../../domain/entities/availability_preferences.dart';
import '../../domain/entities/availability_slot.dart';
import '../../domain/entities/shift_request.dart';
import '../../domain/entities/shift_requirement.dart';
import '../../domain/repositories/availability_repository.dart';
import '../datasources/availability_remote_data_source.dart';
import '../models/availability_model.dart';
import '../models/availability_preferences_model.dart';
import '../models/availability_slot_model.dart';
import '../models/shift_requirement_model.dart';

class AvailabilityRepositoryImpl implements AvailabilityRepository {
  final AvailabilityRemoteDataSource remoteDataSource;

  AvailabilityRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<AvailabilityItem>> listMyAvailabilities({bool? isActive}) async {
    try {
      final models = await remoteDataSource.listMyAvailabilities(
        isActive: isActive,
      );
      final items = await Future.wait(
        models.map((m) async {
          final item = m.toEntity();
          if (m.id == null || m.id!.isEmpty) return item;
          try {
            final slots = await remoteDataSource.listSlots(m.id!);
            return item.copyWith(
              slots: slots.map((s) => s.toEntity()).toList(),
            );
          } catch (_) {
            return item;
          }
        }),
      );
      return items;
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<AvailabilityItem> createAvailability({
    required String availabilityType,
    required String availableFrom,
    required String availableUntil,
    List<AvailabilitySlot> slots = const [],
    String? minimumCompensation,
    String currency = 'INR',
    String? notes,
  }) async {
    try {
      final model = await remoteDataSource.createAvailability(
        AvailabilityModel(
          availabilityType: availabilityType,
          availableFrom: availableFrom,
          availableUntil: availableUntil,
          minimumCompensation: minimumCompensation,
          currency: currency,
          notes: notes,
          slots: slots
              .map(
                (s) => AvailabilitySlotModel(
                  id: s.id,
                  slotDate: s.slotDate,
                  startTime: s.startTime,
                  endTime: s.endTime,
                  isBooked: s.isBooked,
                ),
              )
              .toList(),
        ),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<AvailabilityItem> updateAvailability({
    required String availabilityId,
    required Map<String, dynamic> update,
  }) async {
    try {
      final model = await remoteDataSource.updateAvailability(
        availabilityId,
        update,
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> deleteAvailability(String availabilityId) async {
    try {
      await remoteDataSource.deleteAvailability(availabilityId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<List<AvailabilitySlot>> listSlots(String availabilityId) async {
    try {
      final models = await remoteDataSource.listSlots(availabilityId);
      return models.map((m) => m.toEntity()).toList();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<AvailabilitySlot> addSlot({
    required String availabilityId,
    required String slotDate,
    required String startTime,
    required String endTime,
  }) async {
    try {
      final model = await remoteDataSource.addSlot(
        availabilityId,
        AvailabilitySlotModel(
          slotDate: slotDate,
          startTime: startTime,
          endTime: endTime,
        ),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<AvailabilitySlot> updateSlot({
    required String slotId,
    required String slotDate,
    required String startTime,
    required String endTime,
  }) async {
    try {
      final model = await remoteDataSource.updateSlot(
        slotId,
        AvailabilitySlotModel(
          slotDate: slotDate,
          startTime: startTime,
          endTime: endTime,
        ),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> deleteSlot(String slotId) async {
    try {
      await remoteDataSource.deleteSlot(slotId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<AvailabilityPreferencesEntity> getPreferences() async {
    try {
      final model = await remoteDataSource.getPreferences();
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<AvailabilityPreferencesEntity> updatePreferences({
    List<String> preferredAvailabilityTypes = const [],
    int? preferredRadiusKm,
    String? minimumCompensation,
    String currency = 'INR',
    bool autoAccept = false,
  }) async {
    try {
      final model = await remoteDataSource.updatePreferences(
        AvailabilityPreferencesModel(
          preferredAvailabilityTypes: preferredAvailabilityTypes,
          preferredRadiusKm: preferredRadiusKm,
          minimumCompensation: minimumCompensation,
          currency: currency,
          autoAccept: autoAccept,
        ),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<List<ShiftRequestEntity>> listMyShiftRequests() async {
    try {
      final models = await remoteDataSource.listMyShiftRequests();
      return models.map((m) => m.toEntity()).toList();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> respondToShiftRequest({
    required String requestId,
    required bool accept,
  }) async {
    try {
      return await remoteDataSource.respondToShiftRequest(
        requestId: requestId,
        accept: accept,
      );
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<List<ShiftRequirement>> listShiftRequirements({
    String? urgency,
    String? city,
    String? specialty,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final models = await remoteDataSource.listShiftRequirements(
        urgency: urgency,
        city: city,
        specialty: specialty,
        page: page,
        pageSize: pageSize,
      );
      return models.map((m) => m.toEntity()).toList();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> requestShift(String requirementId) async {
    try {
      return await remoteDataSource.requestShift(requirementId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<ShiftRequirement> postShiftRequirement(
    ShiftRequirement requirement,
  ) async {
    try {
      final model = await remoteDataSource.postShiftRequirement(
        ShiftRequirementModel(
          id: requirement.id,
          hospitalId: requirement.hospitalId,
          specialtyId: requirement.specialtyId,
          requirementDate: requirement.requirementDate,
          startTime: requirement.startTime,
          endTime: requirement.endTime,
          city: requirement.city,
          state: requirement.state,
          compensation: requirement.compensation,
          currency: requirement.currency,
          doctorsRequired: requirement.doctorsRequired,
          urgency: requirement.urgency,
          notes: requirement.notes,
          createdAt: requirement.createdAt,
        ),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> listAvailableDoctors({
    String? availabilityType,
    String? city,
  }) async {
    try {
      return await remoteDataSource.listAvailableDoctors(
        availabilityType: availabilityType,
        city: city,
      );
    } catch (_) {
      return [];
    }
  }
}
