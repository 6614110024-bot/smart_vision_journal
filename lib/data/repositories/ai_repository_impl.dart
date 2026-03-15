// lib/data/repositories/ai_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/local/ai_cache_datasource.dart';
import '../datasources/remote/remote_datasource.dart';

class AiRepositoryImpl implements AiRepository {
  final GeminiRemoteDataSource remoteDataSource;
  final AiCacheDataSource cacheDataSource;

  AiRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheDataSource,
  });

  @override
  Future<Either<Failure, String>> summarizeText(String text) async {
    // Check Hive cache first
    final cached = cacheDataSource.getCachedSummary(text);
    if (cached != null) return Right(cached);

    try {
      final summary = await remoteDataSource.summarizeText(text);
      // Cache the result
      await cacheDataSource.cacheSummary(text, summary);
      return Right(summary);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
