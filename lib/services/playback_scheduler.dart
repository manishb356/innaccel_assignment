import 'dart:async';

import '../models/sample.dart';

class PlaybackScheduler {
  Stream<ChannelDisplayState> run(Stream<DecodedSample> source) async* {
    final t0 = DateTime.now();

    await for (final sample in source) {
      final n = sample.index;
      // Skip non-100th samples
      if (n % 100 != 0) continue;

      // Calculate the target time
      final target = t0.add(Duration(milliseconds: n));
      final wait = target.difference(DateTime.now());
      if (wait > Duration.zero) {
        await Future.delayed(wait);
      }

      yield ChannelDisplayState(List<double>.from(sample.values));
    }
  }
}
