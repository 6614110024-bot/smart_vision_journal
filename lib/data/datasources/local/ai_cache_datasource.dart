// lib/data/datasources/local/ai_cache_datasource.dart
import 'package:hive/hive.dart';

abstract class AiCacheDataSource {
  String? getCachedSummary(String textKey);
  Future<void> cacheSummary(String textKey, String summary);
}

class AiCacheDataSourceImpl implements AiCacheDataSource {
  final Box<String> _box;

  AiCacheDataSourceImpl(this._box);

  // Use a hash of the text as cache key to keep keys short
  String _hashKey(String text) =>
      text.hashCode.toRadixString(16).padLeft(8, '0');

  @override
  String? getCachedSummary(String textKey) => _box.get(_hashKey(textKey));

  @override
  Future<void> cacheSummary(String textKey, String summary) async =>
      _box.put(_hashKey(textKey), summary);
}
