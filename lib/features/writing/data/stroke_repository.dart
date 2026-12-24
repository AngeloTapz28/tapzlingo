import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/stroke.dart';

const _asset = 'assets/content/strokes.json';

/// Strokes by character, in the order they are written.
typedef StrokeBook = Map<String, List<Stroke>>;

/// Decoded here rather than with loadString, which starts a background worker
/// for a file of this size. That takes longer than the decoding itself.
Future<Map<String, dynamic>> _read(AssetBundle bundle) async {
  final data = await bundle.load(_asset);
  return jsonDecode(utf8.decode(Uint8List.sublistView(data)))
      as Map<String, dynamic>;
}

final strokeBookProvider = FutureProvider<StrokeBook>((ref) async {
  final json = await _read(rootBundle);
  return {
    for (final MapEntry(:key, :value)
        in (json['strokes'] as Map<String, dynamic>).entries)
      key: [
        for (final stroke in (value as List).cast<String>())
          Stroke.parse(stroke),
      ],
  };
});

/// The credit that KanjiVG's licence asks for.
Stream<LicenseEntry> strokeLicense(AssetBundle bundle) async* {
  final json = await _read(bundle);
  yield LicenseEntryWithLineBreaks(const [
    'KanjiVG stroke data',
  ], json['credit'] as String);
}
