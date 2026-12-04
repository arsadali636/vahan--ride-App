/// Specialty mapping and resolver for DocConnect Pro.
///
/// Maps backend master specialty UUIDs to user-friendly specialty names,
/// preventing raw database UUIDs from leaking into the user interface.
library;

const Map<String, String> kSpecialtyMap = {
  '8617da80-832c-4ee6-9b9d-2e689f67e2de': 'Anesthesiology',
  '2a48a8dd-6839-4af0-96d8-1d2a52b02a42': 'Cardiology',
  'ef200429-b35d-427a-b291-e12ce48a9ff5': 'Dermatology',
  'ebce34d7-396f-4770-b48f-665ff6aed162': 'General Medicine',
  '833ad767-701d-4987-9f70-8159512e1411': 'General Physician',
  '6fc8f47b-af63-4a00-9291-ac46fc24ce99': 'Neurology',
  'dd9258b0-67a4-4eb9-bfd0-5c00f91a5474': 'Orthopedics',
  'b99dc400-6edb-4cf8-9557-92ad2266b97b': 'Pediatrics',
  '610b7b0b-4d0b-41df-8e93-ff2943b221b0': 'Radiology',
};

/// Resolves a human-readable specialty title from a specialization UUID,
/// raw qualification string, headline, or clinical interests list.
/// Guarantees that a raw UUID is NEVER returned.
String resolveSpecialty(
  String? idOrName, {
  String? headline,
  List<String>? clinicalInterests,
}) {
  if (idOrName != null && idOrName.trim().isNotEmpty) {
    final cleaned = idOrName.trim();
    final lower = cleaned.toLowerCase();
    if (kSpecialtyMap.containsKey(lower)) {
      return kSpecialtyMap[lower]!;
    }
    final isUuid = RegExp(r'^[0-9a-fA-F-]{30,}$').hasMatch(cleaned);
    if (!isUuid) {
      return cleaned;
    }
  }

  // Fallback 1: Extract from professional headline if structured (e.g. "Cardiologist · AIIMS Delhi · 12 yrs")
  if (headline != null && headline.contains('·')) {
    final firstPart = headline.split('·').first.trim();
    if (firstPart.isNotEmpty && !firstPart.contains('-')) {
      return firstPart;
    }
  }

  // Fallback 2: Clinical interests
  if (clinicalInterests != null && clinicalInterests.isNotEmpty) {
    final firstInterest = clinicalInterests.first.trim();
    if (firstInterest.isNotEmpty) {
      return firstInterest;
    }
  }

  // Fallback 3: Headline if short and clean
  if (headline != null &&
      headline.trim().isNotEmpty &&
      headline.trim().length <= 30 &&
      !headline.contains('-')) {
    return headline.trim();
  }

  return 'General Physician';
}
