import 'package:flutter_bloc/flutter_bloc.dart';
import 'forum_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ForumCubit extends Cubit<ForumState> {
  ForumCubit() : super(ForumInitial());

  Future<void> loadPosts() async {
    emit(ForumLoading());
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('forum_questions')
          .orderBy('createdAt')
          .get();
      // Doc-ID zu jedem Post einfügen, damit Kommentare funktionieren!
      final posts = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // <--- Doc-ID wird als "id" dem Post hinzugefügt
        return data;
      }).toList();
      emit(ForumLoaded(posts));
    } catch (e) {
      emit(ForumError(e.toString()));
    }
  }

  Future<void> addPost(String title, String content) async {
    try {
      await FirebaseFirestore.instance.collection('forum_questions').add({
        'userId': 'u1',
        'username': 'Du',
        'title': title,
        'body': content,
        'createdAt': DateTime.now().toIso8601String(),
      });
      await loadPosts();
    } catch (e) {
      emit(ForumError(e.toString()));
    }
  }
}

