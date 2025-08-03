import 'dart:convert';

class University {
  final int id;
  final String name;
  final List<Specialization> specializations;
  University({
    required this.id,
    required this.name,
    this.specializations = const [],
  });
  // Add a factory for the guests API (specializations as List<String>)
  factory University.fromGuestApi(Map<String, dynamic> map) => University(
    id: map['id'],
    name: map['name'] ?? '',
    specializations:
        (map['specializations'] as List<dynamic>?)
            ?.map((e) => Specialization(id: 0, name: e.toString()))
            .toList() ??
        [],
  );
  factory University.fromMap(Map<String, dynamic> map) => University(
    id: map['id'],
    name: map['name'],
    specializations:
        (map['specializations'] as List<dynamic>?)
            ?.map((e) => Specialization.fromMap(e))
            .toList() ??
        [],
  );
}

class Specialization {
  final int id;
  final String name;
  Specialization({required this.id, required this.name});
  factory Specialization.fromMap(Map<String, dynamic> map) =>
      Specialization(id: map['id'], name: map['name']);
}

class Degree {
  int id;
  String name;
  Degree({required this.id, required this.name});
  factory Degree.fromMap(Map<String, dynamic> map) =>
      Degree(id: map['id'], name: map['name']);
}

class Author {
  final int id;
  final String name;
  Author({required this.id, required this.name});
  factory Author.fromMap(Map<String, dynamic> map) =>
      Author(id: map['id'], name: map['name']);
}

class Thesis {
  final int id;
  final String title;
  final String year;
  final String pdfPath;
  final University university;
  final Specialization specialization;
  final Degree degree;
  final Author author;
  final bool isSaved;

  Thesis({
    required this.id,
    required this.title,
    required this.year,
    required this.pdfPath,
    required this.university,
    required this.specialization,
    required this.degree,
    required this.author,
    this.isSaved = false,
  });

  Thesis copyWith({bool? isSaved}) {
    return Thesis(
      id: id,
      title: title,
      year: year,
      pdfPath: pdfPath,
      university: university,
      specialization: specialization,
      degree: degree,
      author: author,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  factory Thesis.fromMap(Map<String, dynamic> map) {
    try {
      // If the map has nested objects, use the standard mapping
      if (map['university'] is Map ||
          map['specialization'] is Map ||
          map['degree'] is Map ||
          map['author'] is Map) {
        final thesis = Thesis(
          id: map['id'] ?? 0,
          title: map['title'] ?? '',
          year: map['year'] ?? '',
          pdfPath: map['pdf_path'] ?? '',
          university: University.fromMap(map['university'] ?? {}),
          specialization: Specialization.fromMap(map['specialization'] ?? {}),
          degree: Degree.fromMap(map['degree'] ?? {}),
          author: Author.fromMap(map['author'] ?? {}),
          isSaved: map['isSaved'] ?? false,
        );
        print(
          'Thesis.fromMap success (nested): id=${thesis.id}, title=${thesis.title}',
        );
        return thesis;
      } else {
        // Fallback: flat map (old/simple API)
        final thesis = Thesis(
          id: map['id'] ?? 0,
          title: map['title'] ?? '',
          year: map['year']?.toString() ?? '',
          pdfPath: map['pdf_path'] ?? '',
          university: University(
            id: 0,
            name: map['university']?.toString() ?? '',
          ),
          specialization: Specialization(
            id: 0,
            name: map['specialization']?.toString() ?? '',
          ),
          degree: Degree(id: 0, name: map['degree']?.toString() ?? ''),
          author: Author(
            id: 0,
            name:
                map['person_name']?.toString() ??
                map['author']?.toString() ??
                '',
          ),
          isSaved: map['isSaved'] ?? false,
        );
        print('Thesis.fromMap success (flat): title=${thesis.title}');
        return thesis;
      }
    } catch (e, stack) {
      print('Thesis.fromMap error: $e');
      print('Map was: $map');
      print(stack);
      rethrow;
    }
  }

  // Serialize Thesis to a Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'pdf_path': pdfPath,
      'university': {'id': university.id, 'name': university.name},
      'specialization': {'id': specialization.id, 'name': specialization.name},
      'degree': {'id': degree.id, 'name': degree.name},
      'author': {'id': author.id, 'name': author.name},
      'isSaved': isSaved,
    };
  }

  // For shared_preferences: encode/decode as JSON string
  static Thesis fromJson(String jsonStr) {
    // Try to decode as JSON, fallback to legacy format if fails
    try {
      final map = Map<String, dynamic>.from(json.decode(jsonStr));
      return Thesis.fromMap(map);
    } catch (e) {
      // Legacy format: pipe-separated string
      final parts = jsonStr.split('|');
      // Defensive: if not enough parts, return a dummy thesis
      if (parts.length < 8) {
        return Thesis(
          id: 0,
          title: '',
          year: '',
          pdfPath: '',
          university: University(id: 0, name: parts.length > 2 ? parts[2] : ''),
          specialization: Specialization(
            id: 0,
            name: parts.length > 6 ? parts[6] : '',
          ),
          degree: Degree(id: 0, name: parts.length > 3 ? parts[3] : ''),
          author: Author(id: 0, name: parts.length > 1 ? parts[1] : ''),
          isSaved: parts.length > 7 ? parts[7] == 'true' : false,
        );
      }
      return Thesis(
        id: 0,
        title: parts[0],
        year: parts[4],
        pdfPath: '',
        university: University(id: 0, name: parts[2]),
        specialization: Specialization(id: 0, name: parts[6]),
        degree: Degree(id: 0, name: parts[3]),
        author: Author(id: 0, name: parts[1]),
        isSaved: parts[7] == 'true',
      );
    }
  }

  String toJson() => json.encode(toMap());
}
