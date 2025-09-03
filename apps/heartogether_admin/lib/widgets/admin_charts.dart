import 'package:flutter/material.dart';
import '../theme/admin_theme.dart';

class AdminCharts {
  // Simple bar chart widget
  static Widget buildBarChart({
    required String title,
    required Map<String, int> data,
    required Color color,
    double height = 200,
  }) {
    if (data.isEmpty) {
      return Container(
        height: height,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AdminTheme.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        ),
        child: const Center(
          child: Text(
            'No data available',
            style: TextStyle(
              color: AdminTheme.darkGray,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final maxValue = data.values.reduce((a, b) => a > b ? a : b);
    
    return Container(
      height: height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AdminTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AdminTheme.black,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: data.entries.map((entry) {
                    final barHeight = (entry.value / maxValue) * (constraints.maxHeight - 40);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              entry.value.toString(),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AdminTheme.black,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: barHeight.clamp(20.0, constraints.maxHeight - 40),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Flexible(
                              child: Text(
                                entry.key.length > 10 ? '${entry.key.substring(0, 8)}...' : entry.key,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AdminTheme.darkGray,
                                  height: 1.1,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Simple pie chart representation
  static Widget buildPieChart({
    required String title,
    required Map<String, int> data,
    required List<Color> colors,
    double size = 140,
  }) {
    if (data.isEmpty) {
      return Container(
        height: size + 120,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AdminTheme.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        ),
        child: const Center(
          child: Text(
            'No data available',
            style: TextStyle(
              color: AdminTheme.darkGray,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final total = data.values.reduce((a, b) => a + b);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AdminTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AdminTheme.black,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: size,
            width: size,
            child: CustomPaint(
              painter: PieChartPainter(data: data, colors: colors),
            ),
          ),
          const SizedBox(height: 20),
          ...data.entries.toList().asMap().entries.map((mapEntry) {
            final index = mapEntry.key;
            final entry = mapEntry.value;
            final percentage = ((entry.value / total) * 100).toStringAsFixed(1);
            
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: colors[index % colors.length].withValues(alpha: 0.3),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AdminTheme.black,
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AdminTheme.lightBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AdminTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Line chart for trends
  static Widget buildTrendChart({
    required String title,
    required List<ChartPoint> data,
    required Color lineColor,
    double height = 200,
  }) {
    if (data.isEmpty) {
      return Container(
        height: height,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AdminTheme.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        ),
        child: const Center(
          child: Text(
            'No data available',
            style: TextStyle(
              color: AdminTheme.darkGray,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Container(
      height: height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AdminTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AdminTheme.black,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: CustomPaint(
              painter: LineChartPainter(data: data, lineColor: lineColor),
              child: Container(),
            ),
          ),
        ],
      ),
    );
  }
}

class ChartPoint {
  final String label;
  final double value;
  
  ChartPoint(this.label, this.value);
}

class PieChartPainter extends CustomPainter {
  final Map<String, int> data;
  final List<Color> colors;
  
  PieChartPainter({required this.data, required this.colors});
  
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final total = data.values.reduce((a, b) => a + b);
    
    double startAngle = -90 * (3.14159 / 180); // Start from top
    
    data.entries.toList().asMap().entries.forEach((mapEntry) {
      final index = mapEntry.key;
      final entry = mapEntry.value;
      final sweepAngle = (entry.value / total) * 2 * 3.14159;
      
      final paint = Paint()
        ..color = colors[index % colors.length]
        ..style = PaintingStyle.fill;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      
      startAngle += sweepAngle;
    });
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class LineChartPainter extends CustomPainter {
  final List<ChartPoint> data;
  final Color lineColor;
  
  LineChartPainter({required this.data, required this.lineColor});
  
  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    final path = Path();
    final maxValue = data.map((p) => p.value).reduce((a, b) => a > b ? a : b);
    
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - (data[i].value / maxValue) * size.height;
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      
      // Draw points
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = lineColor);
    }
    
    canvas.drawPath(path, paint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
