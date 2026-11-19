import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id; // Document ID, e.g. "2026-10492"
  final String firstName;
  final String lastName;
  final String email;
  final String photoPath;
  final String course;
  final String yearLevel;
  final String section;
  final DateTime registeredAt;
  final bool isDropped;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.photoPath,
    required this.course,
    required this.yearLevel,
    required this.section,
    required this.registeredAt,
    this.isDropped = false,
  });

  String get fullName => '$firstName $lastName'.trim();

  Student copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? photoPath,
    String? course,
    String? yearLevel,
    String? section,
    DateTime? registeredAt,
    bool? isDropped,
  }) {
    return Student(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      photoPath: photoPath ?? this.photoPath,
      course: course ?? this.course,
      yearLevel: yearLevel ?? this.yearLevel,
      section: section ?? this.section,
      registeredAt: registeredAt ?? this.registeredAt,
      isDropped: isDropped ?? this.isDropped,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'photoPath': photoPath,
    'course': course,
    'yearLevel': yearLevel,
    'section': section,
    'registeredAt': Timestamp.fromDate(registeredAt),
    'isDropped': isDropped,
  };

  factory Student.fromMap(Map<String, dynamic> map, [String? docId]) {
    DateTime parsedDate;
    final rawDate = map['registeredAt'];
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return Student(
      id: (map['id']?.toString() ?? docId ?? '').trim(),
      firstName: (map['firstName']?.toString() ?? '').trim(),
      lastName: (map['lastName']?.toString() ?? '').trim(),
      email: (map['email']?.toString() ?? '').trim(),
      photoPath: map['photoPath']?.toString() ?? '',
      course: map['course']?.toString() ?? 'BSIT',
      yearLevel: map['yearLevel']?.toString() ?? '3rd Year',
      section: map['section']?.toString() ?? 'Section A',
      registeredAt: parsedDate,
      isDropped: map['isDropped'] == true,
    );
  }

  factory Student.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Student.fromMap(data, doc.id);
  }
}
