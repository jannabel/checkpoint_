import 'dart:convert';
import 'dart:ui';

import 'package:employee_checkpoint/core/providers/language_provider.dart';
import 'package:employee_checkpoint/shared/models/country.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart' show rootBundle;

enum DocumentType {
  passport,
  idCard,
  driverLicense,
  other;

  // Add more document types as needed

  String get englishName {
    switch (this) {
      case DocumentType.passport:
        return 'Passport';
      case DocumentType.idCard:
        return 'ID Card';
      case DocumentType.driverLicense:
        return 'Driver License';
      case DocumentType.other:
        return 'Other';
    }
  }

  String get spanishName {
    switch (this) {
      case DocumentType.passport:
        return 'Pasaporte';
      case DocumentType.idCard:
        return 'Documento de Identidad';
      case DocumentType.driverLicense:
        return 'Licencia de Conducir';
      case DocumentType.other:
        return 'Otro';
    }
  }
}

final documentProvider = StateProvider<List<String>>((ref) {
  //validate the language selection
  if (ref.watch(languageProvider) == const Locale('en')) {
    return DocumentType.values.map((e) => e.englishName).toList();
  } else {
    return DocumentType.values.map((e) => e.spanishName).toList();
  }
});

final countriesProvider =
    StateNotifierProvider<CountryNotifier, AsyncValue<List<Country>>>((ref) {
  return CountryNotifier();
});

class CountryNotifier extends StateNotifier<AsyncValue<List<Country>>> {
  CountryNotifier() : super(const AsyncValue.loading()) {
    loadCountries();
  }

  Future<void> loadCountries() async {
    final countries = await parseCountries('assets/countries.json');
    state = AsyncValue.data(countries);
  }

  Future<List<Country>> parseCountries(String jsonStr) async {
    final String jsonString =
        await rootBundle.loadString('assets/countries.json');
    final List<dynamic> jsonList = jsonDecode(jsonString);

    jsonList.sort((a, b) {
      final nameA = a['common'].toString().toLowerCase();
      final nameB = b['common'].toString().toLowerCase();
      return nameA.compareTo(nameB);
    });

    return jsonList.map((e) => Country.fromJson(e)).toList();
  }
}
