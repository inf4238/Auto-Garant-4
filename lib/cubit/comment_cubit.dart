import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'comment_state.dart';

class CommentCubit extends Cubit<CommentState> {
  CommentCubit() : super(CommentInitial());

  // Lädt alle Kommentare eines ForumPosts per Firestore-Dokumenten-ID
  Future<void> loadComments(String postId) async {
    if (postId.isEmpty) {
      emit(CommentError('Leerer Dokumentenpfad!'));
      return;
    }
    emit(CommentLoading());
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('forum_questions')
          .doc(postId)
          .collection('comments')
          .orderBy('createdAt')
          .get();
      final comments = snapshot.docs
          .map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // Kommentar-ID hinzufügen
        return data;
      })
          .toList();
      emit(CommentLoaded(comments));

    } catch (e) {
      emit(CommentError(e.toString()));
    }
  }

  // Fügt einen Kommentar hinzu und lädt die Comments neu
  Future<void> addComment(
      String postId,
      String text, {
        required String userId,
        required String username,
      }) async {
    if (postId.isEmpty) {
      emit(CommentError('Leerer Dokumentenpfad!'));
      return;
    }
    try {
      await FirebaseFirestore.instance
          .collection('forum_questions')
          .doc(postId)
          .collection('comments')
          .add({
        'userId': userId,
        'username': username,
        'text': text,
        'createdAt': DateTime.now().toIso8601String(),
      });
      await loadComments(postId);
    } catch (e) {
      emit(CommentError(e.toString()));
    }
  }


//Kommentare löschen
  Future<void> deleteComment(String postId, String commentId) async {
    if (postId.isEmpty || commentId.isEmpty) {
      emit(CommentError('Leerer Dokumentenpfad oder Kommentar-ID!'));
      return;
    }
    try {
      await FirebaseFirestore.instance
          .collection('forum_questions')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .delete();
      await loadComments(postId); // Liste neu laden
    } catch (e) {
      emit(CommentError(e.toString()));
    }
  }

}
