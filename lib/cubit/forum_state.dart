import 'package:equatable/equatable.dart';

class ForumState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ForumInitial extends ForumState {}

class ForumLoading extends ForumState {}

class ForumLoaded extends ForumState {
  final List<Map<String, dynamic>> posts;
  ForumLoaded(this.posts);

  @override
  List<Object?> get props => [posts];
}

class ForumError extends ForumState {
  final String message;
  ForumError(this.message);

  @override
  List<Object?> get props => [message];
}
