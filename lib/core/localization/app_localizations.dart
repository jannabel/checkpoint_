import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // App
      'app_title': 'Employee Checkpoint',
      'scan_qr_code': 'Scan QR Code',
      'employees': 'Employees',
      'login': 'Login',
      'logout': 'Logout',
      'settings': 'Settings',
      'language': 'Language',
      'english': 'English',
      'spanish': 'Spanish',
      'home': 'Home',
      'scan_pass': 'Scan your pass',
      'language_info':
          'The selected language will be applied throughout the app. Changes take effect immediately.',

      // Login
      'employee_code': 'Employee Code',
      'enter_employee_code': 'Enter your employee code (e.g., EMP-0001)',
      'invalid_employee_code': 'Invalid employee code',
      'invalid_employee_code_format':
          'Invalid employee code format (e.g., EMP-0001)',
      'please_enter_employee_code': 'Please enter your employee code',

      // Scan Messages
      'verifying': 'Verifying...',
      'welcome': 'Welcome!',
      'welcome_back': 'Welcome back!',
      'goodbye': 'Goodbye!',
      'break_time': 'Break time!',
      'working_again': 'Working again!',

      // Scan Subtitles
      'you_have_checked_in': 'You have checked in',
      'you_have_checked_out': 'You have checked out',
      'enjoy_your_break': 'Enjoy your break',
      'you_have_resumed_work': 'You have resumed work',

      // Actions
      'scan_another': 'Scan Another',
      'try_again': 'Try Again',
      'take_break': 'Lunch',
      'check_out': 'Clock Out',
      'choose_action': 'Choose Action',
      'would_you_like_break_or_checkout':
          'Would you like to take a break or clock out?',

      // Employee
      'employee': 'Employee',
      'employee_list': 'Employee List',
      'employee_details': 'Employee Details',
      'employee_code_label': 'Employee Code',
      'full_name': 'Full Name',
      'position': 'Position',
      'department': 'Department',
      'status': 'Status',
      'last_punch': 'Last Punch',
      'current_status': 'Current Status',
      'admin': 'Admin',
      'recent_activity': 'Recent Activity',
      'no_recent_activity': 'No recent activity',
      'not_started': 'Not Started',
      'not_started_message': 'You haven\'t started your workday yet',
      'last_punch_was': 'Your last punch was on',
      'started_at': 'Started at',
      'last_punch_at': 'Last punch at',
      'unknown': 'Unknown',
      'no_activity_yet': 'No activity yet',

      // Status
      'checked_in': 'Checked In',
      'checked_out': 'Clocked Out',
      'on_break': 'On Lunch',
      'working': 'Working',
      'must_read_nda_first': 'You must read the NDA first to continue',

      // Break Screen
      'break_screen_title': 'Employee Status',
      'search_employees': 'Search employees...',
      'search_countries': 'Search countries...',
      'no_countries_found': 'No countries found',
      'no_employees_found': 'No employees found',
      'all_employees': 'All Employees',
      'active_employees': 'Active Employees',
      'on_break_employees': 'On Lunch',
      'checked_out_employees': 'Clocked Out',

      // Visitors
      'visitor_registration': 'Visitor Registration',
      'visitor_information': 'Visitor Information',
      'non_disclosure_agreement': 'Non-Disclosure Agreement',
      'verify_id': 'Verify ID',
      'digital_signature': 'Digital Signature',
      'information': 'Info',
      'agreement': 'NDA',
      'signature': 'Signature',

      // Visitor Form Fields
      'email_address': 'Email Address',
      'company_organization': 'Company/Organization',
      'purpose_of_visit': 'Purpose of Visit',
      'employee_host_visited': 'Employee/Host being visited',
      'select': 'Select',
      'document_type': 'Document Type',
      'country': 'Country of Origin',
      'document_id': 'Identification Number',

      // Visitor Step Descriptions
      'visitor_info_description':
          'Please provide your details to complete the registration.',
      'agreement_description':
          'Please read and accept the terms and conditions.',
      'verify_id_description':
          'Please take photos of your ID for verification.',
      'signature_description':
          'Please sign below to complete your registration.',

      // Visitor Navigation
      'back': 'Back',
      'continue': 'Continue',
      'complete_registration': 'Finish',

      // Visitor ID Verification
      'id_verification_required': 'ID Verification Required',
      'id_verification_info':
          'Please take clear photos of both the front and back of your government-issued ID for security verification.',
      'front_of_id': 'Front of ID',
      'back_of_id': 'Back of ID',
      'take_front_photo': 'Take Front Photo',
      'take_back_photo': 'Take Back Photo',
      'retake_front_photo': 'Retake Front Photo',
      'retake_back_photo': 'Retake Back Photo',

      // Visitor Agreement
      'agreement_text':
          'I have read and agree to the terms and conditions outlined in the Non-Disclosure Agreement above.',

      // Visitor Signature
      'clear': 'Clear',
      'signature_info':
          'Please sign in the box above to complete your registration.',

      // Visitor QR
      'registration_completed': 'REGISTRATION COMPLETED',
      'scan_qr_checkin': 'Scan this QR code to print your label',

      // Form Validation Messages
      'field_required': 'This field is required',
      'invalid_email': 'Please enter a valid email address',
      'invalid_number': 'This field must be a number',
      'min_value_error': 'This field must be greater than 0',

      // Loading States
      'loading_visit_types': 'Loading reasons for visit',
      'loading_employees': 'Loading Employees',
      'loading_nda': 'Loading NDA',

      // Error Messages
      'error_loading_visit_types': 'Error loading visit types',
      'error_loading_employees': 'Error loading employees',
      'error_loading_nda': 'An error has occurred',
      'error_taking_photo': 'Error taking photo',
      'error_saving_signature': 'Error saving signature',

      // Errors
      'error': 'Error',
      'employee_not_found': 'Employee not found',
      'network_error': 'Network error',
      'unknown_error': 'Unknown error occurred',

      // Time
      'today': 'Today',
      'yesterday': 'Yesterday',
      'this_week': 'This Week',
      'last_week': 'Last Week',
      'this_month': 'This Month',
      'last_month': 'Last Month',

      // QR Code
      'qr_code': 'QR Code',
      'boarding_pass': 'Boarding Pass',
      'add_to_google_wallet': 'Add to Google Wallet',
      'could_not_open_google_wallet': 'Could not open Google Wallet',
      'error_generating_pass': 'Error generating pass',

      // Employee Action Screen
      'what_do_you_want_to_do': 'What do you want to do?',
      'slide_to_take_a_break': 'LUNCH',
      'slide_to_checkout': 'CLOCK OUT',

      // Common
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'save': 'Save',
      'delete': 'Delete',
      'edit': 'Edit',
      'add': 'Add',
      'remove': 'Remove',
      'close': 'Close',
      'next': 'Next',
      'previous': 'Previous',
      'done': 'Done',
      'loading': 'Loading...',
      'no_data': 'No data available',
      'change': 'Change',
      'mark_as_done': 'I’ve Read the Document',
      'tap_to_read': 'Tap to read the document \n in full screen',

      // Onboarding
      'skip': 'Skip',
      'get_started': 'Get Started',
      'complete_registration_steps':
          'Complete your visitor registration in just a few simple steps',
      'smooth_checkin_experience':
          'We\'ll guide you through the process to ensure a smooth check-in experience.',
      'personal_information': 'Personal Information',
      'tell_us_about_yourself': 'Tell us about yourself',
      'provide_details':
          'Provide your name, email, and company details to create your visitor profile.',
      'security_agreement': 'Security Agreement',
      'review_and_accept': 'Review and accept terms',
      'read_nda_terms':
          'Read through our non-disclosure agreement and accept the terms to proceed.',
      'id_verification': 'ID Verification',
      'verify_your_identity': 'Verify your identity',
      'take_id_photos':
          'Take photos of your government-issued ID for security verification.',
    },
    'es': {
      // App
      'app_title': 'Punto de Control de Empleados',
      'scan_qr_code': 'Escanear Código QR',
      'scan_pass': 'Escanea tu pase de acceso',
      'employees': 'Empleados',
      'login': 'Iniciar Sesión',
      'logout': 'Cerrar Sesión',
      'settings': 'Configuración',
      'language': 'Idioma',
      'english': 'Inglés',
      'spanish': 'Español',
      'home': 'Inicio',
      'language_info':
          'El idioma seleccionado se aplicará en toda la aplicación. Los cambios surten efecto inmediatamente.',

      // Login
      'employee_code': 'Código de Empleado',
      'enter_employee_code': 'Ingresa tu código de empleado (ej., EMP-0001)',
      'invalid_employee_code': 'Código de empleado inválido',
      'invalid_employee_code_format':
          'Formato de código de empleado inválido (ej., EMP-0001)',
      'please_enter_employee_code': 'Por favor ingresa tu código de empleado',

      // Scan Messages
      'verifying': 'Verificando...',
      'welcome': '¡Bienvenido!',
      'welcome_back': '¡Bienvenido de vuelta!',
      'goodbye': '¡Adiós!',
      'break_time': '¡Hora de Almorzar!',
      'working_again': '¡Trabajando de nuevo!',

      // Scan Subtitles
      'you_have_checked_in': 'Has registrado entrada',
      'you_have_checked_out': 'Has registrado salida',
      'enjoy_your_break': 'Disfruta tu almuerzo',
      'you_have_resumed_work': 'Has reanudado el trabajo',

      // Actions
      'scan_another': 'Escanear Otro',
      'try_again': 'Intentar de Nuevo',
      'take_break': 'Almuerzo',
      'check_out': 'Salida',
      'choose_action': 'Elegir Acción',
      'would_you_like_break_or_checkout':
          '¿Te gustaría almorzar o registrar salida?',

      // Employee
      'employee': 'Empleado',
      'employee_list': 'Lista de Empleados',
      'employee_details': 'Detalles del Empleado',
      'employee_code_label': 'Código de Empleado',
      'full_name': 'Nombre Completo',
      'position': 'Cargo',
      'department': 'Departamento',
      'status': 'Estado',
      'last_punch': 'Último Registro',
      'current_status': 'Estado Actual',
      'admin': 'Admin',
      'recent_activity': 'Actividad Reciente',
      'no_recent_activity': 'No hay actividad reciente',
      'not_started': 'No Iniciado',
      'not_started_message': 'Aún no has iniciado tu jornada laboral',
      'last_punch_was': 'Tu último registro fue el',
      'started_at': 'Inició a las',
      'last_punch_at': 'Último registro a las',
      'unknown': 'Desconocido',
      'no_activity_yet': 'Aún no hay actividad',

      // Status
      'checked_in': 'Entrada',
      'checked_out': 'Salida',
      'on_break': 'En Almuerzo',
      'working': 'Trabajando',

      // Break Screen
      'break_screen_title': 'Estado de Empleados',
      'search_employees': 'Buscar empleados...',
      'search_countries': 'Buscar países...',
      'no_countries_found': 'No se encontraron países',
      'no_employees_found': 'No se encontraron empleados',
      'all_employees': 'Todos los Empleados',
      'active_employees': 'Empleados Activos',
      'on_break_employees': 'En Almuerzo',
      'checked_out_employees': 'Registrados Salida',

      // Visitors
      'visitor_registration': 'Registro de Visitantes',
      'visitor_information': 'Información del Visitante',
      'non_disclosure_agreement': 'Acuerdo de Confidencialidad',
      'verify_id': 'Validar ID',
      'digital_signature': 'Firma Digital',
      'information': 'Info',
      'agreement': 'NDA',
      'signature': 'Firma',

      // Visitor Form Fields
      'email_address': 'Dirección de Correo',
      'company_organization': 'Empresa/Organización',
      'purpose_of_visit': 'Propósito de la Visita',
      'employee_host_visited': 'Empleado/Anfitrión a visitar',
      'select': 'Seleccionar',
      'document_type': 'Tipo de Documento',
      'country': 'País de Origen',
      'document_id': 'Número de identificación',

      // Visitor Step Descriptions
      'visitor_info_description':
          'Por favor proporciona tus detalles para completar el registro.',
      'agreement_description':
          'Por favor lee y acepta los términos y condiciones.',
      'verify_id_description':
          'Por favor toma fotos de tu identificación para verificación.',
      'signature_description':
          'Por favor firma abajo para completar tu registro.',

      // Visitor Navigation
      'back': 'Atrás',
      'continue': 'Continuar',
      'complete_registration': 'Finalizar',

      // Visitor ID Verification
      'id_verification_required': 'Verificación de ID Requerida',
      'id_verification_info':
          'Por favor toma fotos claras del frente y reverso de tu identificación oficial para verificación de seguridad.',
      'front_of_id': 'Frente de la ID',
      'back_of_id': 'Reverso de la ID',
      'take_front_photo': 'Tomar Foto del Frente',
      'take_back_photo': 'Tomar Foto del Reverso',
      'retake_front_photo': 'Volver a Tomar Foto del Frente',
      'retake_back_photo': 'Volver a Tomar Foto del Reverso',

      // Visitor Agreement
      'agreement_text':
          'He leído y acepto los términos y condiciones establecidos en el Acuerdo de Confidencialidad anterior.',

      // Visitor Signature
      'clear': 'Limpiar',
      'signature_info':
          'Por favor firma en el cuadro de arriba para completar tu registro.',

      // Visitor QR
      'registration_completed': 'REGISTRO COMPLETADO',
      'scan_qr_checkin': 'Escanee este código QR para imprimir su etiqueta',

      // Form Validation Messages
      'field_required': 'Este campo es requerido',
      'invalid_email': 'Por favor ingresa una dirección de correo válida',
      'invalid_number': 'Este campo debe ser un número',
      'min_value_error': 'Este campo debe ser mayor a 0',

      // Loading States
      'loading_visit_types': 'Cargando razones de visita',
      'loading_employees': 'Cargando Empleados',
      'loading_nda': 'Cargando NDA',

      // Error Messages
      'error_loading_visit_types': 'Error al cargar tipos de visita',
      'error_loading_employees': 'Error al cargar empleados',
      'error_loading_nda': 'Ha ocurrido un error',
      'error_taking_photo': 'Error al tomar foto',
      'error_saving_signature': 'Error al guardar firma',

      // Errors
      'error': 'Error',
      'employee_not_found': 'Empleado no encontrado',
      'network_error': 'Error de red',
      'must_read_nda_first': 'Debe leer el NDA primero para continuar',
      'unknown_error': 'Error desconocido',

      // Time
      'today': 'Hoy',
      'yesterday': 'Ayer',
      'this_week': 'Esta Semana',
      'last_week': 'Semana Pasada',
      'this_month': 'Este Mes',
      'last_month': 'Mes Pasado',

      // QR Code
      'qr_code': 'Código QR',
      'boarding_pass': 'Pase de Abordaje',
      'add_to_google_wallet': 'Agregar a Google Wallet',
      'could_not_open_google_wallet': 'No se pudo abrir Google Wallet',
      'error_generating_pass': 'Error al generar el pase',

      // Common
      'cancel': 'Cancelar',
      'confirm': 'Confirmar',
      'save': 'Guardar',
      'delete': 'Eliminar',
      'edit': 'Editar',
      'add': 'Agregar',
      'remove': 'Remover',
      'close': 'Cerrar',
      'next': 'Siguiente',
      'previous': 'Anterior',
      'done': 'Hecho',
      'loading': 'Cargando...',
      'no_data': 'No disponible',
      'change': 'Cambiar',
      'mark_as_done': 'He leído el documento',

      // Onboarding
      'skip': 'Omitir',
      'get_started': 'Comenzar',
      'complete_registration_steps':
          'Completa tu registro de visitante en solo unos pasos simples',
      'smooth_checkin_experience':
          'Te guiaremos a través del proceso para asegurar una experiencia de registro fluida.',
      'personal_information': 'Información Personal',
      'tell_us_about_yourself': 'Cuéntanos sobre ti',
      'provide_details':
          'Proporciona tu nombre, correo electrónico y detalles de la empresa para crear tu perfil de visitante.',
      'security_agreement': 'Acuerdo de Seguridad',
      'review_and_accept': 'Revisa y acepta los términos',
      'read_nda_terms':
          'Lee nuestro acuerdo de confidencialidad y acepta los términos para continuar.',
      'id_verification': 'Verificación de ID',
      'verify_your_identity': 'Verifica tu identidad',
      'take_id_photos':
          'Toma fotos de tu identificación oficial para verificación de seguridad.',

      // Employee Action Screen
      'what_do_you_want_to_do': '¿Qué deseas hacer?',
      'slide_to_take_a_break': 'ALMUERZO',
      'slide_to_checkout': 'SALIDA',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key] ??
        key;
  }

  static const List<Locale> supportedLocales = [
    Locale('en', ''),
    Locale('es', ''),
  ];
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'es'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
