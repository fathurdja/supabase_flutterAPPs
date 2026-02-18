class SavingsTarget {
  final String idTargetSavings;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime? deadline;
  final DateTime createdAt;
  final bool isDeleted;
  final bool isCompleted;

  SavingsTarget({
    required this.idTargetSavings,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
    required this.createdAt,
    required this.isDeleted,
    required this.isCompleted,
  });

  // ----------------------------------------------------------
  // LOAD dari LOCAL DB (integer boolean)
  // ----------------------------------------------------------
  factory SavingsTarget.fromLocal(Map<String, dynamic> json) {
    return SavingsTarget(
      idTargetSavings: json['id_target_savings'],
      title: json['title'],
      targetAmount: (json['target_amount'] ?? 0).toDouble(),
      currentAmount: (json['current_amount'] ?? 0).toDouble(),
      deadline:
          json['deadline'] == null ? null : DateTime.parse(json['deadline']),
      createdAt: DateTime.parse(json['created_at']),
      isDeleted: json['is_deleted'] == 1,
      isCompleted: json['is_completed'] == 1,
    );
  }

  // ----------------------------------------------------------
  // LOAD dari SUPABASE (boolean asli)
  // ----------------------------------------------------------
  factory SavingsTarget.fromSupabase(Map<String, dynamic> json) {
    return SavingsTarget(
      idTargetSavings: json['id_target_savings'],
      title: json['title'],
      targetAmount: (json['target_amount'] ?? 0).toDouble(),
      currentAmount: (json['current_amount'] ?? 0).toDouble(),
      deadline:
          json['deadline'] == null ? null : DateTime.parse(json['deadline']),
      createdAt: DateTime.parse(json['created_at']),
      isDeleted: json['is_deleted'] ?? false,
      isCompleted: json['is_completed'] ?? false,
    );
  }

  // ----------------------------------------------------------
  // SIMPAN ke SUPABASE
  // ----------------------------------------------------------
  Map<String, dynamic> toSupabaseMap(String userId) => {
    'id_target_savings': idTargetSavings,
    'user_id': userId,
    'title': title,
    'target_amount': targetAmount,
    'current_amount': currentAmount,
    'deadline': deadline?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'is_deleted': isDeleted,
    'is_completed': isCompleted,
  };

  // ----------------------------------------------------------
  // SIMPAN ke LOCAL DB
  // ----------------------------------------------------------
  Map<String, dynamic> toLocalMap() => {
    'id_target_savings': idTargetSavings,
    'title': title,
    'target_amount': targetAmount,
    'current_amount': currentAmount,
    'deadline': deadline?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'is_deleted': isDeleted ? 1 : 0,
    'is_completed': isCompleted ? 1 : 0,
  };

  // ----------------------------------------------------------
  // COPY WITH
  // ----------------------------------------------------------
  SavingsTarget copyWith({
    String? idTargetSavings,
    String? title,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadline,
    bool? isDeleted,
    bool? isCompleted,
  }) => SavingsTarget(
    idTargetSavings: idTargetSavings ?? this.idTargetSavings,
    title: title ?? this.title,
    targetAmount: targetAmount ?? this.targetAmount,
    currentAmount: currentAmount ?? this.currentAmount,
    deadline: deadline ?? this.deadline,
    createdAt: createdAt,
    isDeleted: isDeleted ?? this.isDeleted,
    isCompleted: isCompleted ?? this.isCompleted,
  );
}
