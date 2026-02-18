
class AppUser {
  final int idDb;
  final String idUser;       
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final double? balance;    
  final DateTime createdAt;
  final DateTime? updatedAt;

  const AppUser({
    required this.idDb,
    required this.idUser,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.balance,
    required this.createdAt,
    this.updatedAt,
  });


  Map<String, dynamic> toJson() {
    return {
      'id': idDb,
      'id_user': idUser,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'balance': balance,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      idDb: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      idUser: json['id_user'] as String,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
      balance: (json['balance'] != null)
          ? (json['balance'] as num).toDouble()
          : null,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }
  
  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    double? balance,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppUser(
      idDb: idDb,
      idUser: idUser,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
