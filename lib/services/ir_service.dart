import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/remote_command.dart';

enum IrTransmissionState { idle, sending, success, failure }

class IrLogEntry {
  final String label;
  final int cmd;
  final String frame;
  final bool ok;
  final DateTime time;
  final String? error;
  const IrLogEntry(this.label, this.cmd, this.frame, this.ok, this.time, [this.error]);
}

/// Talks to the Kotlin IR transmitter over the `walton_tv_ir` channel.
class IrService extends ChangeNotifier {
  static final IrService _i = IrService._();
  factory IrService() => _i;
  IrService._();

  static const _ch = MethodChannel('walton_tv_ir');

  bool _hasEmitter = false;
  IrTransmissionState _state = IrTransmissionState.idle;
  String? _lastLabel;
  String? _lastFrame;
  Timer? _idleTimer;
  final List<IrLogEntry> _logs = [];

  bool get hasIrEmitter => _hasEmitter;
  IrTransmissionState get transmissionState => _state;
  bool get isTransmitting => _state == IrTransmissionState.sending;
  String? get lastSentLabel => _lastLabel;
  String? get lastSentHex => _lastFrame;
  List<IrLogEntry> get logs => List.unmodifiable(_logs);

  Future<bool> checkIrEmitter() async {
    try {
      _hasEmitter = await _ch.invokeMethod<bool>('hasIrEmitter') ?? false;
    } catch (e) {
      debugPrint('IR check failed: $e');
      _hasEmitter = false;
    }
    notifyListeners();
    return _hasEmitter;
  }

  Future<bool> sendCommand(int cmd, {String label = 'Command'}) async {
    if (cmd < 0 || cmd > 0xFF) return false;

    final frame = irFrameHex(cmd);
    _idleTimer?.cancel();
    _state = IrTransmissionState.sending;
    _lastLabel = label;
    _lastFrame = frame;
    notifyListeners();

    var ok = false;
    String? error;
    try {
      ok = await _ch.invokeMethod<bool>('sendCommand', {'command': cmd}) ?? false;
    } on PlatformException catch (e) {
      error = e.message ?? e.code;
    } on MissingPluginException {
      error = 'IR channel not available';
    } catch (e) {
      error = e.toString();
    }

    _state = ok ? IrTransmissionState.success : IrTransmissionState.failure;
    _logs.insert(0, IrLogEntry(label, cmd, frame, ok, DateTime.now(), error));
    if (_logs.length > 30) _logs.removeLast();
    notifyListeners();

    _idleTimer = Timer(const Duration(milliseconds: 260), () {
      _state = IrTransmissionState.idle;
      notifyListeners();
    });
    return ok;
  }

  Future<bool> sendTest() => sendCommand(WaltonCommands.power.cmd, label: 'Test (Power)');

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }

  Future<bool> openUrl(String url) async {
    try {
      return await _ch.invokeMethod<bool>('openUrl', {'url': url}) ?? false;
    } catch (_) {
      return false;
    }
  }
}
