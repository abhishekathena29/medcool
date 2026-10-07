import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:medcool/core/data/readings_repository.dart';
import 'package:medcool/core/models/device_reading.dart';

class ReadingsProvider extends ChangeNotifier {
  ReadingsProvider(this._repository);

  final ReadingsRepository _repository;

  StreamSubscription<DeviceReading?>? _subscription;
  DeviceReading? _latest;
  bool _isLoading = false;
  String? _errorMessage;

  DeviceReading? get latest => _latest;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasData => _latest != null;

  void start() {
    if (_subscription != null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _repository.watchLatestReading().listen(
      (reading) {
        _latest = reading;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
