class NearByPlace {
  final String name;
  final double distance;
  final double duration;
  final double lat;
  final double lng;

  const NearByPlace({
    required this.name,
    required this.distance,
    required this.duration,
    required this.lat,
    required this.lng,
  });

  NearByPlace copyWith({
    String? name,
    double? distance,
    double? duration,
    double? lat,
    double? lng,
  }) {
    return NearByPlace(
      name: name ?? this.name,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}
