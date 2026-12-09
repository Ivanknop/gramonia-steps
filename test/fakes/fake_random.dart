import 'dart:math';

/// Random que devuelve [values] según el rango pedido (`nextInt(max)`), y
/// si no está, [otherwise] (recortado al rango). Sirve para que salga solo
/// una tirada: por ejemplo, la del escarabajo (1 en 30).
class ByMaxRandom implements Random {
  ByMaxRandom(this.values, {this.otherwise = 1});
  final Map<int, int> values;
  final int otherwise;

  @override
  int nextInt(int max) => values[max] ?? min(otherwise, max - 1);

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

/// Random que siempre devuelve [value] (recortado al rango pedido).
/// Con 0 todas las tiradas al azar salen; con 1, ninguna (salvo la garantía).
class FixedRandom implements Random {
  FixedRandom(this.value);
  final int value;
  int rolls = 0;

  @override
  int nextInt(int max) {
    rolls++;
    return min(value, max - 1);
  }

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}
