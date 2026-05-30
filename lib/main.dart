import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const CalculadoraEstadisticaApp());
}

class CalculadoraEstadisticaApp extends StatelessWidget {
  const CalculadoraEstadisticaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de Intervalos de Confianza',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const CalculadoraScreen(),
    );
  }
}

class CalculadoraScreen extends StatefulWidget {
  const CalculadoraScreen({super.key});

  @override
  State<CalculadoraScreen> createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _datosCrudosController = TextEditingController();
  final TextEditingController _mediaController = TextEditingController();
  final TextEditingController _desviacionController = TextEditingController();
  final TextEditingController _nController = TextEditingController();

  double _nivelConfianza = 0.95;
  String _resultado = "";

  // Variables para la gráfica
  bool _mostrarGrafica = false;
  double _mediaCalc = 0;
  double _desvCalc = 0;
  double _limInf = 0;
  double _limSup = 0;

  final Map<int, List<double>> _tTable = {
    1: [6.314, 12.706, 63.657],
    2: [2.920, 4.303, 9.925],
    3: [2.353, 3.182, 5.841],
    4: [2.132, 2.776, 4.604],
    5: [2.015, 2.571, 4.032],
    6: [1.943, 2.447, 3.707],
    7: [1.895, 2.365, 3.499],
    8: [1.860, 2.306, 3.355],
    9: [1.833, 2.262, 3.250],
    10: [1.812, 2.228, 3.169],
    11: [1.796, 2.201, 3.106],
    12: [1.782, 2.179, 3.055],
    13: [1.771, 2.160, 3.012],
    14: [1.761, 2.145, 2.977],
    15: [1.753, 2.131, 2.947],
    16: [1.746, 2.120, 2.921],
    17: [1.740, 2.110, 2.898],
    18: [1.734, 2.101, 2.878],
    19: [1.729, 2.093, 2.861],
    20: [1.725, 2.086, 2.845],
    21: [1.721, 2.080, 2.831],
    22: [1.717, 2.074, 2.819],
    23: [1.714, 2.069, 2.807],
    24: [1.711, 2.064, 2.797],
    25: [1.708, 2.060, 2.787],
    26: [1.706, 2.056, 2.779],
    27: [1.703, 2.052, 2.771],
    28: [1.701, 2.048, 2.763],
    29: [1.699, 2.045, 2.756],
    30: [1.697, 2.042, 2.750],
  };

  double _obtenerValorCritico(int n, double confianza) {
    int df = n - 1;
    int index = confianza == 0.90 ? 0 : (confianza == 0.95 ? 1 : 2);

    if (df > 30 || df < 1) {
      if (confianza == 0.90) return 1.645;
      if (confianza == 0.95) return 1.960;
      if (confianza == 0.99) return 2.576;
    }
    return _tTable[df]![index];
  }

  void _procesarDatosCrudos() {
    if (_datosCrudosController.text.isEmpty) return;

    List<String> rawStrings = _datosCrudosController.text.split(',');
    List<double> valores = [];

    for (String val in rawStrings) {
      double? parsed = double.tryParse(val.trim());
      if (parsed != null) valores.add(parsed);
    }

    if (valores.length < 2) {
      setState(() {
        _resultado = "Error: Ingresa al menos 2 valores separados por coma.";
        _mostrarGrafica = false;
      });
      return;
    }

    int n = valores.length;
    double suma = valores.reduce((a, b) => a + b);
    double media = suma / n;

    double sumaDiferenciasCuadrado = valores.fold(
      0,
      (prev, element) => prev + pow(element - media, 2),
    );
    double varianzaMuestral = sumaDiferenciasCuadrado / (n - 1);
    double desviacion = sqrt(varianzaMuestral);

    _mediaController.text = media.toStringAsFixed(4);
    _desviacionController.text = desviacion.toStringAsFixed(4);
    _nController.text = n.toString();
  }

  void _calcularIntervalo() {
    if (_formKey.currentState!.validate()) {
      double media = double.parse(_mediaController.text);
      double s = double.parse(_desviacionController.text);
      int n = int.parse(_nController.text);

      double valorCritico = _obtenerValorCritico(n, _nivelConfianza);
      double margenError = valorCritico * (s / sqrt(n));

      double limiteInferior = media - margenError;
      double limiteSuperior = media + margenError;

      setState(() {
        _resultado =
            "Resultados al ${(_nivelConfianza * 100).toInt()}% de confianza:\n\n"
            "Media (x̄): $media\n"
            "Desv. Estándar (S): $s\n"
            "Tamaño muestra (n): $n\n"
            "Valor Crítico (t/z): $valorCritico\n"
            "Margen de Error: ${margenError.toStringAsFixed(4)}\n\n"
            "Intervalo: [ ${limiteInferior.toStringAsFixed(4)}  ,  ${limiteSuperior.toStringAsFixed(4)} ]";

        // Actualizar variables para la gráfica
        _mediaCalc = media;
        _desvCalc = s;
        _limInf = limiteInferior;
        _limSup = limiteSuperior;
        _mostrarGrafica = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Confianza'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Opción A: Ingresar datos separados por coma',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _datosCrudosController,
                decoration: const InputDecoration(
                  labelText: 'Ej: 8.20, 7.01, 9.36...',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _procesarDatosCrudos(),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),
              const Text(
                'Opción B: Ingresar estadísticas directamente',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _mediaController,
                      decoration: const InputDecoration(
                        labelText: 'Media (x̄)',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'Req.' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _desviacionController,
                      decoration: const InputDecoration(labelText: 'Desv. (S)'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'Req.' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _nController,
                      decoration: const InputDecoration(
                        labelText: 'Muestra (n)',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'Req.' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<double>(
                value: _nivelConfianza,
                decoration: const InputDecoration(
                  labelText: 'Nivel de Confianza',
                ),
                items: const [
                  DropdownMenuItem(value: 0.90, child: Text('90%')),
                  DropdownMenuItem(value: 0.95, child: Text('95%')),
                  DropdownMenuItem(value: 0.99, child: Text('99%')),
                ],
                onChanged: (value) {
                  setState(() => _nivelConfianza = value!);
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calcularIntervalo,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'CALCULAR INTERVALO',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _resultado.isEmpty
                      ? 'Los resultados aparecerán aquí...'
                      : _resultado,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              // Aquí aparece la gráfica si ya se calculó el resultado
              if (_mostrarGrafica) ...[
                const SizedBox(height: 32),
                const Text(
                  'Gráfica de Distribución',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  height: 290,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.blueAccent.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: CustomPaint(
                    size: const Size(double.infinity, 290),
                    painter: CampanaGaussPainter(
                      media: _mediaCalc,
                      desviacion: _desvCalc,
                      limiteInferior: _limInf,
                      limiteSuperior: _limSup,
                      nivelConfianza: _nivelConfianza,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Lógica de dibujo de la Campana de Gauss
class CampanaGaussPainter extends CustomPainter {
  final double media;
  final double desviacion;
  final double limiteInferior;
  final double limiteSuperior;
  final double nivelConfianza;

  CampanaGaussPainter({
    required this.media,
    required this.desviacion,
    required this.limiteInferior,
    required this.limiteSuperior,
    this.nivelConfianza = 0.95,
  });

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center, {
    Color color = Colors.black87,
    double fontSize = 10,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double labelAreaHeight = 60.0;
    final double chartH = size.height - labelAreaHeight;

    final paintCurva = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final paintConfianza = Paint()
      ..color = Colors.blueAccent.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final paintRechazo = Paint()
      ..color = Colors.red.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final paintLimite = Paint()
      ..color = Colors.red.shade700
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    final paintEje = Paint()
      ..color = Colors.black45
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final double minX = media - 4 * desviacion;
    final double maxX = media + 4 * desviacion;
    final double rangoX = maxX - minX;

    double calcY(double x) {
      final e = -0.5 * pow((x - media) / desviacion, 2);
      return (1.0 / (desviacion * sqrt(2 * pi))) * exp(e);
    }

    final double maxY = calcY(media);
    final double curveMaxH = chartH * 0.85;

    double toCanvasX(double x) => ((x - minX) / rangoX) * size.width;
    double toCanvasY(double y) => chartH - (y / maxY) * curveMaxH;

    final double xInfC = toCanvasX(limiteInferior);
    final double xSupC = toCanvasX(limiteSuperior);
    final double xMedC = toCanvasX(media);

    // Eje X
    canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), paintEje);

    // Construir paths
    final pathCurva = Path();
    final pathConf = Path();
    final pathIzq = Path();
    final pathDer = Path();

    bool firstCurva = true, firstConf = true, firstIzq = true, firstDer = true;

    for (double i = 0; i <= size.width; i++) {
      final xR = minX + (i / size.width) * rangoX;
      final yC = toCanvasY(calcY(xR));

      if (firstCurva) {
        pathCurva.moveTo(i, yC);
        firstCurva = false;
      } else {
        pathCurva.lineTo(i, yC);
      }

      if (xR >= limiteInferior && xR <= limiteSuperior) {
        if (firstConf) {
          pathConf.moveTo(i, chartH);
          pathConf.lineTo(i, yC);
          firstConf = false;
        } else {
          pathConf.lineTo(i, yC);
        }
      }

      if (xR < limiteInferior) {
        if (firstIzq) {
          pathIzq.moveTo(i, chartH);
          pathIzq.lineTo(i, yC);
          firstIzq = false;
        } else {
          pathIzq.lineTo(i, yC);
        }
      }

      if (xR > limiteSuperior) {
        if (firstDer) {
          pathDer.moveTo(i, chartH);
          pathDer.lineTo(i, yC);
          firstDer = false;
        } else {
          pathDer.lineTo(i, yC);
        }
      }
    }

    // Cerrar polígonos
    if (!firstConf) {
      pathConf.lineTo(xSupC, chartH);
      pathConf.close();
    }
    if (!firstIzq) {
      pathIzq.lineTo(xInfC, chartH);
      pathIzq.close();
    }
    if (!firstDer) {
      pathDer.lineTo(size.width, chartH);
      pathDer.close();
    }

    // Dibujar rellenos y curva
    canvas.drawPath(pathIzq, paintRechazo);
    canvas.drawPath(pathDer, paintRechazo);
    canvas.drawPath(pathConf, paintConfianza);
    canvas.drawPath(pathCurva, paintCurva);

    // Líneas verticales en los límites
    canvas.drawLine(Offset(xInfC, 0), Offset(xInfC, chartH), paintLimite);
    canvas.drawLine(Offset(xSupC, 0), Offset(xSupC, chartH), paintLimite);

    // Línea discontinua en la media
    final paintMediaDash = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    double dashY = 4.0;
    while (dashY < chartH) {
      canvas.drawLine(
        Offset(xMedC, dashY),
        Offset(xMedC, min(dashY + 6, chartH)),
        paintMediaDash,
      );
      dashY += 11;
    }

    // ── Etiquetas ────────────────────────────────────────────────────────
    final double alpha = 1 - nivelConfianza;
    final double alphaHalf = alpha / 2;
    final String alphaStr = 'α/2 = ${alphaHalf.toStringAsFixed(3)}';
    final String confStr = '${(nivelConfianza * 100).toInt()}%';

    // Fila 1: valores de los límites y media
    final double yRow1 = chartH + 6;
    _drawCenteredText(
      canvas,
      limiteInferior.toStringAsFixed(3),
      Offset(xInfC, yRow1),
      color: Colors.red.shade700,
      fontSize: 10,
      bold: true,
    );
    _drawCenteredText(
      canvas,
      media.toStringAsFixed(3),
      Offset(xMedC, yRow1),
      color: Colors.blueAccent,
      fontSize: 10,
      bold: true,
    );
    _drawCenteredText(
      canvas,
      limiteSuperior.toStringAsFixed(3),
      Offset(xSupC, yRow1),
      color: Colors.red.shade700,
      fontSize: 10,
      bold: true,
    );

    // Fila 2: α/2 en cada cola + confianza en el centro
    final double yRow2 = chartH + 24;
    _drawCenteredText(
      canvas,
      alphaStr,
      Offset(xInfC / 2, yRow2),
      color: Colors.red.shade700,
      fontSize: 9,
    );
    _drawCenteredText(
      canvas,
      confStr,
      Offset((xInfC + xSupC) / 2, yRow2),
      color: Colors.blue.shade800,
      fontSize: 12,
      bold: true,
    );
    _drawCenteredText(
      canvas,
      alphaStr,
      Offset((xSupC + size.width) / 2, yRow2),
      color: Colors.red.shade700,
      fontSize: 9,
    );

    // Fila 3: etiquetas "Límite Inf." / "x̄" / "Límite Sup."
    final double yRow3 = chartH + 42;
    _drawCenteredText(
      canvas,
      'Lím. Inf.',
      Offset(xInfC, yRow3),
      color: Colors.red.shade400,
      fontSize: 9,
    );
    _drawCenteredText(
      canvas,
      'x̄',
      Offset(xMedC, yRow3),
      color: Colors.blueAccent,
      fontSize: 9,
    );
    _drawCenteredText(
      canvas,
      'Lím. Sup.',
      Offset(xSupC, yRow3),
      color: Colors.red.shade400,
      fontSize: 9,
    );
  }

  @override
  bool shouldRepaint(covariant CampanaGaussPainter old) =>
      old.media != media ||
      old.desviacion != desviacion ||
      old.limiteInferior != limiteInferior ||
      old.limiteSuperior != limiteSuperior ||
      old.nivelConfianza != nivelConfianza;
}
