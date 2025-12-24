import 'package:equatable/equatable.dart';
import '../models/post.dart';

/// Base state class for posts
/// All states extend this for type safety
abstract class PostsState extends Equatable {
  const PostsState();
  
  @override
  List<Object?> get props => [];
}

/// Initial state - app just started
class PostsInitial extends PostsState {
  const PostsInitial();
}

/// Loading state - fetching posts for the first time
class PostsLoading extends PostsState {
  const PostsLoading();
}

/// Success state - posts loaded successfully
class PostsSuccess extends PostsState {
  final List<Post> posts;
  final bool hasMore;
  final bool isLoadingMore;
  final String? currentSearchQuery;
  
  const PostsSuccess({
    required this.posts,
    required this.hasMore,
    this.isLoadingMore = false,
    this.currentSearchQuery,
  });
  
  /// Create a copy with updated fields
  PostsSuccess copyWith({
    List<Post>? posts,
    bool? hasMore,
    bool? isLoadingMore,
    String? currentSearchQuery,
  }) {
    return PostsSuccess(
      posts: posts ?? this.posts,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentSearchQuery: currentSearchQuery ?? this.currentSearchQuery,
    );
  }
  
  @override
  List<Object?> get props => [posts, hasMore, isLoadingMore, currentSearchQuery];
}

/// Error state - something went wrong
class PostsError extends PostsState {
  final String message;
  
  const PostsError(this.message);
  
  @override
  List<Object?> get props => [message];
}

/// Empty state - no posts found
class PostsEmpty extends PostsState {
  final String? searchQuery;
  
  const PostsEmpty([this.searchQuery]);
  
  @override
  List<Object?> get props => [searchQuery];
}

