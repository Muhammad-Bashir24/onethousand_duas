import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/errors/app_exception.dart';
import '../models/dua_model.dart';

/// Abstraction for loading raw dua records from a local source.
abstract interface class DuaLocalDataSource {
  Future<List<DuaModel>> loadDuas();
}

/// Loads and parses the dua dataset from a bundled JSON asset.
class AssetDuaLocalDataSource implements DuaLocalDataSource {
  const AssetDuaLocalDataSource({
    required this._assetBundle,
    required this._assetPath,
  });

  final AssetBundle _assetBundle;
  final String _assetPath;

  @override
  Future<List<DuaModel>> loadDuas() async {
    try {
      final rawJson = await _assetBundle.loadString(_assetPath);
      return await compute(_parseDuasJson, rawJson);
    } on AppException {
      rethrow;
    } on FlutterError catch (error) {
      throw DataSourceException(
        'Failed to load dua asset at "$_assetPath".',
        cause: error,
      );
    } catch (error) {
      throw ParsingException(
        'Failed to parse dua dataset at "$_assetPath".',
        cause: error,
      );
    }
  }
}

List<DuaModel> _parseDuasJson(String rawJson) {
  final decoded = jsonDecode(rawJson);
  if (decoded is! List) {
    throw const ParsingException('Dua dataset JSON must be a top-level list.');
  }

  return decoded.map<DuaModel>((item) {
    if (item is! Map<String, dynamic>) {
      throw const ParsingException('Each dua entry must be a JSON object.');
    }
    return DuaModel.fromJson(item);
  }).toList(growable: false);
}
