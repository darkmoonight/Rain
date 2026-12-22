extension SafeAt<T> on List<T>? {
  T? at(int i) {
    final list = this;
    if (list == null || i < 0 || i >= list.length) return null;
    return list[i];
  }
}
