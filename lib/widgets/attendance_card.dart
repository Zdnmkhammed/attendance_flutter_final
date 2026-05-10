import 'package:flutter/material.dart';

/// A simple entry for display inside [AttendanceCard].
///
/// Intentionally lightweight — only holds what the card UI needs,
/// independent of the full [AttendanceRecord] model.
class AttendanceCardEntry {
  final String studentName;
  final bool present;

  const AttendanceCardEntry({
    required this.studentName,
    required this.present,
  });
}

/// Reusable card widget for displaying a group's attendance list.
///
/// The visual style matches the existing cards on the attendance list
/// screen: dark background, rounded corners, numbered student rows,
/// and colored Present / Absent badges.
class AttendanceCard extends StatelessWidget {
  final String groupName;
  final List<AttendanceCardEntry> students;

  const AttendanceCard({
    super.key,
    required this.groupName,
    required this.students,
  });

  @override
  Widget build(BuildContext context) {
    final presentCount = students.where((s) => s.present).length;
    final total = students.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: const Color(0xFF252525),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Group header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Group $groupName',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$presentCount / $total present',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Student list with numbering
            ...students.asMap().entries.map((entry) {
              final index = entry.key;
              final s = entry.value;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    // Number
                    Text(
                      '${index + 1}.',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(width: 8),
                    // Student name
                    Expanded(
                      child: Text(
                        s.studentName,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: s.present ? Colors.green : Colors.redAccent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        s.present ? 'Present' : 'Absent',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}