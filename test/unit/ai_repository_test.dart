// test/unit/ai_repository_test.dart
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_vision_journal/core/error/exceptions.dart';
import 'package:smart_vision_journal/core/error/failures.dart';
import 'package:smart_vision_journal/data/datasources/local/ai_cache_datasource.dart';
import 'package:smart_vision_journal/data/datasources/remote/remote_datasource.dart';
import 'package:smart_vision_journal/data/repositories/ai_repository_impl.dart';

class MockGeminiDataSource extends Mock implements GeminiRemoteDataSource {}
class MockAiCacheDataSource extends Mock implements AiCacheDataSource {}

void main() {
  late MockGeminiDataSource mockRemote;
  late MockAiCacheDataSource mockCache;
  late AiRepositoryImpl repository;

  const tText = 'This is some long text to summarize';
  const tSummary = '• Key point 1\n• Key point 2';

  setUp(() {
    mockRemote = MockGeminiDataSource();
    mockCache = MockAiCacheDataSource();
    repository = AiRepositoryImpl(
      remoteDataSource: mockRemote,
      cacheDataSource: mockCache,
    );
  });

  group('summarizeText', () {
    test('returns cached summary when available', () async {
      when(() => mockCache.getCachedSummary(any())).thenReturn(tSummary);

      final result = await repository.summarizeText(tText);

      expect(result, const Right(tSummary));
      verifyNever(() => mockRemote.summarizeText(any()));
    });

    test('calls remote and caches when no cache exists', () async {
      when(() => mockCache.getCachedSummary(any())).thenReturn(null);
      when(() => mockRemote.summarizeText(any()))
          .thenAnswer((_) async => tSummary);
      when(() => mockCache.cacheSummary(any(), any()))
          .thenAnswer((_) async {});

      final result = await repository.summarizeText(tText);

      expect(result, const Right(tSummary));
      verify(() => mockRemote.summarizeText(tText)).called(1);
      verify(() => mockCache.cacheSummary(tText, tSummary)).called(1);
    });

    test('returns ServerFailure on API exception', () async {
      when(() => mockCache.getCachedSummary(any())).thenReturn(null);
      when(() => mockRemote.summarizeText(any()))
          .thenThrow(const ServerException('API error'));

      final result = await repository.summarizeText(tText);

      expect(result.isLeft(), true);
      expect(result, const Left(ServerFailure('API error')));
    });
  });
}
