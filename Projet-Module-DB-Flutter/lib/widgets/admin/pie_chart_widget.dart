import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../l10n/generated/app_localizations.dart';

class PieChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const PieChartWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Regrouper les données : Top 5 pays + Others
    List<Map<String, dynamic>> processedData = [];
    if (data.length > 5) {
      // Prendre les 5 premiers
      processedData.addAll(data.take(5).toList());
      // Calculer le total des autres
      double othersTotal = 0.0;
      for (int i = 5; i < data.length; i++) {
        othersTotal += (data[i]['totalQuantity'] as num?)?.toDouble() ?? 0.0;
      }
      // Ajouter la catégorie "Others"
      processedData.add({'country': 'Others', 'totalQuantity': othersTotal});
    } else {
      processedData = List.from(data);
    }

    // Couleurs recommandées pour les pays
    final Map<String, Color> countryColors = {
      "United Kingdom": Colors.blue,
      "France": Colors.green,
      "Morocco": Colors.red,
      "Germany": Colors.orange,
      "Spain": Colors.purple,
      "Others": Colors.grey,
    };

    final List<PieChartSectionData> sections = processedData
        .asMap()
        .entries
        .map((entry) {
          // Vérifier si la valeur est nulle avant de la convertir
          double value =
              (entry.value['totalQuantity'] as num?)?.toDouble() ?? 0.0;

          String country = entry.value['country']?.toString() ?? 'Unknown';
          Color color = countryColors[country] ?? Colors.grey;

          return PieChartSectionData(
            color: color,
            value: value,
            title: entry.value['totalQuantity']?.round().toString() ?? '0',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        })
        .toList();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
              AppLocalizations.of(context)!.salesByCountryTop5,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                  sections: sections,
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                  ),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 30),
            // Légende propre
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: processedData.asMap().entries.map((entry) {
                String country =
                    entry.value['country']?.toString() ?? 'Unknown';
                double qty = (entry.value['totalQuantity'] as num?)?.toDouble() ?? 0.0;

                Color color = countryColors[country] ?? Colors.grey;

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 6, backgroundColor: color),
                    const SizedBox(width: 6),
                    Text('$country (${qty.toInt()})', style: const TextStyle(fontSize: 10)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
