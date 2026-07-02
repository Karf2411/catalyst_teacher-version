import 'package:catalyst/core/di/app_scope.dart';
import 'package:catalyst/core/keys/app_colors.dart';
import 'package:catalyst/core/navigation/bubble_liquid_glass_navbar.dart';
import 'package:catalyst/core/widgets/app_bar.dart';
import 'package:catalyst/core/widgets/base_scaffold.dart';
import 'package:catalyst/features/drawer/drawer.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_info_cubit/create_exam_info_cubit.dart';
import 'package:catalyst/features/exam/presentation/views/create_exam_view.dart';
import 'package:catalyst/features/home/presentation/views/home_view.dart';
import 'package:catalyst/features/my%20classes/presentation/cubits/create%20class%20cubit/create_class_cubit.dart';
import 'package:catalyst/features/my%20classes/presentation/cubits/get%20my%20classes%20cubit/get_my_classes_cubit_cubit.dart';
import 'package:catalyst/features/my%20classes/presentation/views/my_classes_view.dart';
import 'package:catalyst/features/my%20classes/presentation/widgets/create_class_dialog.dart';
import 'package:catalyst/features/student%20requests/presentation/cubits/approve%20reject%20request/approve_reject_request_cubit.dart';
import 'package:catalyst/features/student%20requests/presentation/cubits/get%20students%20requests%20cubit/get_students_requests_cubit.dart';
import 'package:catalyst/features/student%20requests/presentation/views/student_requests.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  int _index = 0;

  final items = [
    LiquidGlassNavItem(icon: Icons.home, label: 'Home'),
    LiquidGlassNavItem(icon: Icons.class_, label: 'My Classes'),
    LiquidGlassNavItem(icon: Icons.person, label: 'Student Req'),
    LiquidGlassNavItem(icon: Icons.add, label: 'Create Exam'),
  ];

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const HomeView();

      case 1:
        return const MyClassesView();

      case 2:
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<GetStudentsRequestsCubit>()),
            BlocProvider(create: (_) => sl<ApproveRejectRequestCubit>()),
          ],
          child: const StudentRequestsView(),
        );

      case 3:
        return BlocProvider(
          create: (_) => sl<CreateExamInfoCubit>(),
          child: const CreateExamPage(),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<CreateClassCubit>()),
        BlocProvider(create: (_) => sl<GetMyClassesCubitCubit>()),
      ],
      child: Builder(
        builder: (context) {
          return BaseScaffold(
            appBar: CustomAppBar(
              title: items[_index].label,
              actions: [
                if (_index == 0)
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {},
                  ),

                if (_index == 1)
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      final createClassCubit = context.read<CreateClassCubit>();

                      final getMyClassesCubit = context
                          .read<GetMyClassesCubitCubit>();

                      showDialog(
                        context: context,
                        builder: (_) {
                          return MultiBlocProvider(
                            providers: [
                              BlocProvider.value(value: createClassCubit),
                              BlocProvider.value(value: getMyClassesCubit),
                            ],
                            child: const CreateClassDialog(),
                          );
                        },
                      );
                    },
                  ),

                if (_index == 2)
                  IconButton(icon: const Icon(Icons.add), onPressed: () {}),

                if (_index == 3)
                  IconButton(icon: const Icon(Icons.add), onPressed: () {}),
              ],
            ),

            drawer: const CustomDrawer(),

            child: LiquidGlassNavBar(
              bubbleColor: Colors.white,
              backgroundColor: AppColors.color1,
              backgroundOpacity: 0.9,
              itemColor: Colors.white,
              currentIndex: _index,
              onPageChanged: (i) {
                setState(() => _index = i);
              },
              pages: [
                _buildPage(0),
                _buildPage(1),
                _buildPage(2),
                _buildPage(3),
              ],
              items: items,
              bottomPadding: 16,
              horizontalPadding: 16,
              bubbleBorderWidth: 1,
              bubbleOpacity: 0.4,
            ),
          );
        },
      ),
    );
  }
}
