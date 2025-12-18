import 'package:flutter/material.dart';
import '../models/comment_model.dart';

class CommentWidget extends StatelessWidget {
  final Comment comment;

  const CommentWidget({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        child: Icon(Icons.person, size: 18),
      ),
      title: Text(
        comment.username,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(comment.text),
          const SizedBox(height: 2),
          Text(
            _formatDate(comment.createdAt),
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      dense: true,
    );
  }

  String _formatDate(DateTime dt) {
    final date = DateTime.now().difference(dt);
    if (date.inDays > 0) {
      return '${dt.day}.${dt.month}.${dt.year}';
    } else if (date.inHours > 0) {
      return '${date.inHours} Std. her';
    } else if (date.inMinutes > 0) {
      return '${date.inMinutes} Min. her';
    } else {
      return 'Gerade eben';
    }
  }
}
