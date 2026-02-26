import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  static const String defaultAvatarUrl =
      'https://randomuser.me/api/portraits/men/32.jpg';

  final String name;
  final String avatarUrl;
  final int rank;
  final int totalScore;
  final int quizzesTaken;
  final int totalQuizzes;

  const UserModel({
    required this.name,
    required this.avatarUrl,
    this.rank = 1,
    this.totalScore = 0,
    this.quizzesTaken = 0,
    this.totalQuizzes = 5,
  });

  double get progress => totalQuizzes > 0 ? quizzesTaken / totalQuizzes : 0.0;

  String get rankLabel {
    if (totalScore >= 40) return 'Expert';
    if (totalScore >= 25) return 'Advanced';
    if (totalScore >= 10) return 'Intermediate';
    return 'Beginner';
  }

  UserModel copyWith({
    String? name,
    String? avatarUrl,
    int? rank,
    int? totalScore,
    int? quizzesTaken,
    int? totalQuizzes,
  }) {
    return UserModel(
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rank: rank ?? this.rank,
      totalScore: totalScore ?? this.totalScore,
      quizzesTaken: quizzesTaken ?? this.quizzesTaken,
      totalQuizzes: totalQuizzes ?? this.totalQuizzes,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'avatarUrl': avatarUrl,
    'rank': rank,
    'totalScore': totalScore,
    'quizzesTaken': quizzesTaken,
    'totalQuizzes': totalQuizzes,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    name: json['name'] as String,
    avatarUrl: (json['avatarUrl'] as String?) ?? defaultAvatarUrl,
    rank: json['rank'] as int? ?? 1,
    totalScore: json['totalScore'] as int? ?? 0,
    quizzesTaken: json['quizzesTaken'] as int? ?? 0,
    totalQuizzes: json['totalQuizzes'] as int? ?? 5,
  );

  static UserModel get defaultUser => const UserModel(
    name: 'Alex Johnson',
    avatarUrl: defaultAvatarUrl,
    rank: 1,
    totalScore: 0,
    quizzesTaken: 0,
    totalQuizzes: 5,
  );

  @override
  List<Object?> get props => [
    name,
    avatarUrl,
    rank,
    totalScore,
    quizzesTaken,
    totalQuizzes,
  ];
}
