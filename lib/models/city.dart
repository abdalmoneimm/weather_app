/// A place the user searched for: name, country and the coordinates we send to
/// the weather API.
class City {
  const City({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: (json['name'] as String?)?.trim() ?? '',
      country: (json['country'] as String?)?.trim() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
    );
  }

  final String name;
  final String country;
  final double latitude;
  final double longitude;

  String get label => country.isEmpty ? name : '$name, $country';

  /// Two cities are the same place when name and coordinates match. Used by the
  /// favourites list and by Riverpod when it caches a city's weather.
  bool matches(City other) {
    return name.toLowerCase() == other.name.toLowerCase() &&
        latitude == other.latitude &&
        longitude == other.longitude;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  bool operator ==(Object other) => other is City && matches(other);

  @override
  int get hashCode => Object.hash(name.toLowerCase(), latitude, longitude);
}
