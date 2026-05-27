import 'package:flutter_test/flutter_test.dart';
import 'package:innaccel_assignment/services/sample_parser.dart';

void main() {
  test('parses first sample on line 2', () {
    const chunk = '!""01487A0245FE004EB9022AC6!"#01486F02465F004EC1022A5A';
    final samples = parseLine('2018-09-18 10:17:02.246$chunk');
    expect(samples.length, 2);
    expect(samples[0].sampleId, '""');
    expect(samples[0].channelHex, ['01487A', '0245FE', '004EB9', '022AC6']);
    expect(decodeHex(samples[0].channelHex[0]), 84090.0);
  });

  test('empty line with only timestamp', () {
    expect(parseLine('2018-09-18 10:17:01.578+02A2'), isEmpty);
  });

  test('last sample on line 2', () {
    const line =
        '2018-09-18 10:17:02.246!""01487A0245FE004EB9022AC6!"<014837024518004EF1022C49';
    final samples = parseLine(line);
    expect(samples.last.sampleId, '"<');
    expect(samples.last.channelHex[3], '022C49');
  });
}
