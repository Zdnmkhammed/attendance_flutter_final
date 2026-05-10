import 'package:cloud_firestore/cloud_firestore.dart';

/// Data model for a student attendance record.
///
/// Field names match the Firestore `attendance` collection exactly.
class AttendanceRecord {
  final String id;
  final String sessionId;
  final String sessionCode;
  final String studentName;
  final String groupName;
  final double studentLat;
  final double studentLon;
  final double distanceMeters;
  final bool present;
  final DateTime createdAt;

  const AttendanceRecord({
    required this.id,
    required this.sessionId,
    required this.sessionCode,
    required this.studentName,
    required this.groupName,
    required this.studentLat,
    required this.studentLon,
    required this.distanceMeters,
    required this.present,
    required this.createdAt,
  });

  /// Creates an [AttendanceRecord] from a raw [Map] (e.g. Firestore data).
  ///
  /// [id] is the Firestore document ID, passed separately because it is
  /// not stored inside the document data itself.
  factory AttendanceRecord.fromMap(String id, Map<String, dynamic> map) {
    return AttendanceRecord(
      id: id,
      sessionId: map['sessionId'] as String,
      sessionCode: map['sessionCode'] as String,
      studentName: (map['studentName'] ?? '') as String,
      groupName: (map['groupName'] ?? '') as String,
      studentLat: (map['studentLat'] as num).toDouble(),
      studentLon: (map['studentLon'] as num).toDouble(),
      distanceMeters: (map['distanceMeters'] as num).toDouble(),
      present: (map['present'] ?? true) as bool,
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : map['createdAt'] as DateTime,
    );
  }

  /// Convenience constructor from a Firestore [DocumentSnapshot].
  factory AttendanceRecord.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return AttendanceRecord.fromMap(doc.id, doc.data()!);
  }

  /// Converts the record to a [Map] suitable for Firestore writes.
  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'sessionCode': sessionCode,
      'studentName': studentName,
      'groupName': groupName,
      'studentLat': studentLat,
      'studentLon': studentLon,
      'distanceMeters': distanceMeters,
      'present': present,
      'createdAt': createdAt,
    };
  }
}
