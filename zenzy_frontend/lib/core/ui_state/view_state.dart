
// Đảm bảo mọi màn hình đều có 4 trạng thái Loading, Empty, Error, Loaded (NFR-17)
enum ViewStatus { initial, loading, loaded, empty, error }

class ViewState<T> {
  final ViewStatus status;
  final T? data;
  final String? errorMessage;
  final String? errorCode;

  const ViewState._({
    required this.status,
    this.data,
    this.errorMessage,
    this.errorCode,
  });

  factory ViewState.initial() => const ViewState._(status: ViewStatus.initial);
  factory ViewState.loading([T? cachedData]) =>
      ViewState._(status: ViewStatus.loading, data: cachedData);
  factory ViewState.loaded(T data) =>
      ViewState._(status: ViewStatus.loaded, data: data);
  factory ViewState.empty() => const ViewState._(status: ViewStatus.empty);
  factory ViewState.error(String message, {String? code, T? cachedData}) =>
      ViewState._(
        status: ViewStatus.error,
        errorMessage: message,
        errorCode: code,
        data: cachedData,
      );

  bool get isLoading => status == ViewStatus.loading;
  bool get isLoaded => status == ViewStatus.loaded;
  bool get isEmpty => status == ViewStatus.empty;
  bool get hasError => status == ViewStatus.error;
}