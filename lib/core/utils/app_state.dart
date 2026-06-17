enum AppStatus { initial, loading, success, error, empty }

class AsyncState<T> {
  const AsyncState({
    this.status = AppStatus.initial,
    this.data,
    this.error,
  });

  final AppStatus status;
  final T? data;
  final String? error;

  bool get isLoading => status == AppStatus.loading;
  bool get isError => status == AppStatus.error;
  bool get isSuccess => status == AppStatus.success;
  bool get isEmpty => status == AppStatus.empty;

  AsyncState<T> copyWith({AppStatus? status, T? data, String? error}) => AsyncState(
        status: status ?? this.status,
        data: data ?? this.data,
        error: error ?? this.error,
      );

  static AsyncState<T> loading<T>() => AsyncState<T>(status: AppStatus.loading);
  static AsyncState<T> success<T>(T data) => AsyncState<T>(status: AppStatus.success, data: data);
  static AsyncState<T> withError<T>(String message) => AsyncState<T>(status: AppStatus.error, error: message);
  static AsyncState<T> empty<T>() => AsyncState<T>(status: AppStatus.empty);
}
