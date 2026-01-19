import 'package:flutter/foundation.dart';
import '../models/routine.dart';

class RoutineProvider extends ChangeNotifier {
  final List<Routine> _routines = [];

  List<Routine> get routines => List.unmodifiable(_routines);

  void addRoutine(Routine r) {
    _routines.add(r);
    notifyListeners();
  }

  /// Insert at specific index (used for undo)
  void insertAt(int index, Routine r) {
    if (index < 0 || index > _routines.length) {
      _routines.add(r);
    } else {
      _routines.insert(index, r);
    }
    notifyListeners();
  }

  /// Remove by id and return removed Routine + its previous index, or null if not found
  Map<String, dynamic>? removeByIdWithIndex(String id) {
    final idx = _routines.indexWhere((r) => r.id == id);
    if (idx == -1) return null;
    final removed = _routines.removeAt(idx);
    notifyListeners();
    return {'routine': removed, 'index': idx};
  }

  void removeById(String id) {
    _routines.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void updateRoutine(Routine updated) {
    final idx = _routines.indexWhere((r) => r.id == updated.id);
    if (idx != -1) {
      _routines[idx] = updated;
      notifyListeners();
    }
  }

  /// Reorder used by ReorderableListView
  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    if (oldIndex < 0 || newIndex < 0 || oldIndex >= _routines.length || newIndex > _routines.length) return;
    final item = _routines.removeAt(oldIndex);
    _routines.insert(newIndex, item);
    notifyListeners();
  }

  /// Move item at [index] one step up (towards start) if possible
  void moveUp(int index) {
    if (index <= 0 || index >= _routines.length) return;
    final item = _routines.removeAt(index);
    _routines.insert(index - 1, item);
    notifyListeners();
  }

  /// Move item at [index] one step down (towards end) if possible
  void moveDown(int index) {
    if (index < 0 || index >= _routines.length - 1) return;
    final item = _routines.removeAt(index);
    _routines.insert(index + 1, item);
    notifyListeners();
  }
}  // AI-ASSISTED : เรื่องการออกแบบโค้ด