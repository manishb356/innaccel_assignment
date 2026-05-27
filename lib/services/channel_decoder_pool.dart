import 'dart:async';
import 'dart:isolate';

import 'sample_parser.dart';

class ChannelDecoderPool {
  final List<_ChannelDecoder> _decoders = [];

  Future<void> start() async {
    for (var i = 0; i < 4; i++) {
      final d = _ChannelDecoder();
      await d.start();
      _decoders.add(d);
    }
  }

  Future<List<double>> decodeAll(int index, List<String> hex) async {
    // Wait for all four channels to be decoded
    final results = await Future.wait([
      for (var c = 0; c < 4; c++) _decoders[c].decode(index, hex[c]),
    ]);
    return results;
  }

  void dispose() {
    for (final d in _decoders) {
      d.dispose();
    }
    _decoders.clear();
  }
}

class _ChannelDecoder {
  SendPort? _sendPort;
  final _responses = ReceivePort();
  final _pending = <int, Completer<double>>{};
  var _tag = 0;
  Isolate? _isolate;

  Future<void> start() async {
    final ready = ReceivePort();
    // Spawn a new isolate for each channel decoder
    _isolate = await Isolate.spawn(_decoderEntry, ready.sendPort);
    _sendPort = await ready.first as SendPort;
    // Listen for responses from the isolate
    _responses.listen((msg) {
      final tag = msg[0] as int;
      final value = (msg[1] as num).toDouble();
      _pending.remove(tag)?.complete(value);
    });
  }

  Future<double> decode(int sampleIndex, String hex) async {
    final tag = _tag++;
    final c = Completer<double>();
    _pending[tag] = c;
    // Send the request to the isolate
    _sendPort!.send([tag, hex, _responses.sendPort]);
    return c.future;
  }

  void dispose() {
    _responses.close();
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _sendPort = null;
  }
}

void _decoderEntry(SendPort mainSendPort) {
  final port = ReceivePort();
  mainSendPort.send(port.sendPort);
  // Listen for requests from the main isolate
  port.listen((msg) {
    final tag = msg[0] as int;
    final hex = msg[1] as String;
    final reply = msg[2] as SendPort;
    reply.send([tag, decodeHex(hex)]);
  });
}
