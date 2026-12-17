class Organizer {
  const Organizer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.neighbourhoodArea,
    required this.specialty,
    required this.bio,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String neighbourhoodArea;
  final String specialty;
  final String bio;

  Organizer copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? neighbourhoodArea,
    String? specialty,
    String? bio,
  }) {
    return Organizer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      neighbourhoodArea: neighbourhoodArea ?? this.neighbourhoodArea,
      specialty: specialty ?? this.specialty,
      bio: bio ?? this.bio,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'neighbourhoodArea': neighbourhoodArea,
        'specialty': specialty,
        'bio': bio,
      };

  factory Organizer.fromJson(Map<String, dynamic> json) => Organizer(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        neighbourhoodArea: json['neighbourhoodArea'] as String,
        specialty: json['specialty'] as String,
        bio: (json['bio'] as String?) ?? '',
      );
}
