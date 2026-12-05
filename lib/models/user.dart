class User {
  final int id;
  final String email;
  final String login;
  final String displayName;
  final String? phone;
  final String? imageUrl;
  final String? location;
  final int wallet;
  final int correctionPoints;
  final String? campus;
  final String? poolYear;
  final List<CursusUser> cursusUsers;
  final List<ProjectUser> projectsUsers;

  const User({
    required this.id,
    required this.login,
    required this.displayName,
    required this.email,
    this.phone,
    this.imageUrl,
    this.location,
    required this.wallet,
    required this.correctionPoints,
    this.campus,
    this.poolYear,
    required this.cursusUsers,
    required this.projectsUsers,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as Map<String, dynamic>?;
    final versions = image?['versions'] as Map<String, dynamic>?;
    final campuses = (json['campus'] as List?) ?? const [];
    final phone = json['phone'] as String?;

    return User(
      id: json['id'] as int,
      login: json['login'] as String,
      displayName:
          (json['usual_full_name'] ?? json['displayname'] ?? json['login'])
              as String,
      email: (json['email'] as String?) ?? '',
      // The API returns "hidden" when the user chose not to share it.
      phone: (phone == null || phone == 'hidden') ? null : phone,
      imageUrl: (versions?['large'] ?? image?['link']) as String?,
      location: json['location'] as String?,
      wallet: (json['wallet'] as int?) ?? 0,
      correctionPoints: (json['correction_point'] as int?) ?? 0,
      campus: campuses.isNotEmpty ? campuses.first['name'] as String? : null,
      poolYear: json['pool_year'] as String?,
      cursusUsers: ((json['cursus_users'] as List?) ?? const [])
          .map((e) => CursusUser.fromJson(e as Map<String, dynamic>))
          .toList(),
      projectsUsers: ((json['projects_users'] as List?) ?? const [])
          .map((e) => ProjectUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CursusUser {
  final int cursusId;
  final double level;
  final String? grade;
  final List<Skill> skills;

  const CursusUser({
    required this.cursusId,
    required this.level,
    this.grade,
    required this.skills,
  });

  factory CursusUser.fromJson(Map<String, dynamic> json) {
    final cursus = json['cursus'] as Map<String, dynamic>;
    final skills =
        ((json['skills'] as List?) ?? const [])
            .map((e) => Skill.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.level.compareTo(a.level));
    return CursusUser(
      cursusId: cursus['id'] as int,
      level: (json['level'] as num?)?.toDouble() ?? 0,
      grade: json['grade'] as String?,
      skills: skills,
    );
  }
}

class Skill {
  final int id;
  final String name;
  final double level;

  const Skill({required this.id, required this.name, required this.level});

  /// Progress toward the next level, 0–100 (e.g. level 8.42 → 42%).
  int get percent => ((level - level.floor()) * 100).round();

  factory Skill.fromJson(Map<String, dynamic> json) => Skill(
    id: json['id'] as int,
    name: json['name'] as String,
    level: (json['level'] as num).toDouble(),
  );
}

enum ProjectStatus { validated, failed, inProgress }

class ProjectUser {
  final String name;
  final String slug;
  final int? finalMark;
  final String status;
  final bool? validated;
  final DateTime? markedAt;

  const ProjectUser({
    required this.name,
    required this.slug,
    this.finalMark,
    required this.status,
    this.validated,
    this.markedAt,
  });

  bool get isFinished => status == 'finished';

  ProjectStatus get result {
    if (!isFinished) return ProjectStatus.inProgress;
    return validated == true ? ProjectStatus.validated : ProjectStatus.failed;
  }

  factory ProjectUser.fromJson(Map<String, dynamic> json) {
    final project = json['project'] as Map<String, dynamic>;
    final markedAt = json['marked_at'] as String?;
    return ProjectUser(
      name: project['name'] as String,
      slug: project['slug'] as String,
      finalMark: json['final_mark'] as int?,
      status: json['status'] as String,
      validated: json['validated?'] as bool?,
      markedAt: markedAt != null ? DateTime.tryParse(markedAt) : null,
    );
  }
}
