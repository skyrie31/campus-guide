class LocationModel {
  final String id;
  final String name;
  final String building;
  final String room;
  final String description;
  final String officeHours;
  final String contact;
  final String mapPosition;
  final String category;

  const LocationModel({
    required this.id,
    required this.name,
    required this.building,
    required this.room,
    required this.description,
    required this.officeHours,
    required this.contact,
    required this.mapPosition,
    required this.category,
  });
}
