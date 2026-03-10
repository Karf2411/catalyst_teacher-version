import 'package:catalyst/core/utils/vlidation.dart';
import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:catalyst/features/my%20classes/data/models/get_my_classes.dart';
import 'package:flutter/material.dart';

class CreateExamController extends ChangeNotifier {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController marksController = TextEditingController();
  final TextEditingController defaultPointsController = TextEditingController(
    text: '1',
  );

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  DateTime? dateTime;
  DateTime? closingDate;
  Lesson? selectedClass;
  String examType = 'Midterm';

  AutovalidateMode autoValidateMode = AutovalidateMode.disabled;
  String? dateTimeError;
  String? closingDateError;

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    durationController.dispose();
    marksController.dispose();
    defaultPointsController.dispose();
    super.dispose();
  }

  void reset() {
    titleController.clear();
    descController.clear();
    durationController.clear();
    marksController.clear();
    defaultPointsController.text = '1';
    dateTime = null;
    closingDate = null;
    selectedClass = null;
    examType = 'Midterm';
    autoValidateMode = AutovalidateMode.disabled;
    dateTimeError = null;
    closingDateError = null;
    notifyListeners();
  }

  void onClassChanged(Lesson? value) {
    selectedClass = value;
    notifyListeners();
  }

  void onTypeChanged(String? value) {
    if (value != null) {
      examType = value;
      notifyListeners();
    }
  }

  void fillFromInfo(ExamInfo info, List<Lesson> availableClasses) {
    titleController.text = info.title ?? '';
    descController.text = info.description ?? '';
    durationController.text = info.durationMinutes?.toString() ?? '';
    marksController.text = info.totalMarks?.toString() ?? '';
    defaultPointsController.text = info.defaultPoints?.toString() ?? '1';
    dateTime = info.scheduledAt;
    closingDate = info.closingDate;
    examType = info.examType ?? 'Midterm';

    if (info.classIds.isNotEmpty && availableClasses.isNotEmpty) {
      try {
        selectedClass = availableClasses.firstWhere(
          (c) => c.id.toString() == info.classIds.first,
        );
      } catch (_) {}
    }
    notifyListeners();
  }

  bool validateSync() {
    final valid = formKey.currentState?.validate() ?? false;

    dateTimeError = Validation.validateExamStartDate(dateTime);
    closingDateError = Validation.validateExamClosingDate(
      closingDate,
      dateTime,
    );

    if (!valid || dateTimeError != null || closingDateError != null) {
      autoValidateMode = AutovalidateMode.always;
      notifyListeners();
      return false;
    }
    return true;
  }

  ExamInfo buildExamInfo() {
    return ExamInfo(
      title: titleController.text.trim(),
      description: descController.text.trim(),
      totalMarks: int.tryParse(marksController.text.trim()),
      durationMinutes: int.tryParse(durationController.text.trim()),
      scheduledAt: dateTime,
      classIds: selectedClass != null ? [selectedClass!.id.toString()] : [],
      defaultPoints: int.tryParse(defaultPointsController.text.trim()),
      examType: examType,
      closingDate: closingDate,
    );
  }

  void updateDateTime(DateTime? value) {
    dateTime = value;
    dateTimeError = null;
    notifyListeners();
  }

  void updateClosingDate(DateTime? value) {
    closingDate = value;
    notifyListeners();
  }
}
