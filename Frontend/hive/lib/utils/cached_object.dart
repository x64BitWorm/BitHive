class CachedObject<T> {
  late final Duration _ttl;
  DateTime? _setTime;
  T? _value;

  CachedObject(Duration ttl) {
    _ttl = ttl;
  }

  T? get() {
    if (_setTime != null && DateTime.now().isBefore(_setTime!.add(_ttl))) {
      return _value;
    }

    return null;
  }

  void set(T value) {
    _setTime = DateTime.now();
    _value = value;
  }
}
