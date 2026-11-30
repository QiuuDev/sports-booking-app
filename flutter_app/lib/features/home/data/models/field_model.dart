import 'package:equatable/equatable.dart';

class FieldModel extends Equatable {
  final int id;
  final String name;
  final String address;
  final String sportType;
  final double pricePerHour;
  final String? description;
  final List<String>? facilities;
  final List<String>? images;
  final double rating;
  final int totalReviews;
  final double? latitude;
  final double? longitude;

  const FieldModel({
    required this.id,
    required this.name,
    required this.address,
    required this.sportType,
    required this.pricePerHour,
    this.description,
    this.facilities,
    this.images,
    required this.rating,
    required this.totalReviews,
    this.latitude,
    this.longitude,
  });

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      sportType: json['sport_type'],
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      description: json['description'],
      facilities: json['facilities'] != null
          ? List<String>.from(json['facilities'])
          : null,
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : null,
      rating: (json['rating'] as num).toDouble(),
      totalReviews: json['total_reviews'],
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        sportType,
        pricePerHour,
        description,
        facilities,
        images,
        rating,
        totalReviews,
        latitude,
        longitude,
      ];
}
