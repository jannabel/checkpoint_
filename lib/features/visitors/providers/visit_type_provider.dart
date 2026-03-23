import 'package:employee_checkpoint/core/models/visit_type.dart';
import 'package:employee_checkpoint/features/visitors/data/visitor_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final visitTypeProvider =
    StateNotifierProvider<VisitTypeNotifier, AsyncValue<List<VisitType>>>(
        (ref) {
  return VisitTypeNotifier();
});

class VisitTypeNotifier extends StateNotifier<AsyncValue<List<VisitType>>> {
  final VisitorRepository _visitorRepository = VisitorRepository();
  VisitTypeNotifier() : super(const AsyncValue.loading()) {
    getAll();
  }
  Future<void> getAll() async {
    try {
      await _visitorRepository.getVisitTypes().then((visitTypes) {
        state = AsyncValue.data(visitTypes);
      });
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}
