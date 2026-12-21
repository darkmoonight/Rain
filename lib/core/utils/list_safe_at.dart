/// Safe indexing for forecast arrays that may be shorter than expected.
extension SafeAt<T> on List<T>? {
  /// Returns the element at [i], or null when the list or index is missing.
  T? at(int i) {
    final list = this;
    if (list == null || i < 0 || i >= list.length) return null;
    return list[i];
  }
}
