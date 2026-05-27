class ParsedSample {
  ParsedSample(this.sampleId, this.channelHex);

  final String sampleId;
  final List<String> channelHex;
}

class DecodedSample {
  DecodedSample(this.index, this.values);

  final int index;
  final List<double> values;
}

class ChannelDisplayState {
  ChannelDisplayState(this.values);

  final List<double> values;
}
