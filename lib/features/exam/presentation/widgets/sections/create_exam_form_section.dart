import 'package:catalyst/features/exam/presentation/widgets/exam_date_picker.dart';
import 'package:flutter/material.dart';
import '../../controllers/create_exam_controller.dart';
import '../fields/exam_class_dropdown.dart';
import '../fields/exam_description_field.dart';
import '../fields/exam_duration_field.dart';
import '../fields/exam_marks_field.dart';
import '../fields/exam_points_field.dart';
import '../fields/exam_title_field.dart';
import '../fields/exam_type_dropdown.dart';
import '../components/exam_label.dart';
import 'package:catalyst/features/my classes/data/models/get_my_classes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:catalyst/features/my classes/presentation/cubits/get my classes cubit/get_my_classes_cubit_cubit.dart';
import 'package:catalyst/features/my classes/presentation/cubits/get my classes cubit/get_my_classes_cubit_state.dart';

class CreateExamFormSection extends StatelessWidget {
  const CreateExamFormSection({super.key, required this.controller});

  final CreateExamController controller;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetMyClassesCubitCubit, GetMyClassesCubitState>(
      builder: (context, classesState) {
        List<Lesson> availableClasses = [];
        if (classesState is GetMyClassesCubitSuccess) {
          availableClasses = classesState.response;
        }

        return Form(
          key: controller.formKey,
          autovalidateMode: controller.autoValidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExamTitleField(controller: controller.titleController),
              const SizedBox(height: 12),
              ExamDescriptionField(controller: controller.descController),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ExamClassDropdown(
                      availableClasses: availableClasses,
                      selectedClass: controller.selectedClass,
                      onChanged: controller.onClassChanged,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ExamTypeDropdown(
                      examType: controller.examType,
                      onChanged: controller.onTypeChanged,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ExamPointsField(
                      controller: controller.defaultPointsController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const ExamLabel(text: 'Date & Time'),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => ExamDatePicker(
                  dateTime: controller.dateTime,
                  onTap: () => _onPickDateTime(context),
                  errorText: controller.dateTimeError,
                ),
              ),
              const SizedBox(height: 12),
              const ExamLabel(text: 'Closing Date & Time'),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => ExamDatePicker(
                  dateTime: controller.closingDate,
                  onTap: () => _onPickClosingDateTime(context),
                  errorText: controller.closingDateError,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ExamDurationField(
                      controller: controller.durationController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ExamMarksField(
                      controller: controller.marksController,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _onPickDateTime(BuildContext context) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (d == null || !context.mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (t == null) return;

    controller.updateDateTime(
      DateTime(d.year, d.month, d.day, t.hour, t.minute),
    );
  }

  Future<void> _onPickClosingDateTime(BuildContext context) async {
    final d = await showDatePicker(
      context: context,
      initialDate: controller.closingDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (d == null || !context.mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        controller.closingDate ?? DateTime.now(),
      ),
    );
    if (t == null) return;

    controller.updateClosingDate(
      DateTime(d.year, d.month, d.day, t.hour, t.minute),
    );
  }
}
