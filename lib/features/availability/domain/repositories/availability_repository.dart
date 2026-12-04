import '../entities/availability_item.dart';
import '../entities/availability_preferences.dart';
import '../entities/availability_slot.dart';
import '../entities/shift_request.dart';
import '../entities/shift_requirement.dart';

abstract class AvailabilityRepository {
  Future<List<AvailabilityItem>> listMyAvailabilities({bool? isActive});

  Future<AvailabilityItem> createAvailability({
    required String availabilityType,
    required String availableFrom,
    required String availableUntil,
    List<AvailabilitySlot> slots = const [],
    String? minimumCompensation,
    String currency = 'INR',
    String? notes,
  });

  Future<AvailabilityItem> updateAvailability({
    required String availabilityId,
    required Map<String, dynamic> update,
  });

  Future<void> deleteAvailability(String availabilityId);

  Future<List<AvailabilitySlot>> listSlots(String availabilityId);

  Future<AvailabilitySlot> addSlot({
    required String availabilityId,
    required String slotDate,
    required String startTime,
    required String endTime,
  });

  Future<AvailabilitySlot> updateSlot({
    required String slotId,
    required String slotDate,
    required String startTime,
    required String endTime,
  });

  Future<void> deleteSlot(String slotId);

  Future<AvailabilityPreferencesEntity> getPreferences();

  Future<AvailabilityPreferencesEntity> updatePreferences({
    List<String> preferredAvailabilityTypes = const [],
    int? preferredRadiusKm,
    String? minimumCompensation,
    String currency = 'INR',
    bool autoAccept = false,
  });

  Future<List<ShiftRequestEntity>> listMyShiftRequests();

  Future<Map<String, dynamic>> respondToShiftRequest({
    required String requestId,
    required bool accept,
  });

  Future<List<ShiftRequirement>> listShiftRequirements({
    String? urgency,
    String? city,
    String? specialty,
    int page = 1,
    int pageSize = 20,
  });

  Future<bool> requestShift(String requirementId);

  Future<ShiftRequirement> postShiftRequirement(ShiftRequirement requirement);

  Future<List<Map<String, dynamic>>> listAvailableDoctors({
    String? availabilityType,
    String? city,
  });
}
