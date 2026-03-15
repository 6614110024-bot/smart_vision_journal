// lib/domain/entities/note.dart
import 'package:equatable/equatable.dart';

class Note extends Equatable {
  final String id;
  final String title;
  final String content;
  final String? imagePath;
  final String? aiSummary;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;

  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.imagePath,
    this.aiSummary,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
  });

  Note copyWith({
    String? id,
    String? title,
    String? content,
    String? imagePath,
    String? aiSummary,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      aiSummary: aiSummary ?? this.aiSummary,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [id, title, content, imagePath, aiSummary, createdAt, updatedAt, tags];
}
