import 'package:fintrackapp/data/local/db.dart';
import 'package:fintrackapp/data/models/saving_model.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SavingsTargetProvider with ChangeNotifier {
  final SupabaseClient supabase = Supabase.instance.client;
  final List<SavingsTarget> _targets = [];

  int get completedTargets {
    return _targets.where((t) => t.isCompleted == true).length;
  }

  double get totalCurrentAmount {
    return _targets.fold(0, (sum, t) => sum + (t.currentAmount ?? 0));
  }

  double get totalTargetAmount {
    return _targets.fold(0, (sum, t) => sum + (t.targetAmount ?? 0));
  }

  List<SavingsTarget> get targets =>
      _targets.where((t) => t.isDeleted == false).toList();

  // ----------------------------------------------------------
  // FETCH LOCAL DATA (filter deleted)
  // ----------------------------------------------------------
  Future<void> fetchTargets() async {
    final data = await LocalDB.getAllSavingtargetFiltered();

    _targets
      ..clear()
      ..addAll(data.map((e) => SavingsTarget.fromLocal(e)));

    notifyListeners();
  }

  // ----------------------------------------------------------
  // ADD
  // ----------------------------------------------------------
  Future<void> addTarget(SavingsTarget t) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await LocalDB.insertSavingsFeature(t.toLocalMap());

    await supabase.from('savings_targets').insert(t.toSupabaseMap(user.id));

    _targets.add(t);
    notifyListeners();
  }

  // ----------------------------------------------------------
  // UPDATE
  // ----------------------------------------------------------
  Future<void> updateTarget(
    String idTargetSavings,
    SavingsTarget updated,
  ) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await LocalDB.updateSavingsFeature(updated.toLocalMap());

    await supabase
        .from('savings_targets')
        .update(updated.toSupabaseMap(user.id))
        .eq('id_target_savings', idTargetSavings);

    final idx = _targets.indexWhere(
      (x) => x.idTargetSavings == idTargetSavings,
    );

    if (idx != -1) {
      _targets[idx] = updated;
      notifyListeners();
    }
  }

  // ----------------------------------------------------------
  // DELETE
  // ----------------------------------------------------------
  Future<void> deleteTarget(String idTargetSavings) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await LocalDB.updateDeleteFlag(idTargetSavings);

    await supabase
        .from('savings_targets')
        .update({'is_deleted': true})
        .eq('id_target_savings', idTargetSavings);

    _targets.removeWhere((t) => t.idTargetSavings == idTargetSavings);
    notifyListeners();
  }

  // ----------------------------------------------------------
  // ADD MONEY
  // ----------------------------------------------------------
  Future<void> addMoneyToTarget(String idTargetSavings, double amount) async {
    final idx = _targets.indexWhere(
      (t) => t.idTargetSavings == idTargetSavings,
    );
    if (idx == -1) return;

    final t = _targets[idx];

    final updated = t.copyWith(
      currentAmount: t.currentAmount + amount,
      isCompleted: t.currentAmount + amount >= t.targetAmount,
    );

    await LocalDB.updateSavingsFeature(updated.toLocalMap());

    await supabase
        .from('savings_targets')
        .update({
          'current_amount': updated.currentAmount,
          'is_completed': updated.isCompleted,
        })
        .eq('id_target_savings', idTargetSavings);

    _targets[idx] = updated;
    notifyListeners();
  }

  // ----------------------------------------------------------
  // SYNC LOCAL → SUPABASE
  // ----------------------------------------------------------
  Future<void> syncLocalToSupabase() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final localItems = await LocalDB.getAllSavingtarget();

    for (var item in localItems) {
      await supabase.from('savings_targets').upsert({
        ...item,
        'user_id': user.id,
        'is_deleted': item['is_deleted'] == 1,
        'is_completed': item['is_completed'] == 1,
      });
    }
  }

  // ----------------------------------------------------------
  // SYNC SUPABASE → LOCAL
  // ----------------------------------------------------------
  Future<void> syncFromSupabaseToLocal() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final rows = await supabase
        .from('savings_targets')
        .select()
        .eq('user_id', user.id);

    for (var row in rows) {
      final normalized = {
        'id_target_savings': row['id_target_savings'],
        'title': row['title'],
        'target_amount': row['target_amount'],
        'current_amount': row['current_amount'],
        'deadline': row['deadline'],
        'created_at': row['created_at'],
        'is_deleted': row['is_deleted'] ? 1 : 0,
        'is_completed': row['is_completed'] ? 1 : 0,
      };

      final exists = await LocalDB.checkIfSavingsExists(
        row['id_target_savings'],
      );

      if (exists) {
        await LocalDB.updateSavingsFeature(normalized);
      } else {
        await LocalDB.insertSavingsFeature(normalized);
      }
    }

    // Jika Supabase menandai data sebagai deleted
    // maka hapus dari tampilan lokal juga
    await LocalDB.removeLocalDeletedSavings();

    await fetchTargets(); // refresh provider
  }
}
