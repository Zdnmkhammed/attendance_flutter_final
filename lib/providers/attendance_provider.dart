import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/firestore_service.dart';

/// Central state manager for attendance-related data.
///
/// Holds loading / result / session state that was previously
/// scattered across individual screens.
/// Screens listen to this via `context.watch<AttendanceProvider>()`
/// and call methods via `context.read<AttendanceProvider>()`.
class AttendanceProvider extends ChangeNotifier {
  // ──────────────────────────────────────────────
  //  STUDENT-SIDE STATE
  // ──────────────────────────────────────────────

  bool _isStudentLoading = false;
  String? _studentResultMessage;
  Color? _studentResultColor;

  bool get isStudentLoading => _isStudentLoading;
  String? get studentResultMessage => _studentResultMessage;
  Color? get studentResultColor => _studentResultColor;

  /// Clears the student result banner (e.g. when navigating away).
  void clearStudentResult() {
    _studentResultMessage = null;
    _studentResultColor = null;
    notifyListeners();
  }

  /// Validates input, checks geolocation, queries Firestore for the
  /// session, computes distance, and writes an attendance record.
  Future<void> submitAttendance({
    required String code,
    required String studentName,
    required String groupName,
  }) async {
    // ── Input validation ──
    if (code.length != 6) {
      _studentResultMessage = 'Enter valid 6-digit code';
      _studentResultColor = Colors.orange;
      notifyListeners();
      return;
    }
    if (studentName.isEmpty || groupName.isEmpty) {
      _studentResultMessage = 'Enter your name and group';
      _studentResultColor = Colors.orange;
      notifyListeners();
      return;
    }

    _isStudentLoading = true;
    _studentResultMessage = null;
    notifyListeners();

    try {
      // 1) Проверяем локацию
      final hasPermission = await _ensureLocationPermission();
      if (!hasPermission) {
        _isStudentLoading = false;
        _studentResultMessage = 'Location permission required';
        _studentResultColor = Colors.orange;
        notifyListeners();
        return;
      }

      // 2) Ищем сессию по коду
      final sessionSnap =
          await FirestoreService.instance.getActiveSessionByCode(code);

      if (sessionSnap == null || !sessionSnap.exists) {
        _isStudentLoading = false;
        _studentResultMessage = 'Session not found or expired';
        _studentResultColor = Colors.red;
        notifyListeners();
        return;
      }

      final data = sessionSnap.data()!;
      final double teacherLat = (data['teacherLat'] as num).toDouble();
      final double teacherLon = (data['teacherLon'] as num).toDouble();
      final int radiusMeters = (data['radiusMeters'] as num).toInt();

      // 3) Берём позицию студента
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final distance = Geolocator.distanceBetween(
        teacherLat,
        teacherLon,
        pos.latitude,
        pos.longitude,
      );

      final bool isPresent = distance <= radiusMeters;

      // 4) Пишем в коллекцию attendance
      await FirestoreService.instance.submitAttendance(
        sessionId: sessionSnap.id,
        sessionCode: code,
        studentName: studentName,
        groupName: groupName,
        studentLat: pos.latitude,
        studentLon: pos.longitude,
        distanceMeters: distance,
        present: isPresent,
      );

      _isStudentLoading = false;
      if (isPresent) {
        _studentResultMessage = '✅ You are marked present!';
        _studentResultColor = Colors.green;
      } else {
        _studentResultMessage =
            '❌ You are out of range (${distance.toStringAsFixed(1)} m)';
        _studentResultColor = Colors.red;
      }
      notifyListeners();
    } catch (e) {
      _isStudentLoading = false;
      _studentResultMessage = '⚠️ Error: $e';
      _studentResultColor = Colors.orange;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────
  //  TEACHER-SIDE STATE
  // ──────────────────────────────────────────────

  bool _isSaving = false;
  String? _sessionCode;
  String? _sessionId;

  bool get isSaving => _isSaving;
  String? get sessionCode => _sessionCode;
  String? get sessionId => _sessionId;

  /// Creates a new attendance session in Firestore.
  ///
  /// Returns `true` on success (the caller should then start
  /// the timer animation).
  /// Returns `false` if location permission is denied.
  /// Throws on Firestore / network errors (caller shows SnackBar).
  Future<bool> startSession() async {
    if (_isSaving) return false;

    _isSaving = true;
    notifyListeners();

    try {
      // 1) Генерируем код
      final rnd = Random();
      final code = (100000 + rnd.nextInt(900000)).toString();

      // 2) Получаем геолокацию учителя
      final hasPermission = await _ensureLocationPermission();
      if (!hasPermission) {
        _isSaving = false;
        notifyListeners();
        return false; // caller should show a SnackBar
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 3) Сохраняем сессию в Firestore
      final id = await FirestoreService.instance.createSession(
        code: code,
        teacherLat: pos.latitude,
        teacherLon: pos.longitude,
        radiusMeters: 30,
      );

      _sessionCode = code;
      _sessionId = id;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSaving = false;
      notifyListeners();
      rethrow; // let the UI handle the error message
    }
  }

  /// Resets teacher session state (called when timer expires).
  void clearSession() {
    _sessionCode = null;
    _sessionId = null;
    notifyListeners();
  }

  // ──────────────────────────────────────────────
  //  SHARED HELPER
  // ──────────────────────────────────────────────

  Future<bool> _ensureLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }
}
