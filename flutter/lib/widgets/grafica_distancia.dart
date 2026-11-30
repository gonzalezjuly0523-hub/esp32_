import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/muestra_distancia.dart';
class GraficaDistancia extends StatelessWidget {
final List<MuestraDistancia> muestras;
const GraficaDistancia({
super.key,
required this.muestras,
});
@override
Widget build(BuildContext context) {
if (muestras.isEmpty) {
return const Card(
child: Padding(
padding: EdgeInsets.all(16),
child: Text('Aún no hay lecturas de distancia.'),
),
);
}
final puntos = <FlSpot>[];
double mayor = 0;
for (int i = 0; i < muestras.length; i++) {
final valor = muestras[i].centimetros;
puntos.add(FlSpot(i.toDouble(), valor));
if (valor > mayor) mayor = valor;
}
final limiteY = mayor < 100 ? 100.0 : mayor * 1.15;
final limiteX = muestras.length > 1
? (muestras.length - 1).toDouble() : 1.0;
return Card(
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Distancia en tiempo real (cm)',
style: Theme.of(context).textTheme.titleMedium),
const SizedBox(height: 12),
SizedBox(
height: 210,
child: LineChart(LineChartData(
minX: 0,
maxX: limiteX,
minY: 0,
maxY: limiteY,
lineBarsData: [LineChartBarData(
spots: puntos,
isCurved: false,
barWidth: 2,
dotData: const FlDotData(show: true),
)],
gridData: const FlGridData(show: true),
borderData: FlBorderData(show: false),
titlesData: const FlTitlesData(
topTitles: AxisTitles(
sideTitles: SideTitles(showTitles: false)),
rightTitles: AxisTitles(
sideTitles: SideTitles(showTitles: false)),
bottomTitles: AxisTitles(
sideTitles: SideTitles(showTitles: false)),
leftTitles: AxisTitles(
sideTitles: SideTitles(showTitles: true,
reservedSize: 40)),
),
)),
),
const SizedBox(height: 8),
Text('Últimas ${muestras.length} muestras. '
'El eje horizontal indica el orden de recepción.'),
],
),
),
);
}
}