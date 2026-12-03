class Validators {
  Validators._();

  // Khớp ràng buộc trong openapi.yaml: 3-30 ký tự (a-z, 0-9, _, .)
  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên đăng nhập';
    }
    final regex = RegExp(r'^[a-z0-9_.]{3,30}$');
    if (!regex.hasMatch(value.trim().toLowerCase())) {
      return 'Tên đăng nhập 3-30 ký tự (chữ thường, số, _ hoặc .)';
    }
    return null;
  }

  // Khớp ràng buộc UC-01 & openapi.yaml: tối thiểu 8 ký tự
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }
    if (value.length < 8) {
      return 'Mật khẩu phải có ít nhất 8 ký tự';
    }
    return null;
  }

  // Khớp ràng buộc UC-11 & openapi.yaml: 3-80 ký tự
  static String? eventTitle(String? value) {
    if (value == null || value.trim().length < 3) {
      return 'Tiêu đề sự kiện cần ít nhất 3 ký tự';
    }
    if (value.trim().length > 80) {
      return 'Tiêu đề tối đa 80 ký tự';
    }
    return null;
  }
}