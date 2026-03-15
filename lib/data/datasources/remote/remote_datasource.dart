// lib/data/datasources/remote/gemini_remote_datasource.dart
import 'package:dio/dio.dart';
import '../../../core/error/exceptions.dart';

abstract class GeminiRemoteDataSource {
  Future<String> summarizeText(String text);
}

class GeminiRemoteDataSourceImpl implements GeminiRemoteDataSource {
  final Dio _dio;

  GeminiRemoteDataSourceImpl(this._dio);

  @override
  Future<String> summarizeText(String text) async {
    try {
      final response = await _dio.post(
        '/chat/completions',
        data: {
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful assistant that summarizes text '
                  'concisely in bullet points.',
            },
            {
              'role': 'user',
              'content': 'Summarize the following text:\n\n$text',
            }
          ],
          'max_tokens': 512,
          'temperature': 0.4,
        },
      );

      final content =
          response.data['choices'][0]['message']['content'] as String;
      return content;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Groq API error');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Unexpected error: $e');
    }
  }
}