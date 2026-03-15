// lib/presentation/pages/home/home_page.dart
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection.dart';
import '../../blocs/note_list/note_list_bloc.dart';
import '../../blocs/settings/settings_cubit.dart';
import '../../routes/app_router.dart';
import '../../widgets/note_card.dart';

@RoutePage()
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NoteListBloc>()..add(LoadNotesEvent()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Vision Journal'),
        actions: [
          // Implicit Animation: AnimatedContainer for theme toggle icon
          BlocBuilder<SettingsCubit, bool>(
            bloc: sl<SettingsCubit>(),
            builder: (_, isDark) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.yellow.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => sl<SettingsCubit>().toggleTheme(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.router.push(const SettingsRoute()),
          ),
        ],
      ),
      body: BlocBuilder<NoteListBloc, NoteListState>(
        builder: (context, state) {
          if (state is NoteListLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is NoteListError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: () =>
                        context.read<NoteListBloc>().add(LoadNotesEvent()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is NoteListLoaded) {
            if (state.notes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Implicit animation when list goes from 0 to items
                    AnimatedOpacity(
                      opacity: 1.0,
                      duration: const Duration(milliseconds: 500),
                      child: const Icon(Icons.note_add,
                          size: 80, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    const Text('No notes yet. Tap + to add one!',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.notes.length,
              itemBuilder: (context, index) {
                final note = state.notes[index];
                return NoteCard(
                  note: note,
                  onTap: () => context.router.push(NoteDetailRoute(note: note)),
                  onDelete: () =>
                      context.read<NoteListBloc>().add(DeleteNoteEvent(note.id)),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.router.push(NoteFormRoute());
          // Reload notes after returning
          if (context.mounted) {
            context.read<NoteListBloc>().add(LoadNotesEvent());
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),
    );
  }
}
