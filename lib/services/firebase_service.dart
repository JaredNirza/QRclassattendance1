import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../models/attendance_record.dart';

enum AttendanceScanStatus { success, alreadyCheckedIn, unregistered }

class AttendanceScanResult {
  final AttendanceScanStatus status;
  final String message;
  final Student? student;
  final AttendanceRecord? record;

  AttendanceScanResult({
    required this.status,
    required this.message,
    this.student,
    this.record,
  });
}

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  FirebaseFirestore get firestore => _firestore;
  FirebaseAuth get auth => _auth;

  CollectionReference<Map<String, dynamic>> get _studentsCollection =>
      _firestore.collection('students');

  CollectionReference<Map<String, dynamic>> get _attendanceCollection =>
      _firestore.collection('attendance_logs');

  /// Helper to get today's date formatted as YYYY-MM-DD
  static String getTodayDateString([DateTime? date]) {
    final d = date ?? DateTime.now();
    return "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  /// Ensure anonymous authentication for Firestore access rules
  Future<void> ensureAuth() async {
    try {
      if (_auth.currentUser == null) {
        await _auth.signInAnonymously();
      }
    } catch (e) {
      debugPrint('Firebase Auth notice (can proceed if rules are open): $e');
    }
  }

  /// Saves a student document to the 'students' collection using student.id as document ID
  Future<void> addStudent(Student student) async {
    await ensureAuth();
    await _studentsCollection
        .doc(student.id)
        .set(student.toMap(), SetOptions(merge: true));
  }

  /// Marks a student as dropped (isDropped: true) or removes them, updating counters
  Future<void> deleteStudent(String studentId, {bool softDelete = true}) async {
    await ensureAuth();
    if (softDelete) {
      await _studentsCollection.doc(studentId).update({'isDropped': true});
    } else {
      await _studentsCollection.doc(studentId).delete();
      // Optionally clean up attendance logs for deleted student
      final logs = await _attendanceCollection
          .where('studentId', isEqualTo: studentId)
          .get();
      for (final doc in logs.docs) {
        await doc.reference.delete();
      }
    }
  }

  /// Restores a dropped student back to active roster
  Future<void> restoreStudent(String studentId) async {
    await ensureAuth();
    await _studentsCollection.doc(studentId).update({'isDropped': false});
  }

  /// Retrieves a student document by ID
  Future<Student?> getStudentById(String studentId) async {
    await ensureAuth();
    final doc = await _studentsCollection.doc(studentId).get();
    if (!doc.exists || doc.data() == null) return null;
    return Student.fromFirestore(doc);
  }

  /// Validates roster existence, checks duplicate daily scans, writes to attendance_logs
  Future<AttendanceScanResult> markAttendance({
    required String studentId,
    String? serviceId,
  }) async {
    await ensureAuth();
    final cleanId = studentId.trim();

    // 1. Validate roster existence
    final studentDoc = await _studentsCollection.doc(cleanId).get();
    if (!studentDoc.exists || studentDoc.data() == null) {
      return AttendanceScanResult(
        status: AttendanceScanStatus.unregistered,
        message: 'Unregistered Student ID: $cleanId',
      );
    }

    final student = Student.fromFirestore(studentDoc);
    if (student.isDropped) {
      return AttendanceScanResult(
        status: AttendanceScanStatus.unregistered,
        message: 'Student is Dropped / Inactive: ${student.fullName}',
        student: student,
      );
    }

    // 2. Check duplicate daily scans
    final todayStr = getTodayDateString();
    final existingLogs = await _attendanceCollection
        .where('studentId', isEqualTo: cleanId)
        .where('dateString', isEqualTo: todayStr)
        .limit(1)
        .get();

    if (existingLogs.docs.isNotEmpty) {
      final existingRecord = AttendanceRecord.fromFirestore(
        existingLogs.docs.first,
      );
      return AttendanceScanResult(
        status: AttendanceScanStatus.alreadyCheckedIn,
        message: 'Already Checked In: ${student.fullName}',
        student: student,
        record: existingRecord,
      );
    }

    // 3. Write new scan record to attendance_logs
    final now = DateTime.now();
    final newRecordData = <String, dynamic>{
      'studentId': student.id,
      'studentName': student.fullName,
      'dateString': todayStr,
      'timestamp': Timestamp.fromDate(now),
      if (serviceId != null && serviceId.isNotEmpty) 'serviceId': serviceId,
    };

    final docRef = await _attendanceCollection.add(newRecordData);
    final savedRecord = AttendanceRecord(
      id: docRef.id,
      studentId: student.id,
      studentName: student.fullName,
      dateString: todayStr,
      timestamp: now,
      serviceId: serviceId,
    );

    return AttendanceScanResult(
      status: AttendanceScanStatus.success,
      message: 'Marked Present: ${student.fullName}',
      student: student,
      record: savedRecord,
    );
  }

  /// Real-time Stream of active students (isDropped == false)
  Stream<List<Student>> getStudentsStream() {
    return _studentsCollection
        .where('isDropped', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => Student.fromFirestore(doc))
              .toList();
          list.sort(
            (a, b) =>
                a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase()),
          );
          return list;
        });
  }

  /// Real-time Stream of all students (including dropped)
  Stream<List<Student>> getAllStudentsStream() {
    return _studentsCollection.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Student.fromFirestore(doc))
          .toList();
      list.sort(
        (a, b) => a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase()),
      );
      return list;
    });
  }

  /// Real-time Stream of today's attendance records
  Stream<List<AttendanceRecord>> getTodayAttendanceStream() {
    final todayStr = getTodayDateString();
    return _attendanceCollection
        .where('dateString', isEqualTo: todayStr)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => AttendanceRecord.fromFirestore(doc))
              .toList();
          list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return list;
        });
  }

  /// Seed initial demo students if Firestore collection is empty
  Future<void> seedInitialDataIfEmpty() async {
    try {
      await ensureAuth();
      final existing = await _studentsCollection.limit(1).get();
      if (existing.docs.isEmpty) {
        final sampleStudents = [
          Student(
            id: '2026-10492',
            firstName: 'Juan',
            lastName: 'Dela Cruz',
            email: 'juan.delacruz@school.edu',
            photoPath: '',
            course: 'BSIT',
            yearLevel: '3rd Year',
            section: 'BSIT-3A',
            registeredAt: DateTime.now().subtract(const Duration(days: 3)),
            isDropped: false,
          ),
          Student(
            id: '2026-10884',
            firstName: 'Maria',
            lastName: 'Santos',
            email: 'maria.santos@school.edu',
            photoPath: '',
            course: 'BSCS',
            yearLevel: '3rd Year',
            section: 'BSCS-3A',
            registeredAt: DateTime.now().subtract(const Duration(days: 2)),
            isDropped: false,
          ),
          Student(
            id: '2026-11205',
            firstName: 'Kenneth',
            lastName: 'Reyes',
            email: 'kenneth.reyes@school.edu',
            photoPath: '',
            course: 'BSCpE',
            yearLevel: '4th Year',
            section: 'BSCpE-4B',
            registeredAt: DateTime.now().subtract(const Duration(days: 1)),
            isDropped: false,
          ),
        ];

        for (final s in sampleStudents) {
          await _studentsCollection.doc(s.id).set(s.toMap());
        }
      }
    } catch (e) {
      debugPrint('Initial data seed notice: $e');
    }
  }
}
