// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Worksheet 9 - Praktik 5 : Model Course dengan field ownerId untuk RLS

class Course {
  final int? id;
  final String? ownerId;
  final String code;
  final String title;
  final int credits;
  final String status;

  const Course({
    this.id,
    this.ownerId,
    required this.code,
    required this.title,
    required this.credits,
    this.status = 'planned',
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int?,
      ownerId: json['owner_id'] as String?,
      code: json['code'] as String,
      title: json['title'] as String,
      credits: json['credits'] as int,
      status: (json['status'] as String?) ?? 'planned',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (ownerId != null) 'owner_id': ownerId,
      'code': code,
      'title': title,
      'credits': credits,
      'status': status,
    };
  }
}
