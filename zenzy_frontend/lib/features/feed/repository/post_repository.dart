import '../model/comment_model.dart';
import '../model/post_model.dart';
import '../service/post_api_service.dart';

class PostRepository {
  final PostApiService _apiService;

  PostRepository(this._apiService);

  Future<PostPageResult> getFeed({
    String feed = 'FOR_YOU',
    double? latitude,
    double? longitude,
    String? authorId,
    String? cursor,
  }) =>
      _apiService.getFeed(
        feed: feed,
        latitude: latitude,
        longitude: longitude,
        authorId: authorId,
        cursor: cursor,
      );

  Future<PostModel> createPost({
    String? text,
    List<String> photoUrls = const [],
    String? placeName,
    double? latitude,
    double? longitude,
  }) =>
      _apiService.createPost(
        text: text,
        photoUrls: photoUrls,
        placeName: placeName,
        latitude: latitude,
        longitude: longitude,
      );

  Future<PostModel> getPostDetail(String postId) =>
      _apiService.getPostDetail(postId);

  Future<void> deletePost(String postId) => _apiService.deletePost(postId);

  Future<PostModel> editPost(String postId, String text) =>
      _apiService.editPost(postId, text);

  Future<void> setLike(String postId, bool like) =>
      _apiService.setLike(postId, like);

  Future<void> setSave(String postId, bool save) =>
      _apiService.setSave(postId, save);

  Future<List<CommentModel>> getComments(String postId, {String? cursor}) =>
      _apiService.getComments(postId, cursor: cursor);

  Future<CommentModel> addComment(String postId, String text) =>
      _apiService.addComment(postId, text);
  
  
}