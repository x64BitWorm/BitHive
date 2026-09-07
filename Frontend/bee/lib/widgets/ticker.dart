class Ticker {
  Stream<int> tick() {
    return Stream.periodic(const Duration(seconds: 3), (x) => x);
  }
}
