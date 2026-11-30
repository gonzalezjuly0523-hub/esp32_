import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monitoreo_sensores/widgets/grafica_distancia.dart';
void main() {
testWidgets('Gráfica informa cuando no hay muestras', (tester) async {
await tester.pumpWidget(const MaterialApp(
home: Scaffold(body: GraficaDistancia(muestras: [])),
));
expect(find.text('Aún no hay lecturas de distancia.'), findsOneWidget);
});
}