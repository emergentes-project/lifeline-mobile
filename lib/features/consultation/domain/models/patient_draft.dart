class FamilyContactDraft {
  const FamilyContactDraft({
    required this.name,
    required this.phone,
    this.relationship,
  });

  final String name;
  final String phone;
  final String? relationship;

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'relationship': relationship,
  };

  factory FamilyContactDraft.fromJson(Map<String, dynamic> json) =>
      FamilyContactDraft(
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        relationship: json['relationship'] as String?,
      );
}

class PatientDraft {
  const PatientDraft({
    required this.name,
    required this.ageYears,
    this.province,
    this.locationDescription,
    this.latitude,
    this.longitude,
    this.requesterPhone,
    this.allergies,
    this.bloodType,
    this.familyContacts = const [],
  });
  final String name;
  final int ageYears;
  final String? province;
  final String? locationDescription;
  final double? latitude;
  final double? longitude;
  final String? requesterPhone;
  final String? allergies;
  final String? bloodType;
  final List<FamilyContactDraft> familyContacts;
}
