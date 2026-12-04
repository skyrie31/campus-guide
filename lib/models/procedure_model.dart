class ProcedureModel {
  final String id;
  final String title;
  final String description;
  final List<String> requirements;
  final List<String> steps;
  final String office;
  final String locationId;

  const ProcedureModel({
    required this.id,
    required this.title,
    required this.description,
    required this.requirements,
    required this.steps,
    required this.office,
    required this.locationId,
  });
}