// lib/domain/usecases/recognize_text_usecase.dart
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform, File;
import '../../core/error/failures.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class RecognizeTextUseCase {
  Future<Either<Failure, String>> call(String imagePath) async {
    // Web ไม่รองรับ ML Kit
    if (kIsWeb) {
      return const Left(MLKitFailure('OCR not supported on web platform'));
    }

    // macOS ไม่รองรับ ML Kit
    if (Platform.isMacOS) {
      return const Left(MLKitFailure(
        'Text recognition not available on macOS.\n\n'
        'Workaround: Please type or paste the text directly, or use the AI Summarize feature instead.',
      ));
    }

    // iOS / Android — ใช้ ML Kit จริงๆ
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFile(File(imagePath));
      final recognizedText = await textRecognizer.processImage(inputImage);

      final text = recognizedText.text.trim();
      if (text.isEmpty) {
        return const Left(MLKitFailure('No text found in the image'));
      }

      return Right(text);
    } catch (e) {
      return Left(MLKitFailure('OCR error: $e'));
    } finally {
      await textRecognizer.close();
    }
  }
}
