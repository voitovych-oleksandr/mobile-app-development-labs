import 'dart:async';

import 'package:mobile_labs/domain/services/network_service.dart';

class FakeNetworkService implements NetworkService {
  FakeNetworkService({this.online = true});

  bool online;
  int isOnlineCalls = 0;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> isOnline() async {
    isOnlineCalls++;
    return online;
  }

  @override
  Stream<bool> get onlineChanges => _controller.stream;

  void setOnline(bool value) {
    online = value;
    _controller.add(value);
  }

  Future<void> close() => _controller.close();
}
