enum Flavor {
  dev,
  prod;

  static Flavor fromString(String? value) {
    return Flavor.values.firstWhere(
      (f) => f.name == value,
      orElse: () => Flavor.dev,
    );
  }
}
