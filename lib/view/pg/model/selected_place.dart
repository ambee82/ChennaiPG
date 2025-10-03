class SelectedPlace {
  final String placeId;
  final String name;
  final double lat;
  final double lng;
  final String distance;
  final String duration;
  final String? photoUrl;

  SelectedPlace({
    required this.placeId,
    required this.name,
    required this.lat,
    required this.lng,
    required this.distance,
    required this.duration,
    this.photoUrl,
  });

  SelectedPlace copyWith({
    String? distance,
    String? duration,
    String? photoUrl,
  }) =>
      SelectedPlace(
        placeId: placeId,
        name: name,
        lat: lat,
        lng: lng,
        distance: distance ?? this.distance,
        duration: duration ?? this.duration,
        photoUrl: photoUrl ?? this.photoUrl,
      );
}