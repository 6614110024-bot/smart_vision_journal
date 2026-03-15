// lib/presentation/pages/note_form/note_form_page.dart
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import 'dart:io' show Platform;
import '../../../core/di/injection.dart';
import '../../../domain/entities/note.dart';
import '../../blocs/note_form/note_form_bloc.dart';

@RoutePage()
class NoteFormPage extends StatefulWidget {
  final Note? note; // null = new note, non-null = edit mode

  const NoteFormPage({super.key, this.note});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _logger = Logger();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  late final TextEditingController _tagsCtrl;
  String? _aiSummary;
  bool _showSummary = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
    _tagsCtrl = TextEditingController(
        text: widget.note?.tags.join(', ') ?? '');
    _aiSummary = widget.note?.aiSummary;
    _showSummary = _aiSummary != null;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NoteFormBloc>(),
      child: BlocConsumer<NoteFormBloc, NoteFormState>(
        listener: (context, state) {
          if (state is NoteFormSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Note saved!')),
            );
            context.router.pop();
          }
          if (state is NoteFormError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
          if (state is NoteFormSummarized) {
            setState(() {
              _aiSummary = state.summary;
              _showSummary = true;
            });
          }
          if (state is NoteFormTextRecognized) {
            _contentCtrl.text = state.text;
          }
        },
        builder: (context, state) {
          final isLoading = state is NoteFormSaving ||
              state is NoteFormSummarizing ||
              state is NoteFormRecognizing;

          return Scaffold(
            appBar: AppBar(
              title:
                  Text(widget.note == null ? 'New Note' : 'Edit Note'),
              actions: [
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.save),
                    onPressed: () => _onSave(context),
                  ),
              ],
            ),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Title field
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Title cannot be empty';
                      }
                      if (v.trim().length < 3) {
                        return 'Title must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Content field
                  TextFormField(
                    controller: _contentCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Content *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.notes),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 6,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Content cannot be empty';
                      }
                      if (v.trim().length < 10) {
                        return 'Content must be at least 10 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Tags field
                  TextFormField(
                    controller: _tagsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tags (comma separated)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.label),
                      hintText: 'e.g. study, lecture, important',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ML Kit button - show notice for macOS
                  if (Platform.isMacOS)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        border: Border.all(color: Colors.orange),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info, color: Colors.orange, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Text recognition is not available on macOS.\nPlease use "Summarize with AI" instead.',
                              style: TextStyle(
                                color: Colors.orange[800],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed:
                          isLoading ? null : () => _onScanImage(context),
                      icon: const Icon(Icons.document_scanner),
                      label: const Text('Scan Text from Image (ML Kit)'),
                    ),
                  const SizedBox(height: 8),

                  // AI Summarize button
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : () => _onSummarize(context),
                    icon: const Icon(Icons.auto_awesome),
                    label: state is NoteFormSummarizing
                        ? const Text('Summarizing...')
                        : const Text('Summarize with AI'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // AI Summary result - Implicit Animation
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    height: _showSummary ? null : 0,
                    child: _showSummary && _aiSummary != null
                        ? Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: Colors.deepPurple.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.auto_awesome,
                                        color: Colors.deepPurple, size: 16),
                                    SizedBox(width: 4),
                                    Text('AI Summary',
                                        style: TextStyle(
                                          color: Colors.deepPurple,
                                          fontWeight: FontWeight.bold,
                                        )),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(_aiSummary!),
                              ],
                            ),
                          )
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onSave(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final tags = _tagsCtrl.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final note = Note(
      id: widget.note?.id ?? const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      imagePath: widget.note?.imagePath,
      aiSummary: _aiSummary,
      createdAt: widget.note?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      tags: tags,
    );

    context.read<NoteFormBloc>().add(SaveNoteFormEvent(note));
  }

  void _onSummarize(BuildContext context) {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some content first')),
      );
      return;
    }
    context.read<NoteFormBloc>().add(SummarizeTextEvent(content));
  }

  Future<void> _onScanImage(BuildContext context) async {
    _logger.d('🔥 Scan Image button pressed');

    // ✅ Capture bloc BEFORE any async gap เพื่อป้องกัน context unmount
    final bloc = context.read<NoteFormBloc>();

    try {
      final picker = ImagePicker();
      _logger.d('📱 Opening image picker...');
      final image = await picker.pickImage(source: ImageSource.gallery).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          _logger.e('⏰ Image picker timeout after 30 seconds');
          return null;
        },
      );
      _logger.d('📸 Image picked: ${image?.path}');

      if (image == null) {
        _logger.w('⚠️ No image selected');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No image selected')),
          );
        }
        return;
      }

      _logger.d('🎯 Adding RecognizeImageTextEvent with path: ${image.path}');
      // ✅ ใช้ bloc ที่ capture ไว้ก่อน async แทนการใช้ context.read หลัง await
      bloc.add(RecognizeImageTextEvent(image.path));
    } catch (e) {
      _logger.e('❌ Error in _onScanImage: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
