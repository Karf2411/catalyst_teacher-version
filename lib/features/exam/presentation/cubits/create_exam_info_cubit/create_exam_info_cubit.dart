import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:catalyst/features/exam/domain/repo/create_exam_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_exam_info_state.dart';

class CreateExamInfoCubit extends Cubit<CreateExamInfoState> {
  final CreateExamRepo _repo;

  CreateExamInfoCubit(this._repo) : super(CreateExamInfoInitial());

  Future<void> loadExamInfo() async {
    emit(CreateExamInfoLoading());
    final result = await _repo.loadExamInfo();

    result.fold(
      (failure) => emit(CreateExamInfoError(failure.errMessage)),
      (info) => emit(CreateExamInfoLoaded(info)),
    );
  }

  Future<void> saveExamInfo(ExamInfo examInfo) async {
    emit(CreateExamInfoLoading());
    final result = await _repo.saveExamInfo(examInfo);

    result.fold(
      (failure) => emit(CreateExamInfoError(failure.errMessage)),
      (_) => emit(CreateExamInfoSaved("Exam info saved")),
    );
  }

  void reset() {
    emit(CreateExamInfoInitial());
  }
}
