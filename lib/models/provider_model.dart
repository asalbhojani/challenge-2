class ProviderModel {
  final String id;
  final String name;
  final List<String> serviceCategories;
  final String location;
  final String city;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final int reviewRecency;
  final double onTimeScore;
  final double cancellationRate;
  final double hourlyRate;
  final String specializationLevel;
  final String availabilitySchedule;
  final double riskScore;
  final int capacity;
  final String profileImage;
  final bool isAvailable;
  final int totalJobsCompleted;

  const ProviderModel({
    required this.id,
    required this.name,
    required this.serviceCategories,
    required this.location,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.reviewRecency,
    required this.onTimeScore,
    required this.cancellationRate,
    required this.hourlyRate,
    required this.specializationLevel,
    required this.availabilitySchedule,
    required this.riskScore,
    required this.capacity,
    required this.profileImage,
    required this.isAvailable,
    required this.totalJobsCompleted,
  });
}
