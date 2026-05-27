import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import '../models/sample.dart';
import 'channel_decoder_pool.dart';
import 'sample_parser.dart';

class FileStreamService {
  FileStreamService(this._decoders);

  final ChannelDecoderPool _decoders;
  Isolate? _readerIsolate;
  ReceivePort? _readerResponses;
  StreamController<DecodedSample>? _out;
  var _index = 0;

  Stream<DecodedSample> start(Uint8List bytes) {
    _out = StreamController<DecodedSample>();
    _run(bytes);
    return _out!.stream;
  }

  Future<void> _run(Uint8List bytes) async {
    _readerResponses = ReceivePort();
    // Spawn a new isolate for the reader
    _readerIsolate = await Isolate.spawn(_readerMain, [
      _readerResponses!.sendPort,
      bytes,
    ]);

    await for (final batch in _readerResponses!) {
      if (batch == null) {
        break;
      }
      // Process the batch
      for (final row in batch as List) {
        final parts = row as List;
        final hex = [
          parts[1] as String,
          parts[2] as String,
          parts[3] as String,
          parts[4] as String,
        ];
        final values = await _decoders.decodeAll(_index, hex);
        _out!.add(DecodedSample(_index, values));
        _index++;
      }
    }
    await _out!.close();
  }

  void stop() {
    _readerIsolate?.kill(priority: Isolate.immediate);
    _readerResponses?.close();
    _out?.close();
  }
}

void _readerMain(List<dynamic> args) {
  final mainPort = args[0] as SendPort;
  final bytes = args[1] as Uint8List;
  final text = utf8.decode(bytes);
  final batch = <List<String>>[];
  const batchSize = 80;

  // Parse the text into lines
  for (final line in const LineSplitter().convert(text)) {
    if (line.isEmpty) continue;
    for (final s in parseLine(line)) {
      batch.add([
        s.sampleId,
        s.channelHex[0],
        s.channelHex[1],
        s.channelHex[2],
        s.channelHex[3],
      ]);
      if (batch.length >= batchSize) {
        // Send the batch to the main isolate
        mainPort.send(List<List<String>>.from(batch));
        batch.clear();
      }
    }
  }
  if (batch.isNotEmpty) {
    mainPort.send(List<List<String>>.from(batch));
  }
  // Send the final batch to the main isolate
  mainPort.send(null);
}
