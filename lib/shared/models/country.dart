class Country {
  final String common;
  final String official;

  Country({
    required this.common,
    required this.official,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final name = json['name'];

    return Country(
      common: name['common'] ?? '',
      official: name['official'] ?? '',
    );
  }
}
