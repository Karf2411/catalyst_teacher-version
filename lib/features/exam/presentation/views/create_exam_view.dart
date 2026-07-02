import 'package:catalyst/core/navigation/user_router.dart';
import 'package:catalyst/features/exam/presentation/controllers/create_exam_controller.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_info_cubit/create_exam_info_cubit.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_info_cubit/create_exam_info_state.dart';
import 'package:catalyst/features/exam/presentation/widgets/sections/create_exam_form_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/sections/create_exam_submit_section.dart';
import 'package:catalyst/features/my classes/presentation/cubits/get my classes cubit/get_my_classes_cubit_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CreateExamPage extends StatefulWidget {
  const CreateExamPage({super.key});

  @override
  State<CreateExamPage> createState() => _CreateExamPageState();
}

class _CreateExamPageState extends State<CreateExamPage> {
  final CreateExamController _controller = CreateExamController();
  bool _initialFilled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreateExamInfoCubit>().reset();
      context.read<CreateExamInfoCubit>().loadExamInfo();
      context.read<GetMyClassesCubitCubit>().getMyClasses();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateExamInfoCubit, CreateExamInfoState>(
      listener: (context, state) => _handleListener(context, state),
      builder: (context, state) {
        if (state is CreateExamInfoLoaded && !_initialFilled) {
          _controller.fillFromInfo(
            state.examInfo,
            [],
          ); // Classes handled inside section now
          _initialFilled = true;
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  CreateExamFormSection(controller: _controller),
                  CreateExamSubmitSection(
                    onPressed: () {
                      if (_controller.validateSync()) {
                        context.read<CreateExamInfoCubit>().saveExamInfo(
                          _controller.buildExamInfo(),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleListener(BuildContext context, CreateExamInfoState state) {
    if (state is CreateExamInfoSaved) {
      GoRouter.of(context).push(
        UserRouter.examQuestions,
        extra: {
          'defaultPoints': int.tryParse(
            _controller.defaultPointsController.text.trim(),
          ),
          'classId': _controller.selectedClass?.id.toString(),
        },
      );
    }
    if (state is CreateExamInfoError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
    }
  }
}
