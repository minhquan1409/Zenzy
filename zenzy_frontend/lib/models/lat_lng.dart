class AppLatLng {
  final double latitude;
  final double longitude;

  const AppLatLng({
    required this.latitude,
    required this.longitude,
  });

  factory AppLatLng.fromJson(Map<String, dynamic> json) {
    return AppLatLng(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };
}