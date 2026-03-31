class HotelModel {
  final String id;
  final String name;
  final String location;
  final String imageUrl;
  final double rating;
  final int reviews;
  final double pricePerNight;
  final int stars;
  final List<String> amenities;
  final bool isLuxury;

  HotelModel({
    required this.id,
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.reviews,
    required this.pricePerNight,
    required this.stars,
    required this.amenities,
    this.isLuxury = false,
  });
}
