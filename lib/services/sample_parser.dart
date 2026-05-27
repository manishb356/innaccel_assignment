import '../models/sample.dart';

final _timestamp = RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d{3}');
// Parse the line into samples
final _sample = RegExp(
  r'!(.{2})([0-9A-Fa-f]{6})([0-9A-Fa-f]{6})([0-9A-Fa-f]{6})([0-9A-Fa-f]{6})',
);

List<ParsedSample> parseLine(String line) {
  var payload = line;
  // Extract the payload from the timestamp
  if (_timestamp.hasMatch(line)) {
    payload = line.substring(_timestamp.firstMatch(line)!.end);
  }
  final out = <ParsedSample>[];
  for (final m in _sample.allMatches(payload)) {
    out.add(
      ParsedSample(m.group(1)!, [
        m.group(2)!,
        m.group(3)!,
        m.group(4)!,
        m.group(5)!,
      ]),
    );
  }
  return out;
}

double decodeHex(String hex) {
  // Convert the hex string to a double
  return int.parse(hex, radix: 16).toDouble();
}
