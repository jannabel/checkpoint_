import 'package:employee_checkpoint/features/visitors/data/nda_repository.dart';
import 'package:employee_checkpoint/features/visitors/providers/visitor_provider.dart';
import 'package:employee_checkpoint/shared/models/visitor_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ndaProvider =
    StateNotifierProvider<NDANotifier, AsyncValue<NDAModel>>((ref) {
  return NDANotifier();
});

class NDANotifier extends StateNotifier<AsyncValue<NDAModel>> {
  NDANotifier() : super(const AsyncValue.loading());

  final NDARepository _ndaRepository = NDARepository();

  getNDA() async {
    try {
      state = const AsyncValue.loading();
      var visitor = VisitorModel.fromJsonNDA(visitorForm.value);

      final response = await _ndaRepository.getNDA(visitor);
      state = AsyncValue.data(response);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow; // Re-throw the error for further handling if needed
    }
  }
}
