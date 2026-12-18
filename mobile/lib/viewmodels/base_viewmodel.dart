import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// Gestion commune de l'état de chargement et des erreurs.
abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  @protected
  void setLoading(bool value) {
    _isLoading = value;
    safeNotify();
  }

  @protected
  void setError(String? message) {
    _errorMessage = message;
    safeNotify();
  }

  void clearError() => setError(null);

  /// Exécute une action asynchrone avec indicateur de chargement.
  /// Retourne true si tout s'est bien passé.
  @protected
  Future<bool> runBusy(Future<void> Function() action) async {
    _errorMessage = null;
    setLoading(true);
    try {
      await action();
      return true;
    } catch (e) {
      _errorMessage = AppException.from(e).message;
      return false;
    } finally {
      setLoading(false);
    }
  }

  @protected
  void safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
