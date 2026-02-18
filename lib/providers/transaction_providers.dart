import 'package:fintrackapp/utils/network_checker.dart';
import 'package:flutter/material.dart';
import 'package:fintrackapp/data/local/db.dart';
import 'package:fintrackapp/data/models/transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class TransactionProvider with ChangeNotifier {
  final supabase = Supabase.instance.client;
  final uuid = const Uuid();

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  // simpan user.id (bigint dari tabel users)
  double get actualNeedsExpense => _transactions
      .where((t) => !t.isIncome && t.needs != 0)
      .fold(0, (sum, t) => sum + t.amount);

  double get actualWantsExpense => _transactions
      .where((t) => !t.isIncome && t.wants != 0)
      .fold(0, (sum, t) => sum + t.amount);

  double get actualSavingsExpense => _transactions
      .where((t) => !t.isIncome && t.savings != 0)
      .fold(0, (sum, t) => sum + t.amount);
  double getTotalExpenseFor(String type) {
    return _transactions
        .where((trx) => trx.isIncome == false && trx.category == type)
        .fold(0.0, (sum, trx) => sum + trx.amount);
  }

  double getTotalIncomeNeeds() {
    return _transactions
        .where((trx) => trx.isIncome == true)
        .fold(0.0, (sum, trx) => sum + (trx.amount * 0.50));
  }

  double getTotalIncomeWants() {
    return _transactions
        .where((trx) => trx.isIncome == true)
        .fold(0.0, (sum, trx) => sum + (trx.amount * 0.30));
  }

  double getTotalIncomeSavings() {
    return _transactions
        .where((trx) => trx.isIncome == true)
        .fold(0.0, (sum, trx) => sum + (trx.amount * 0.20));
  }

  // ---------------------------------------------------------------------------
  // 🔹 Ambil user.id (bigint) dari tabel "users" berdasarkan auth.id
  Future<int?> _getUserDbId() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedId = prefs.getInt('user_id_db');

    // ⛔ kalau offline, langsung pakai cache tanpa query ke Supabase
    if (!await isOnline()) {
      debugPrint('📴 Offline, pakai cached userId: $cachedId');
      return cachedId;
    }

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return cachedId;

      final data =
          await Supabase.instance.client
              .from('users')
              .select('id')
              .eq('id_user', user.id)
              .maybeSingle();

      final id = data?['id'] as int?;
      if (id != null) {
        await prefs.setInt('user_id_db', id);
        debugPrint('☁️ userId diambil dari Supabase: $id');
      }
      return id;
    } catch (e) {
      debugPrint('⚠️ Gagal ambil user ID (mungkin offline): $e');
      return cachedId;
    }
  }

  // ---------------------------------------------------------------------------
  // 🔹 Ambil semua transaksi user (dari lokal dulu)
  // Di TransactionProvider.dart

  // 🔹 Ambil semua transaksi user (dari lokal dulu)
  Future<void> loadLocalTransactions() async {
    final data = await LocalDB.getAll();
    _transactions = data.map(TransactionModel.fromMap).toList();

    debugPrint('✅ [LOAD] Total Transaksi dimuat: ${_transactions.length}');
    for (int i = 0; i < _transactions.length && i < 5; i++) {
      debugPrint(
        '    - [${i + 1}] ID: ${_transactions[i].idTransaction}, Amount: ${_transactions[i].amount}, Needs: ${_transactions[i].needs}, Income: ${_transactions[i].isIncome}',
      );
    }

    debugPrint('   -> Actual Needs Expense: $actualNeedsExpense');
    debugPrint('   -> Actual Wants Expense: $actualWantsExpense');

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 🔹 Tambahkan transaksi baru (offline-first)
  Future<void> addTransaction({required TransactionModel trx}) async {
    int? userId = await _getUserDbId();

    // Kalau benar-benar nggak ada juga, pakai dummy sementara
    userId ??= -1;

    final newTx = TransactionModel(
      idTransaction: uuid.v4(),
      userId: userId,
      amount: trx.amount,
      category: trx.category,
      needs: trx.needs,
      wants: trx.wants,
      savings: trx.savings,
      note: trx.note,
      date: trx.date,
      isIncome: trx.isIncome,
      isDeleted: false,
      createdAt: DateTime.now(),
      isSynced: false,
    );

    await LocalDB.insert(newTx.toMap(isSynced: false));

    _transactions.insert(0, newTx);
    notifyListeners();

    debugPrint(
      '💾 Saved offline transaction: ${newTx.idTransaction} (userId=$userId)',
    );
  }

  // ---------------------------------------------------------------------------
  // 🔹 Sinkronisasi lokal ↔ Supabase
  Future<void> syncTransactions() async {
    final userId = await _getUserDbId();
    if (userId == null) return;

    final db = await LocalDB.database;

    try {
      // Ambil lokal
      final localData = await LocalDB.getAll(includeDeleted: true);

      // Ambil remote
      final remoteData = await supabase
          .from('transactions')
          .select()
          .eq('user_id', userId);

      final remoteMap = {
        for (var item in remoteData) item['id_transaction']: item,
      };

      // 1️⃣ Sinkron dari LOKAL → SUPABASE
      for (var local in localData) {
        final id = local['id_transaction'];
        final remoteItem = remoteMap[id];

        if (remoteItem == null) {
          if (local['is_deleted'] == 1) {
            debugPrint("Skip deleted local item: $id");
            continue;
          }

          // Upload baru
          await supabase.from('transactions').upsert({
            'id_transaction': id,
            'user_id': local['user_id'],
            'amount': local['amount'],
            'category': local['category'],
            'wants': local['wants'],
            'needs': local['needs'],
            'savings': local['savings'],
            'note': local['note'],
            'date': local['date'],
            'is_income': local['is_income'] == 1,
            'is_deleted': local['is_deleted'] == 1,
          });

          await LocalDB.markSynced(id);
          debugPrint('Uploaded: $id');
        } else {
          // Jika sudah ada dan status deleted di server true → hapus lokal
          if (remoteItem['is_deleted'] == true) {
            await db.update(
              'transactions',
              {'is_deleted': 1},
              where: 'id_transaction = ?',
              whereArgs: [id],
            );

            debugPrint("Server deleted → synced local delete: $id");
          }
        }
      }

      // 2️⃣ DOWNLOAD dari Supabase → lokal
      for (var item in remoteData) {
        final id = item['id_transaction'];

        final exists = localData.any((l) => l['id_transaction'] == id);

        if (!exists) {
          await db.insert('transactions', {
            'id_transaction': item['id_transaction'],
            'user_id': item['user_id'],
            'amount': item['amount'],
            'category': item['category'],
            'wants': item['wants'],
            'needs': item['needs'],
            'savings': item['savings'],
            'note': item['note'],
            'date': item['date'],
            'is_income': item['is_income'] ? 1 : 0,
            'is_deleted': item['is_deleted'] ? 1 : 0,
            'is_synced': 1,
          }, conflictAlgorithm: ConflictAlgorithm.replace);

          debugPrint('Downloaded new: $id');
        }
      }

      await loadLocalTransactions();
      notifyListeners();
    } catch (e, st) {
      debugPrint('❌ Sync error: $e');
      debugPrint('$st');
    }
  }

  // ---------------------------------------------------------------------------
  // 🔹 Hitung total
  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;
}
