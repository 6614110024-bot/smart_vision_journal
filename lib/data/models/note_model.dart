// lib/data/models/note_model.dart
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/note.dart';

part 'note_model.g.dart';

@JsonSerializable()
class NoteModel {
  final String id;
  final String title;
  final String content;
  @JsonKey(name: 'image_path')
  final String? imagePath;
  @JsonKey(name: 'ai_summary')
  final String? aiSummary;
  @JsonKey(name: 'created_at')
  final int createdAt;
  @JsonKey(name: 'updated_at')
  final int updatedAt;
  final String? tags; // stored as comma-separated string in SQLite

  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.imagePath,
    this.aiSummary,
    required this.createdAt,
    required this.updatedAt,
    this.tags,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) =>
      _$NoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$NoteModelToJson(this);

  factory NoteModel.fromEntity(Note note) => NoteModel(
        id: note.id,
        title: note.title,
        content: note.content,
        imagePath: note.imagePath,
        aiSummary: note.aiSummary,
        createdAt: note.createdAt.millisecondsSinceEpoch,
        updatedAt: note.updatedAt.millisecondsSinceEpoch,
        tags: note.tags.join(','),
      );

  Note toEntity() => Note(
        id: id,
        title: title,
        content: content,
        imagePath: imagePath,
        aiSummary: aiSummary,
        createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt),
        tags: tags != null && tags!.isNotEmpty ? tags!.split(',') : [],
      );
}
