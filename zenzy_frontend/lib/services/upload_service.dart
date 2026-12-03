import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import '../core/constants/api_endpoints.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';

class UploadService {
  final ApiClient _apiClient;

  UploadService(this._apiClient);

  // Nén ảnh xuống dưới 500 KB theo đúng Mục 3.2 Spec
  Future<File> compressImage(File file) async {
    final bytes = await file.length();
    if (bytes <= AppConstants.maxImageSizeBytes) return file;

    final tempDir = await getTemporaryDirectory();
    final targetPath =
        '${tempDir.path}/zenzy_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 75,
      minWidth: 1080,
      minHeight: 1080,
    );

    return result != null ? File(result.path) : file;
  }

  // Luồng 2 bước: Xin ticket POST /uploads/sign -> Đẩy multipart lên upload_url -> Trả về public_url
  Future<String> uploadImage({
    required File rawFile,
    required String purpose, // 'AVATAR' | 'POST_PHOTO' | 'SHOP_IMAGE'
  }) async {
    final compressedFile = await compressImage(rawFile);

    // Bước 1: Xin vé upload từ Backend
    final signRes = await _apiClient.post(
      ApiEndpoints.signUpload,
      data: {
        'purpose': purpose,
        'content_type': 'image/jpeg',
      },
    );

    final ticket = signRes.data!;
    final uploadUrl = ticket['upload_url'] as String;
    final publicUrl = ticket['public_url'] as String;
    final fields = Map<String, String>.from(ticket['fields'] as Map);

    // Bước 2: Gửi multipart/form-data (đặt toàn bộ fields trước, file ở cuối cùng theo openapi.yaml)
    final formData = FormData();
    fields.forEach((key, value) {
      formData.fields.add(MapEntry(key, value));
    });
    formData.files.add(
      MapEntry(
        'file',
        await MultipartFile.fromFile(
          compressedFile.path,
          filename: 'upload.jpg',
        ),
      ),
    );

    final uploadDio = Dio();
    await uploadDio.post(uploadUrl, data: formData);

    return publicUrl;
  }
}