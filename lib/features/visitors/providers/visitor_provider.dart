import 'package:employee_checkpoint/core/models/custom_response.dart';
import 'package:employee_checkpoint/core/models/visit_type.dart';
import 'package:employee_checkpoint/features/visitors/data/visitor_repository.dart';
import 'package:employee_checkpoint/features/visitors/providers/nda_provider.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:employee_checkpoint/shared/models/visitor_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reactive_forms/reactive_forms.dart';

final visitorProvider =
    StateNotifierProvider<VisitorNotifier, AsyncValue<CustomResponse<String?>>>(
        (ref) {
  return VisitorNotifier(ref: ref);
});

class VisitorNotifier
    extends StateNotifier<AsyncValue<CustomResponse<String?>>> {
  VisitorNotifier({required this.ref})
      : super(AsyncValue.data(CustomResponse(
          success: false,
          data: null,
        )));

  var ref;
  final _visitorRepository = VisitorRepository();

  createVisitor(VisitorModel visitor) async {
    state = const AsyncValue.loading();
    // Upload documents and signature
    var nda = ref.watch(ndaProvider);
    visitor = visitor.copyWith(
      ndaId: nda.value?.id ?? '',
    );
    var response = await _visitorRepository.createVisitor(visitor);

    if (response.success == true) {
      state = AsyncValue.data(response);
    } else {
      state = AsyncValue.error(
          response.message ?? 'Unknown error', StackTrace.current);
    }

    state = AsyncValue.data(response);
  }
}

final currentVisitorProvider = StateProvider<String?>((ref) {
  return null;
});

var visitorForm = FormGroup({
  'name': FormControl<String>(validators: [Validators.required]),
  'email':
      FormControl<String>(validators: [Validators.required, Validators.email]),
  'company': FormControl<String>(validators: [Validators.required]),
  'documentUrl1': FormControl<String>(),
  'documentUrl2': FormControl<String>(),
  'signatureImage': FormControl<String>(),
  'visitType': FormControl<VisitType>(validators: [
    Validators.required,
  ]),
  'employee': FormControl<EmployeeModel>(validators: [
    Validators.required,
  ]),
  'documentNumber': FormControl<String>(validators: [
    Validators.required,
  ]),
  'country': FormControl<String>(validators: [
    Validators.required,
  ]),
  'documentType': FormControl<String>(validators: [
    Validators.required,
  ]),
  'frontIdPhoto': FormControl<String>(),
  'backIdPhoto': FormControl<String>(),
});
