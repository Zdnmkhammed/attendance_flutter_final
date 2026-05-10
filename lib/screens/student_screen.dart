import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/attendance_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  // TextEditingControllers stay local – they are pure UI state.
  final TextEditingController codeController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController groupController = TextEditingController();

  /// Key for the attendance Form – used to trigger validation.
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    codeController.dispose();
    nameController.dispose();
    groupController.dispose();
    super.dispose();
  }

  /// Validates the form first, then delegates to AttendanceProvider.
  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AttendanceProvider>();
    await provider.submitAttendance(
      code: codeController.text.trim(),
      studentName: nameController.text.trim(),
      groupName: groupController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // context.watch re-builds this widget whenever the provider notifies.
    final provider = context.watch<AttendanceProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text('Student Mode'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Mark Attendance',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Enter your 6-digit session code',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 24),

                // CODE
                CustomTextField(
                  controller: codeController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  fontSize: 20,
                  hintText: '000000',
                  validator: (value) {
                    if (!RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')) {
                      return 'Enter valid 6-digit code';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // NAME
                CustomTextField(
                  controller: nameController,
                  hintText: 'Surname Name',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // GROUP
                CustomTextField(
                  controller: groupController,
                  hintText: 'Group (e.g. CS-2440)',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your group';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                CustomButton(
                  label: 'Submit Attendance',
                  onPressed: provider.isStudentLoading ? null : _onSubmit,
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 50, vertical: 16),
                  borderRadius: 50,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  isLoading: provider.isStudentLoading,
                ),
                const SizedBox(height: 20),
                if (provider.studentResultMessage != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: provider.studentResultColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      provider.studentResultMessage!,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 16),
                    ),
                  ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}
