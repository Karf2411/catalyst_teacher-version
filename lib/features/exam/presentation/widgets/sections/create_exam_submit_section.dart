import 'package:catalyst/core/widgets/custom_button.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_info_cubit/create_exam_info_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:catalyst/features/exam/presentation/cubits/create_exam_info_cubit/create_exam_info_cubit.dart';

class CreateExamSubmitSection extends StatelessWidget {
  const CreateExamSubmitSection({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreateExamInfoCubit, CreateExamInfoState>(
      builder: (context, state) {
        if (state is CreateExamInfoLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 25),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 25),
          child: CustomButton(text: 'NEXT', onPressed: onPressed),
        );
      },
    );
  }
}
