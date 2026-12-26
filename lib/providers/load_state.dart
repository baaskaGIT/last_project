import 'package:flutter/foundation.dart';

import '../core/shipment_rules.dart';

/// Өгөгдөл уншиж буй дэлгэцийн төлөв. sealed тул switch дээр аль нэгийг нь
/// мартвал компилятор анхааруулна.
sealed class LoadState<T> {
  const LoadState();
}

class Loading<T> extends LoadState<T> {
  const Loading();
}

class LoadFailed<T> extends LoadState<T> {
  const LoadFailed(this.message);

  final String message;
}

class Loaded<T> extends LoadState<T> {
  const Loaded(this.data);

  final T data;
}

/// Нэг [T] өгөгдлийг уншиж, төлөвийг нь мэдэгддэг provider-уудын суурь.
abstract class LoadProvider<T> extends ChangeNotifier {
  LoadState<T> _state = const Loading();
  int _requestId = 0;
  bool _isDisposed = false;

  LoadState<T> get state => _state;

  /// Өгөгдлийг эх сурвалжаас уншина. Удамшсан класс тодорхойлно.
  @protected
  Future<T> fetch();

  /// Өмнө нь уншсан өгөгдөл байвал шинэчлэх хооронд дэлгэцэд үлдээнэ.
  Future<void> load() async {
    final requestId = ++_requestId;
    if (_state is! Loaded<T>) _emit(const Loading());
    LoadState<T> result;
    try {
      result = Loaded(await fetch());
    } catch (e) {
      result = LoadFailed(errorMessage(e));
    }
    // Хооронд нь шинэ хүсэлт гарсан бол хуучин хариуг хаяна.
    if (requestId == _requestId) _emit(result);
  }

  /// Өөрчлөлт хийгээд дахин уншина. Амжилттай бол null, үгүй бол мессеж.
  @protected
  Future<String?> run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      return errorMessage(e);
    }
    await load();
    return null;
  }

  void _emit(LoadState<T> state) {
    // Дэлгэц хаагдсаны дараа ирсэн хариуг мэдэгдэхгүй.
    if (_isDisposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// Дүрмийн алдааг хэвээр нь, бусдыг ерөнхий мессежээр харуулна.
String errorMessage(Object error) {
  if (error is RuleException) return error.message;
  debugPrint('Алдаа: $error');
  return 'Алдаа гарлаа. Дахин оролдоно уу';
}
