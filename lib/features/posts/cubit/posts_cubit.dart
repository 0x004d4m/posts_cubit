import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/app_config.dart';
import '../models/post.dart';
import '../services/posts_api_service.dart';
import 'posts_state.dart';

/// Posts Cubit - manages posts state and business logic
/// 
/// Responsibilities:
/// - Load initial posts
/// - Handle search with query
/// - Load more posts (pagination)
/// - Handle errors and retry
class PostsCubit extends Cubit<PostsState> {
  final PostsApiService _apiService;
  int _currentPage = 1;
  String? _currentSearchQuery;
  
  PostsCubit({PostsApiService? apiService})
      : _apiService = apiService ?? PostsApiService(),
        super(const PostsInitial());
  
  /// Load initial posts (page 1)
  /// Resets pagination and search
  Future<void> load() async {
    emit(const PostsLoading());
    _currentPage = 1;
    _currentSearchQuery = null;
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
      );
      
      if (response.posts.isEmpty) {
        emit(const PostsEmpty());
      } else {
        emit(PostsSuccess(
          posts: response.posts,
          hasMore: response.hasMore,
        ));
      }
    } catch (e) {
      emit(PostsError(e.toString()));
    }
  }
  
  /// Search posts with query
  /// Resets to page 1 and replaces current list
  Future<void> search(String query) async {
    // If query is empty, just load normally
    if (query.trim().isEmpty) {
      await load();
      return;
    }
    
    emit(const PostsLoading());
    _currentPage = 1;
    _currentSearchQuery = query.trim();
    
    try {
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: _currentSearchQuery,
      );
      
      if (response.posts.isEmpty) {
        emit(PostsEmpty(_currentSearchQuery));
      } else {
        emit(PostsSuccess(
          posts: response.posts,
          hasMore: response.hasMore,
          currentSearchQuery: _currentSearchQuery,
        ));
      }
    } catch (e) {
      emit(PostsError(e.toString()));
    }
  }
  
  /// Load more posts (next page)
  /// Appends to existing list
  /// Does nothing if already loading or no more pages
  Future<void> loadMore() async {
    final currentState = state;
    
    // Only load more if we're in success state
    if (currentState is! PostsSuccess) return;
    
    // Don't load if already loading more or no more pages
    if (currentState.isLoadingMore || !currentState.hasMore) return;
    
    // Emit loading more state
    emit(currentState.copyWith(isLoadingMore: true));
    
    try {
      _currentPage++;
      final response = await _apiService.getPosts(
        page: _currentPage,
        perPage: AppConfig.defaultPerPage,
        search: _currentSearchQuery,
      );
      
      // Append new posts to existing list
      final updatedPosts = [...currentState.posts, ...response.posts];
      
      emit(PostsSuccess(
        posts: updatedPosts,
        hasMore: response.hasMore,
        isLoadingMore: false,
        currentSearchQuery: _currentSearchQuery,
      ));
    } catch (e) {
      // On error, revert to previous state (keep existing posts)
      // Show error via snackbar in UI instead of blocking
      emit(currentState.copyWith(isLoadingMore: false));
      // Re-throw to allow UI to show snackbar
      rethrow;
    }
  }
  
  /// Retry loading after error
  /// Reloads current page with current search query
  Future<void> retry() async {
    if (_currentSearchQuery != null) {
      await search(_currentSearchQuery!);
    } else {
      await load();
    }
  }
}

