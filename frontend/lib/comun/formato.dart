// Formato de fechas y horas para mostrar en pantalla (base común del grupo).
// La API usa fecha 'AAAA-MM-DD' y hora 'HH:MM'; aquí se convierten a texto
// corto como en el prototipo ("12 dic · 10:00").

const List<String> _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

String _dosDigitos(int numero) => numero.toString().padLeft(2, '0');

/// "12 dic"
String fechaCorta(DateTime fecha) => '${fecha.day} ${_meses[fecha.month - 1]}';

/// "12/12/2026"
String fechaNumerica(DateTime fecha) =>
    '${_dosDigitos(fecha.day)}/${_dosDigitos(fecha.month)}/${fecha.year}';

/// "10:00"
String horaTexto(int hora, int minuto) => '${_dosDigitos(hora)}:${_dosDigitos(minuto)}';

/// "2026-12-12", el formato de fecha de la API.
String fechaApi(DateTime fecha) =>
    '${fecha.year}-${_dosDigitos(fecha.month)}-${_dosDigitos(fecha.day)}';
