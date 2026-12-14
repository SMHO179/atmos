import '../../../../core/constants/app_constants.dart';

class City {
  const City({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.timezone,
    this.country = '',
    this.admin1 = '',
  });

  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String timezone;
  final String country;
  final String admin1;

  static const City mashhad = City(
    id: 124665,
    name: 'مشهد',
    latitude: AppConstants.latitude,
    longitude: AppConstants.longitude,
    timezone: AppConstants.timezone,
    country: 'ایران',
    admin1: 'خراسان رضوی',
  );

  String get subtitle {
    final parts = <String>[
      if (admin1.isNotEmpty) admin1,
      if (country.isNotEmpty) country,
    ];
    return parts.join('، ');
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'timezone': timezone,
    'country': country,
    'admin1': admin1,
  };

  factory City.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('invalid city json');
    final id = _asInt(json['id']);
    final name = _asString(json['name']);
    final latitude = _asDouble(json['latitude']);
    final longitude = _asDouble(json['longitude']);
    final timezone = _asString(json['timezone']);
    if (id == null ||
        name == null ||
        latitude == null ||
        longitude == null ||
        timezone == null) {
      throw const FormatException('incomplete city json');
    }
    return City(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
      country: _asString(json['country']) ?? '',
      admin1: _asString(json['admin1']) ?? '',
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static String? _asString(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
