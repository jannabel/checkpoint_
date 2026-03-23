import 'dart:async';
import 'dart:ui' as ui;
import 'package:employee_checkpoint/core/config/enviroment.dart';
import 'package:employee_checkpoint/core/theme/app_theme.dart';
import 'package:employee_checkpoint/features/visitors/providers/document_provider.dart';
import 'package:employee_checkpoint/features/visitors/providers/employee_provider.dart';
import 'package:employee_checkpoint/features/visitors/providers/nda_provider.dart';
import 'package:employee_checkpoint/features/visitors/providers/visit_type_provider.dart';
import 'package:employee_checkpoint/package/button.dart';
import 'package:employee_checkpoint/shared/models/country.dart';
import 'package:employee_checkpoint/shared/models/visitor_model.dart';
import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';
import 'package:go_router/go_router.dart';
import 'package:employee_checkpoint/features/visitors/providers/visitor_provider.dart';
import 'package:employee_checkpoint/package/inputs.dart';
import 'package:employee_checkpoint/package/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_down_button/pull_down_button.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:employee_checkpoint/shared/widgets/language_selector.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class VisitorScreen extends ConsumerStatefulWidget {
  const VisitorScreen({super.key});

  @override
  ConsumerState<VisitorScreen> createState() => _VisitorScreenState();
}

class _VisitorScreenState extends ConsumerState<VisitorScreen> {
  final GlobalKey<SfSignaturePadState> _signKey = GlobalKey();

  final ImagePicker _imagePicker = ImagePicker();
  final FocusNode _focusNode1 = FocusNode();
  final FocusNode _focusNode2 = FocusNode();
  final FocusNode _focusNode3 = FocusNode();
  final FocusNode _focusNode4 = FocusNode();
  bool _agreed = false;
  bool _hasReadNDA = false; // Track if user has read the NDA
  bool _hasNavigated = false; // Track if we've already navigated to QR screen
  int currentStep = 0;
  final List<bool> _stepCompleted = [false, false, false, false];
  Uint8List? _signatureBytes;

  // ID photo variables
  XFile? _frontIdPhoto;
  XFile? _backIdPhoto;

  // PDF tracking variables
  int _currentPage = 0;
  int _totalPages = 0;
  final PageController _pageController = PageController(viewportFraction: 0.8);

  get html => null;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _saveSignature() async {
    final data = await _signKey.currentState?.toImage(pixelRatio: 3.0);
    if (data == null) return;

    final bytes = await data.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return;

    setState(() {
      _signatureBytes = bytes.buffer.asUint8List();
    });
  }

  void _clearSignature() {
    _signKey.currentState?.clear();
    setState(() => _signatureBytes = null);
  }

  @override
  void initState() {
    super.initState();
    // Add listener to PDF controller to track page changes

    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
          _totalPages = _pageController.page!.ceil();
        });
      }
    });
  }

  bool _canProceedToNextStep() {
    switch (currentStep) {
      case 0:
        return visitorForm.valid;
      case 1:
        return _agreed;
      case 2:
        return _frontIdPhoto != null && _backIdPhoto != null;
      case 3:
        return _signatureBytes != null;
      default:
        return false;
    }
  }

  void _markStepAsCompleted(int step) {
    if (step < _stepCompleted.length) {
      setState(() {
        _stepCompleted[step] = true;
      });
    }
  }

  void _goToNextStep() {
    if (_canProceedToNextStep()) {
      if (currentStep == 0) {
        ref.read(ndaProvider.notifier).getNDA();
      }
      _markStepAsCompleted(currentStep);
      if (currentStep < 3) {
        setState(() {
          currentStep++;
          if (currentStep == 1) {
            _hasReadNDA = false;
            _agreed = false;
            _currentPage = 0;
            // Reset to first page
            _pageController.animateToPage(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        });
      } else {
        _handleFormSubmission();
      }
    }
  }

  void _goToPreviousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    }
  }

  void _handleFormSubmission() async {
    if (visitorForm.valid) {
      VisitorModel visitor = VisitorModel.fromJsonCreate(visitorForm.value);

      _saveSignature();

      // await _signatureController.toPngBytes().then((signatureBytes) async {
      // why is the _frontIdPhoto null?

//TODO: THIS DOESNT WORK
      visitor.signatureFile = _signatureBytes;
      visitor.frontIdPhotoFile =
          _frontIdPhoto != null ? await _frontIdPhoto!.readAsBytes() : null;
      visitor.backIdPhotoFile =
          _backIdPhoto != null ? await _backIdPhoto!.readAsBytes() : null;

      ref.read(visitorProvider.notifier).createVisitor(visitor);
    }
  }

  Future<void> _takePhoto(bool isFront) async {
    final l10n = AppLocalizations.of(context);
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (photo != null) {
        setState(() {
          if (isFront) {
            _frontIdPhoto = photo;
          } else {
            _backIdPhoto = photo;
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.get('error_taking_photo')}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var visitor = ref.watch(visitorProvider);
    final l10n = AppLocalizations.of(context);

    return visitor.when(
      data: (data) {
        if (data.success == true && !_hasNavigated) {
          _hasNavigated = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.push('/visitor/qr', extra: data.data!);
          });
          return const SizedBox.shrink();
        } else {
          return Scaffold(
            backgroundColor: Colors.grey[50],
            appBar: AppBar(
              title: Image.network(
                'https://xsnvhpjzdpwgmfhjroii.supabase.co/storage/v1/object/public/images//logo.PNG',
                height: 25,
                color: const Color(0xFF235CF2),
              ),
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
              actions: const [
                LanguageSelector(),
              ],
              bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(5),
                  child: LinearProgressIndicator(
                    value: (currentStep + 1) / 4,
                    backgroundColor: Colors.grey[300],
                    color: AppTheme.primary,
                  )),
            ),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Row(
                children: [
                  if (currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _goToPreviousStep,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: theme.colorScheme.primary),
                        ),
                        child: Text(l10n.get('back')),
                      ),
                    ),
                  if (currentStep > 0) const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _canProceedToNextStep() ? _goToNextStep : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        disabledBackgroundColor: Colors.grey[300],
                        disabledForegroundColor: Colors.grey[600],
                      ),
                      child: Text(currentStep == 3
                          ? l10n.get('complete_registration')
                          : l10n.get('continue')),
                    ),
                  ),
                ],
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ReactiveForm(
                      formGroup: visitorForm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Step Title
                          Text(
                            switch (currentStep) {
                              0 => l10n.get('visitor_information'),
                              1 => l10n.get('non_disclosure_agreement'),
                              2 => l10n.get('verify_id'),
                              3 => l10n.get('digital_signature'),
                              _ => '',
                            },
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            switch (currentStep) {
                              0 => l10n.get('visitor_info_description'),
                              1 => l10n.get('agreement_description'),
                              2 => l10n.get('verify_id_description'),
                              3 => l10n.get('signature_description'),
                              _ => '',
                            },
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Step Content
                          _buildStepContent(),
                        ],
                      ),
                    ),
                  ),
                ),

                // Navigation Buttons
              ],
            ),
          );
        }
      },
      error: (error, stackTrace) {
        return Text('Error: $error');
      },
      loading: () => Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case 0:
        return _buildInformationStep();
      case 1:
        return _buildAgreementStep();
      case 2:
        return _buildIdPhotoStep();
      case 3:
        return _buildSignatureStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildInformationStep() {
    var visitTypes = ref.watch(visitTypeProvider);
    var employees = ref.watch(employeeProvider);
    var countries = ref.watch(countriesProvider);
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwipInput(
          labeltext: l10n.get('full_name'),
          type: InputType.defaultInput,
          formControlName: 'name',
          focus: _focusNode1,
          onSubmitted: (_) {
            FocusScope.of(context).requestFocus(_focusNode2);
          },
          context: context,
        ),
        const SizedBox(height: 20),
        SwipInput(
          labeltext: l10n.get('email_address'),
          type: InputType.email,
          formControlName: 'email',
          focus: _focusNode2,
          onSubmitted: (_) {
            FocusScope.of(context).requestFocus(_focusNode3);
          },
          context: context,
        ),
        const SizedBox(height: 20),
        Column(
          children: [
            SwipPullDown(
                context: context,
                controller: ScrollController(),
                items: DocumentType.values
                    .map((documentType) => PullDownMenuItem(
                        title: l10n.locale == const Locale('es')
                            ? documentType.spanishName
                            : documentType.englishName,
                        onTap: () {
                          FocusManager.instance.primaryFocus?.unfocus();

                          Future.microtask(() {
                            setState(() {
                              visitorForm.control('documentType').value =
                                  l10n.locale == const Locale('es')
                                      ? documentType.spanishName
                                      : documentType.englishName;
                            });
                          });
                        }))
                    .toList(),
                txt: l10n.get('document_type'),
                selectedtxt: visitorForm.control('documentType').value ??
                    l10n.get('select')),
            const SizedBox(height: 20),
          ],
        ),
        SwipInput(
          labeltext: l10n.get('document_id'),
          type: InputType.defaultInput,
          formControlName: 'documentNumber',
          focus: _focusNode4,
          onSubmitted: (_) {
            FocusScope.of(context).unfocus();
          },
          context: context,
        ),
        const SizedBox(height: 20),
        countries.when(
          data: (data) {
            return Column(
              children: [
                _buildSearchableCountrySelector(data, l10n),
                const SizedBox(height: 20),
              ],
            );
          },
          error: (error, _) {
            return Text(
              '${l10n.get('error_loading_visit_types')}: $error',
              style: const TextStyle(color: Colors.red),
            );
          },
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: LoadingButton(
              txt: l10n.get('loading_visit_types'),
            ),
          ),
        ),
        SwipInput(
          labeltext: l10n.get('company_organization'),
          type: InputType.defaultInput,
          formControlName: 'company',
          focus: _focusNode3,
          onSubmitted: (_) {
            FocusScope.of(context).unfocus();
          },
          context: context,
        ),
        const SizedBox(height: 20),
        visitTypes.when(
            data: (data) {
              return Column(
                children: [
                  SwipPullDown(
                      context: context,
                      controller: ScrollController(),
                      items: data
                          .map((purpose) => PullDownMenuItem(
                              title: purpose.name,
                              onTap: () {
                                FocusManager.instance.primaryFocus?.unfocus();

                                Future.microtask(() {
                                  setState(() {
                                    visitorForm.control('visitType').value =
                                        purpose;
                                  });
                                });
                              }))
                          .toList(),
                      txt: l10n.get('purpose_of_visit'),
                      selectedtxt:
                          visitorForm.control('visitType').value != null
                              ? visitorForm.control('visitType').value.name
                              : l10n.get('select')),
                  const SizedBox(height: 20),
                ],
              );
            },
            error: (error, _) {
              return Text(
                '${l10n.get('error_loading_visit_types')}: $error',
                style: const TextStyle(color: Colors.red),
              );
            },
            loading: () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: LoadingButton(txt: l10n.get('loading_visit_types')))),
        employees.when(
          data: (data) {
            return Column(
              children: [
                SwipPullDown(
                  context: context,
                  controller: ScrollController(),
                  items: data
                      .map((employee) => PullDownMenuItem(
                          title: employee!.name,
                          onTap: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Future.microtask(() {
                              setState(() {
                                visitorForm.control('employee').value =
                                    employee;
                              });
                            });
                          }))
                      .toList(),
                  txt: l10n.get('employee_host_visited'),
                  selectedtxt: visitorForm.control('employee').value != null
                      ? visitorForm.control('employee').value.name
                      : l10n.get('select'),
                ),
                const SizedBox(height: 20),
              ],
            );
          },
          error: (error, _) {
            return Text(
              '${l10n.get('error_loading_employees')}: $error',
              style: const TextStyle(color: Colors.red),
            );
          },
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: LoadingButton(
              txt: l10n.get('loading_employees'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgreementStep() {
    var nda = ref.watch(ndaProvider);
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Container(
          width: MediaQuery.sizeOf(context).width,
          height: MediaQuery.sizeOf(context).height * 0.5,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: nda.when(
              data: (nda) {
                if (nda.urls == null || nda.urls!.isEmpty) {
                  return Center(
                    child: Text(l10n.get('no_nda_available')),
                  );
                }
                var data = nda.urls!;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    PageView.builder(
                        itemCount: data.length,
                        scrollDirection: Axis.vertical,
                        controller: _pageController,
                        itemBuilder: (context, index) {
                          return Image.network(
                            '${Enviroment.apiUrl}temp${data[index]}',
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                  child: CircularProgressIndicator());
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                  child: Text('Error cargando imagen'));
                            },
                          );
                        }),
                    SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: TextButton(
                        onPressed: () => _showFullscreenPdf(data),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.7),
                          foregroundColor: Colors.white,
                        ),
                        child: Center(
                          child: Text(
                            l10n.get('tap_to_read'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ),
                    // Page indicator
                    if (_totalPages > 1)
                      Positioned(
                        bottom: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_currentPage + 1} / $_totalPages',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
              error: (error, _) {
                return Text(l10n.get('error_loading_nda'));
              },
              loading: () {
                return LoadingButton(txt: l10n.get('loading_nda'));
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Row(
            children: [
              Checkbox(
                value: _agreed,
                onChanged: _hasReadNDA
                    ? (value) {
                        setState(() {
                          _agreed = value ?? false;
                        });
                      }
                    : null, // Disable if NDA hasn't been read
                activeColor: theme.colorScheme.primary,
              ),
              Expanded(
                child: Text(
                  l10n.get('agreement_text'),
                  style: TextStyle(
                    fontSize: 14,
                    color: _hasReadNDA ? Colors.black : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIdPhotoStep() {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        // Information box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange[200]!),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange[700], size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.get('id_verification_required'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.get('id_verification_info'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.orange[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Front ID Photo
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.camera_alt, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    l10n.get('front_of_id'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_frontIdPhoto != null) ...[
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: !kIsWeb
                        ? Image.file(
                            File(_frontIdPhoto!.path),
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            _frontIdPhoto!.path,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _takePhoto(true),
                  icon: Icon(
                      _frontIdPhoto != null ? Icons.refresh : Icons.camera_alt),
                  label: Text(_frontIdPhoto != null
                      ? l10n.get('retake_front_photo')
                      : l10n.get('take_front_photo')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Back ID Photo
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.camera_alt, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    l10n.get('back_of_id'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_backIdPhoto != null) ...[
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: !kIsWeb
                        ? Image.file(
                            File(_backIdPhoto!.path),
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            _backIdPhoto!.path,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _takePhoto(false),
                  icon: Icon(
                      _backIdPhoto != null ? Icons.refresh : Icons.camera_alt),
                  label: Text(_backIdPhoto != null
                      ? l10n.get('retake_back_photo')
                      : l10n.get('take_back_photo')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSignatureStep() {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Container(
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[50],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SfSignaturePad(
              key: _signKey,
              backgroundColor: Colors.white,
              strokeColor: theme.colorScheme.primary,
              maximumStrokeWidth: 5,
              onDrawEnd: () => _saveSignature(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _clearSignature(),
                icon: const Icon(Icons.clear),
                label: Text(l10n.get('clear')),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchableCountrySelector(
      List<Country> countries, AppLocalizations l10n) {
    final selectedCountry = visitorForm.control('country').value;

    return GestureDetector(
      onTap: () => _showCountrySearchDialog(countries, l10n),
      child: Container(
        height: 60,
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(left: 13.0, right: 16.0),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.get('country'),
              style: textTheme.titleLarge!.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(
                selectedCountry != null && selectedCountry.isNotEmpty
                    ? selectedCountry
                    : l10n.get('select'),
                style: textTheme.titleLarge!.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCountrySearchDialog(
      List<Country> countries, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _CountrySearchDialog(
          countries: countries,
          l10n: l10n,
          onCountrySelected: (country) {
            setState(() {
              visitorForm.control('country').value = country.common;
            });
          },
        );
      },
    );
  }

  void _showFullscreenPdf(List<String> data) {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _FullscreenPdfDialog(
          data: data,
          l10n: l10n,
          onMarkAsRead: () {
            setState(() {
              _hasReadNDA = true;
            });
          },
        );
      },
    );
  }
}

class _FullscreenPdfDialog extends StatefulWidget {
  final List<String> data;
  final AppLocalizations l10n;
  final VoidCallback onMarkAsRead;

  const _FullscreenPdfDialog({
    required this.data,
    required this.l10n,
    required this.onMarkAsRead,
  });

  @override
  State<_FullscreenPdfDialog> createState() => _FullscreenPdfDialogState();
}

class _FullscreenPdfDialogState extends State<_FullscreenPdfDialog> {
  late PageController _dialogPageController;
  int _dialogCurrentPage = 0;
  bool isReachedEnd = false;

  @override
  void initState() {
    super.initState();
    _dialogPageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _dialogPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.white,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            widget.l10n.get('non_disclosure_agreement'),
            style: TextStyle(color: theme.colorScheme.primary),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close, color: theme.colorScheme.primary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (_dialogCurrentPage > 0)
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    if (_dialogCurrentPage > 0) {
                      _dialogPageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                )
              else
                const SizedBox(width: 48), // Placeholder to maintain layout
              Text('${_dialogCurrentPage + 1} / ${widget.data.length}'),
              if (_dialogCurrentPage < widget.data.length - 1)
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () {
                    if (_dialogCurrentPage < widget.data.length - 1) {
                      _dialogPageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                )
              else
                const SizedBox(width: 48), // Placeholder to maintain layout
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                scrollDirection: Axis.vertical,
                controller: _dialogPageController,
                itemCount: widget.data.length,
                onPageChanged: (value) {
                  setState(() {
                    _dialogCurrentPage = value;
                    isReachedEnd = value == widget.data.length - 1;
                  });
                },
                itemBuilder: (context, index) {
                  return Image.network(
                    '${Enviroment.apiUrl}temp${widget.data[index]}',
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(child: Text('Error cargando imagen'));
                    },
                  );
                },
              ),
            ),
            // Mark as Done button
            if (isReachedEnd)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onMarkAsRead();
                  },
                  icon: const Icon(Icons.check_circle),
                  label: Text(widget.l10n.get('mark_as_done')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountrySearchDialog extends StatefulWidget {
  final List<dynamic> countries;
  final AppLocalizations l10n;
  final Function(dynamic) onCountrySelected;

  const _CountrySearchDialog({
    required this.countries,
    required this.l10n,
    required this.onCountrySelected,
  });

  @override
  State<_CountrySearchDialog> createState() => _CountrySearchDialogState();
}

class _CountrySearchDialogState extends State<_CountrySearchDialog> {
  late List<dynamic> filteredCountries;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredCountries = widget.countries;
    _searchController.addListener(_filterCountries);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCountries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredCountries = widget.countries.where((country) {
        return country.common.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.l10n.get('country'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Search field
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: widget.l10n.get('search_countries'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 16),

            // Countries list
            Expanded(
              child: filteredCountries.isEmpty
                  ? Center(
                      child: Text(
                        widget.l10n.get('no_countries_found'),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredCountries.length,
                      itemBuilder: (context, index) {
                        final country = filteredCountries[index];
                        return ListTile(
                          title: Text(country.common),
                          onTap: () {
                            widget.onCountrySelected(country);
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
