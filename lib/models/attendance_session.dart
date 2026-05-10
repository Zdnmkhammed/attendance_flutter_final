import 'package:cloud_firestore/cloud_firestore.dart';

/// Data model for a teacher attendance session.
///
/// Field names match the Firestore `sessions` collection exactly.
class AttendanceSession {
  final String id;
  final String code;
  final double teacherLat;
  final double teacherLon;
  final int radiusMeters;
  final DateTime createdAt;
  final DateTime expiresAt;

  const AttendanceSession({
    required this.id,
    required this.code,
    required this.teacherLat,
    required this.teacherLon,
    required this.radiusMeters,
    required this.createdAt,
    required this.expiresAt,
  });

  /// Whether the session is still active (not expired).
  bool get isActive => DateTime.now().isBefore(expiresAt);

  /// Creates an [AttendanceSession] from a raw [Map] (e.g. Firestore data).
  ///
  /// [id] is the Firestore document ID, passed separately because it is
  /// not stored inside the document data itself.
  factory AttendanceSession.fromMap(String id, Map<String, dynamic> map) {
    return AttendanceSession(
      id: id,
      code: map['code'] as String,
      teacherLat: (map['teacherLat'] as num).toDouble(),
      teacherLon: (map['teacherLon'] as num).toDouble(),
      radiusMeters: (map['radiusMeters'] as num).toInt(),
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : map['createdAt'] as DateTime,
      expiresAt: (map['expiresAt'] is Timestamp)
          ? (map['expiresAt'] as Timestamp).toDate()
          : map['expiresAt'] as DateTime,
    );
  }

  /// Convenience constructor from a Firestore [DocumentSnapshot].
  factory AttendanceSession.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return AttendanceSession.fromMap(doc.id, doc.data()!);
  }

  /// Converts the session to a [Map] suitable for Firestore writes.
  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'teacherLat': teacherLat,
      'teacherLon': teacherLon,
      'radiusMeters': radiusMeters,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
    };
  }
}
