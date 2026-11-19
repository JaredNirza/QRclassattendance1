import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecord {
  final String? id; // Firestore document ID
  final String studentId;
  final String studentName;
  final String dateString; // "YYYY-MM-DD"
  final DateTime timestamp;
  final String? serviceId;

  AttendanceRecord({
    dynamic id,
    required this.studentId,
    required this.studentName,
    String? dateString,
    required this.timestamp,
    this.serviceId,
  }) : id = id?.toString(),
       dateString =
           dateString ??
           "${timestamp.year.toString().padLeft(4, '0')}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}";

  Map<String, dynamic> toMap() => {
    'studentId': studentId,
    'studentName': studentName,
    'dateString': dateString,
    'timestamp': Timestamp.fromDate(timestamp),
    if (serviceId != null) 'serviceId': serviceId,
  };

  factory AttendanceRecord.fromMap(Map<String, dynamic> map, [String? docId]) {
    DateTime parsedTime;
    final rawTime = map['timestamp'];
    if (rawTime is Timestamp) {
      parsedTime = rawTime.toDate();
    } else if (rawTime is String) {
      parsedTime = DateTime.tryParse(rawTime) ?? DateTime.now();
    } else {
      parsedTime = DateTime.now();
    }

    return AttendanceRecord(
      id: docId ?? map['id']?.toString(),
      studentId: map['studentId']?.toString() ?? '',
      studentName: map['studentName']?.toString() ?? '',
      dateString:
          map['dateString']?.toString() ??
          "${parsedTime.year.toString().padLeft(4, '0')}-${parsedTime.month.toString().padLeft(2, '0')}-${parsedTime.day.toString().padLeft(2, '0')}",
      timestamp: parsedTime,
      serviceId: map['serviceId']?.toString(),
    );
  }

  factory AttendanceRecord.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return AttendanceRecord.fromMap(data, doc.id);
  }
}
