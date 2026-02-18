class TransactionModel {
  final int? id; // dari bigserial
  final String idTransaction; // dari uuid
  final int userId; // bigint
  final double amount;
  final String category;
  final double? needs;
  final double? wants;
  final double? savings;
  final String? note;
  final DateTime date;
  final bool isIncome;
  final DateTime createdAt;
  final bool isDeleted;
  final bool isSynced;

  TransactionModel({
    this.id,
    required this.idTransaction,
    required this.userId,
    required this.amount,
    this.needs,
    this.wants,
    this.savings,
    required this.category,
    this.note,
    required this.date,
    required this.isIncome,
    required this.createdAt,
    required this.isDeleted,
    required this.isSynced,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    bool _toBool(dynamic value) {
      if (value is bool) return value;
      if (value is int) return value == 1;
      if (value is String) return value == 'true' || value == '1';
      return false;
    }

    DateTime _toDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value;
      if (value is int) {
        // jika tersimpan sebagai timestamp
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.tryParse(value.toString()) ?? DateTime.now();
    }

    return TransactionModel(
      id: map['id'] as int?,
      idTransaction: map['id_transaction'] ?? '',
      userId: map['user_id'] ?? 0,
      amount: double.tryParse(map['amount'].toString()) ?? 0.0,
      category: map['category'] ?? '',
      needs: map['needs'],
      wants: map['wants'],
      savings: map['savings'],
      note: map['note'],
      date: _toDate(map['date']),
      isIncome: _toBool(map['is_income']),
      createdAt: _toDate(map['created_at']),
      isDeleted: _toBool(map['is_deleted']),
      isSynced: _toBool(map['is_synced']),
    );
  }

  Map<String, dynamic> toMap({bool? isSynced, bool? isDeleted}) {
    return {
      'id': id,
      'id_transaction': idTransaction,
      'user_id': userId,
      'amount': amount,
      'category': category,
      'needs': needs,
      'wants':wants,
      'savings': savings,
      'note': note,
      'date': date.toIso8601String(),
      'is_income': isIncome,
      'created_at': createdAt.toIso8601String(),
      'is_deleted': isDeleted ?? this.isDeleted,
      'is_synced': isSynced ?? this.isSynced,
    };
  }
}
