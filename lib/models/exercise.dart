class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final String type;
  final String description;
  final String technique;
  final String commonMistakes;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.type,
    required this.description,
    required this.technique,
    required this.commonMistakes,
  });

  bool get isWeighted => type == 'Weighted';

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
        id: json['id'] as String,
        name: json['name'] as String,
        muscleGroup: json['muscleGroup'] as String,
        type: json['type'] as String,
        description: json['description'] as String,
        technique: json['technique'] as String,
        commonMistakes: json['commonMistakes'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'muscleGroup': muscleGroup,
        'type': type,
        'description': description,
        'technique': technique,
        'commonMistakes': commonMistakes,
      };
}
