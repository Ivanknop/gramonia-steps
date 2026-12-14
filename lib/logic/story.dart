/// Diálogos de la historia, tipo historieta.
library;

/// Una línea de diálogo. [quien] es el id de un personaje, [jugador] o
/// [narracion]. `{nombre}` se reemplaza por el nombre de quien juega.
class Linea {
  const Linea(this.quien, this.texto);

  static const jugador = 'jugador';
  static const narracion = 'narracion';

  final String quien;
  final String texto;

  bool get esJugador => quien == jugador;
  bool get esNarracion => quien == narracion;
}
