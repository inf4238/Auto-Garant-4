import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../cubit/forum_cubit.dart';
import '../cubit/forum_state.dart';
import '../cubit/comment_cubit.dart';
import '../cubit/comment_state.dart';
import '../provider/auth_provider.dart';

class ForumPost {
  final String id;
  final String userId;
  final String username;
  final String title;
  final String content;
  final DateTime createdAt;

  ForumPost({
    required this.id,
    required this.userId,
    required this.username,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  factory ForumPost.fromMap(Map<String, dynamic> data, String id) {
    return ForumPost(
      id: id,
      userId: data['userId'] ?? '',
      username: data['username'] ?? '',
      title: data['title'] ?? '',
      content: data['body'] ?? '',
      createdAt: DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class ForumScreen extends StatelessWidget {
  const ForumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ForumCubit()..loadPosts(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Forum')),
        body: BlocBuilder<ForumCubit, ForumState>(
          builder: (context, state) {
            if (state is ForumLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ForumLoaded) {
              final posts = state.posts;
              if (posts.isEmpty) {
                return const Center(child: Text('Noch keine Fragen.'));
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ...posts.map((post) {
                    final postId = post['id'] ?? '';
                    if (postId.isEmpty) return const SizedBox.shrink();
                    return BlocProvider(
                      create: (_) => CommentCubit()..loadComments(postId),
                      child: ForumPostCard(post: post, postId: postId),
                    );
                  }),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Neue Frage stellen'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => _NewForumPostDialog(
                          onCreate: (title, content) {
                            BlocProvider.of<ForumCubit>(context)
                                .addPost(title, content);
                            Navigator.of(ctx).pop();
                          },
                        ),
                      );
                    },
                  ),
                ],
              );
            }
            if (state is ForumError) {
              return Center(child: Text('Fehler: ${state.message}'));
            }
            return const Center(child: Text('Noch keine Fragen.'));
          },
        ),
      ),
    );
  }
}

class ForumPostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final String postId;

  const ForumPostCard({super.key, required this.post, required this.postId});

  @override
  Widget build(BuildContext context) {
    final createdAt =
        DateTime.tryParse(post['createdAt'] ?? '') ?? DateTime.now();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: ExpansionTile(
        title: Text(
          post['title'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${post['username'] ?? ''} • ${createdAt.toLocal().toString().substring(0, 16)}',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(post['body'] ?? ''),
          ),
          BlocBuilder<CommentCubit, CommentState>(
            builder: (context, state) {
              if (state is CommentLoading) {
                return const Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(),
                );
              }
              if (state is CommentLoaded) {
                if (state.comments.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Kein Kommentar vorhanden.'),
                  );
                }

                final auth = Provider.of<AuthProvider>(context, listen: false);

                return Column(
                  children: state.comments.map((comment) {
                    final commentId = comment['id'] as String? ?? '';
                    return ListTile(
                      leading:
                      const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(comment['username'] ?? ''),
                      subtitle: Text(comment['text'] ?? ''),
                      trailing: auth.isAdmin && commentId.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Kommentar löschen (Admin)',
                        onPressed: () {
                          context
                              .read<CommentCubit>()
                              .deleteComment(postId, commentId);
                        },
                      )
                          : null,
                    );
                  }).toList(),
                );
              }
              if (state is CommentError) {
                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Fehler beim Laden der Kommentare: ${state.message}',
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: _NewForumCommentField(
              onSubmit: (text) {
                if (text.isNotEmpty) {
                  context.read<CommentCubit>().addComment(
                    postId,
                    text,
                    userId: user?.id ?? 'anonymous',
                    username: user?.username ?? 'Gast',
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NewForumPostDialog extends StatefulWidget {
  final void Function(String title, String content) onCreate;
  const _NewForumPostDialog({required this.onCreate});

  @override
  State<_NewForumPostDialog> createState() => _NewForumPostDialogState();
}

class _NewForumPostDialogState extends State<_NewForumPostDialog> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Neue Frage stellen'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Titel'),
          ),
          TextField(
            controller: _contentController,
            decoration: const InputDecoration(labelText: 'Inhalt'),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          child: const Text('Abbrechen'),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: const Text('Posten'),
          onPressed: () {
            if (_titleController.text.isNotEmpty &&
                _contentController.text.isNotEmpty) {
              widget.onCreate(
                _titleController.text,
                _contentController.text,
              );
            }
          },
        ),
      ],
    );
  }
}

class _NewForumCommentField extends StatelessWidget {
  final void Function(String text) onSubmit;
  const _NewForumCommentField({required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Antwort schreiben...',
            ),
            onSubmitted: (text) {
              if (text.isNotEmpty) {
                onSubmit(text);
                controller.clear();
              }
            },
          ),
        ),
        IconButton(
          icon: const Icon(Icons.send),
          onPressed: () {
            if (controller.text.isNotEmpty) {
              onSubmit(controller.text);
              controller.clear();
            }
          },
        ),
      ],
    );
  }
}
