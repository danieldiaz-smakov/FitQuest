class Profile {
  final int age;
  final int heightCm;
  final double weightKg;
  final String goal;
  final String experience;

  const Profile({
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
    required this.experience,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        age: json['age'] as int,
        heightCm: json['heightCm'] as int,
        weightKg: (json['weightKg'] as num).toDouble(),
        goal: json['goal'] as String,
        experience: json['experience'] as String,
      );

  Map<String, dynamic> toJson() => {
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'goal': goal,
        'experience': experience,
      };
}
