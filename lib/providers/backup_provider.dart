import 'dart:io';

import 'package:flutter/material.dart';

import '../services/backup_service.dart';

/// State for import / export / backup / restore. Tracks working state and the
/// list of stored backup files. Data providers must be reloaded by the caller
/// after [importProducts] / [restoreBackup] succeed.
class BackupProvider extends ChangeNotifier {
  final BackupService _service = BackupService();

  bool _isWorking = false;
  List<File> _backups = const [];

  bool get isWorking => _isWorking;
  List<File> get backups => _backups;

  Future<void> loadBackups() async {
    try {
      _backups = await _service.listBackups();
    } catch (_) {
      _backups = const [];
    }
    notifyListeners();
  }

  /// Returns the created file path, or null on failure.
  Future<String?> exportProducts() => _guard(_service.exportProducts);

  /// Returns the created file path, or null on failure.
  Future<String?> createBackup() => _guard(_service.createBackup);

  /// Returns the number of imported products, or null on failure.
  Future<int?> importProducts(File file, {required bool replace}) =>
      _guard(() => _service.importProducts(file, replace: replace));

  /// Returns true on success.
  Future<bool> restoreBackup(File file) async {
    _isWorking = true;
    notifyListeners();
    try {
      await _service.restoreBackup(file);
      await loadBackups();
      return true;
    } catch (_) {
      return false;
    } finally {
      _isWorking = false;
      notifyListeners();
    }
  }

  Future<bool> deleteBackup(File file) async {
    try {
      await _service.deleteBackup(file);
      await loadBackups();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<T?> _guard<T>(Future<T> Function() task) async {
    _isWorking = true;
    notifyListeners();
    try {
      final result = await task();
      await loadBackups();
      return result;
    } catch (_) {
      return null;
    } finally {
      _isWorking = false;
      notifyListeners();
    }
  }
}
