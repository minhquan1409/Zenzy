import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../model/comment_model.dart';
import '../model/post_model.dart';

class PostPageResult {
  final List<PostModel> items;
  final String? nextCursor;

  const PostPageResult({required this.items, this.nextCursor});
}

class PostApiService {
  final ApiClient _apiClient;
  final Uuid _uuid = const Uuid();

  PostApiService(this._apiClient);

  Future<PostPageResult> getFeed({
    String feed = 'FOR_YOU',
    double? latitude,
    double? longitude,
    String? authorId,
    String? cursor,
  }) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.posts,
      queryParameters: {
        'feed': feed,
        if (authorId != null) 'author_id': authorId,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (cursor != null) 'cursor': cursor,
      },
    );
    final data = response.data ?? const {};
    final list = (data['items'] ?? []) as List<dynamic>;
    return PostPageResult(
      items: list
          .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: data['next_cursor'] as String?,
    );
  }

  Future<PostModel> createPost({
    String? text,
    List<String> photoUrls = const [],
    String? placeName,
    double? latitude,
    double? longitude,
  }) async {
    final response = await _apiClient.dio.post(
      ApiEndpoints.posts,
      options: Options(headers: {'Idempotency-Key': _uuid.v4()}),
      data: {
        if (text != null && text.isNotEmpty) 'text': text,
        if (photoUrls.isNotEmpty) 'photo_urls': photoUrls,
        if (placeName != null && placeName.isNotEmpty) 'place_name': placeName,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return PostModel.fromJson(data);
  }

  Future<PostModel> getPostDetail(String postId) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.postDetail(postId),
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return PostModel.fromJson(data);
  }

  Future<void> deletePost(String postId) async {
    await _apiClient.dio.delete(ApiEndpoints.postDetail(postId));
  }

  Future<void> setLike(String postId, bool like) async {
    if (like) {
      await _apiClient.dio.put(ApiEndpoints.postLike(postId));
    } else {
      await _apiClient.dio.delete(ApiEndpoints.postLike(postId));
    }
  }

  Future<PostModel> editPost(String postId, String text) async {
    final response = await _apiClient.dio.patch(
      ApiEndpoints.postDetail(postId),
      data: {'text': text},
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return PostModel.fromJson(data);
  }

  Future<void> setSave(String postId, bool save) async {
    if (save) {
      await _apiClient.dio.put(ApiEndpoints.postSave(postId));
    } else {
      await _apiClient.dio.delete(ApiEndpoints.postSave(postId));
    }
  }

  Future<List<CommentModel>> getComments(String postId, {String? cursor}) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.postComments(postId),
      queryParameters: {
        if (cursor != null) 'cursor': cursor,
      },
    );
    final list = (response.data?['items'] ?? []) as List<dynamic>;
    return list
        .map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CommentModel> addComment(String postId, String text) async {
    final response = await _apiClient.dio.post(
      ApiEndpoints.postComments(postId),
      data: {'text': text},
    );
    final data =
        response.data?['data'] as Map<String, dynamic>? ?? response.data!;
    return CommentModel.fromJson(data);
  }


}