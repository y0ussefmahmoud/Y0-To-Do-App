// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import '../theme/y0_design_system.dart';

/// Circular neo-morphic progress gauge widget.
/// 
/// Visualizes task completion percentage with smooth cubic curve animations
/// and subtle drop-shadow effects.
class DailyProgressOrb extends StatefulWidget {
  /// Completion fraction (0.0 to 1.0).
  final double progress;
  
  /// Gauge diameter.
  final double size;
  
  /// Progress stroke foreground color.
  final Color? progressColor;
  
  /// Track background stroke color.
  final Color? backgroundColor;
  
  /// Whether to display percentage text in center.
  final bool showPercentage;
  
  /// Optional custom label rendered in center.
  final String? customText;

  const DailyProgressOrb({
    super.key,
    required this.progress,
    this.size = 80,
    this.progressColor,
    this.backgroundColor,
    this.showPercentage = true,
    this.customText,
  });

  @override
  State<DailyProgressOrb> createState() => _DailyProgressOrbState();
}

class _DailyProgressOrbState extends State<DailyProgressOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Y0DesignSystem.animationSlow,
      vsync: this,
    );
    
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void didUpdateWidget(DailyProgressOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutCubic,
      ));
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progressColor = widget.progressColor ?? Y0DesignSystem.onPrimary;
    final backgroundColor = widget.backgroundColor ?? 
        Y0DesignSystem.onPrimary.withValues(alpha: 0.2);
    
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _progressAnimation,
        builder: (context, child) {
          return CustomPaint(
            painter: _ProgressOrbPainter(
              progress: _progressAnimation.value,
              progressColor: progressColor,
              backgroundColor: backgroundColor,
              strokeWidth: widget.size * 0.08,
            ),
            child: Center(
              child: _buildCenterText(progressColor),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCenterText(Color progressColor) {
    if (widget.customText != null) {
      return Text(
        widget.customText!,
        style: TextStyle(
          color: progressColor,
          fontSize: widget.size * 0.15,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    if (widget.showPercentage) {
      final percentage = (widget.progress * 100).round();
      return Text(
        '$percentage%',
        style: TextStyle(
          color: progressColor,
          fontSize: widget.size * 0.15,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// Custom painter rendering the circular arc and neo-morphic glow.
class _ProgressOrbPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  _ProgressOrbPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final sweepAngle = progress * 2 * 3.14159265359;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -3.14159265359 / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }

    if (progress > 0) {
      final shadowPaint = Paint()
        ..color = progressColor.withValues(alpha: 0.1)
        ..strokeWidth = strokeWidth * 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      final sweepAngle = progress * 2 * 3.14159265359;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -3.14159265359 / 2,
        sweepAngle,
        false,
        shadowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressOrbPainter oldDelegate) {
    return oldDelegate.progress != progress ||
           oldDelegate.progressColor != progressColor ||
           oldDelegate.backgroundColor != backgroundColor;
  }
}

/// Self-contained banner combining progress metrics with circular orb.
class DailyProgressCard extends StatelessWidget {
  final double progress;
  final int completedTasks;
  final int totalTasks;
  final String? message;

  const DailyProgressCard({
    super.key,
    required this.progress,
    required this.completedTasks,
    required this.totalTasks,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final defaultMessage = progress >= 0.75
        ? 'Almost finished with your daily schedule!'
        : progress >= 0.5
            ? 'Good progress, keep going!'
            : 'Start tackling your tasks today!';

    return Container(
      padding: const EdgeInsets.all(Y0DesignSystem.spacing4),
      decoration: BoxDecoration(
        gradient: Y0DesignSystem.primaryGradient,
        borderRadius: BorderRadius.circular(Y0DesignSystem.radiusMedium),
        boxShadow: Y0DesignSystem.floatingShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Daily Progress: ${(progress * 100).round()}%',
                  style: context.textTheme.headlineMedium?.copyWith(
                    color: Y0DesignSystem.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: Y0DesignSystem.spacing2),
                
                Text(
                  message ?? defaultMessage,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: Y0DesignSystem.onPrimary.withValues(alpha: 0.8),
                  ),
                ),
                
                const SizedBox(height: Y0DesignSystem.spacing2),
                
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Y0DesignSystem.spacing2,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Y0DesignSystem.onPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$completedTasks of $totalTasks tasks',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: Y0DesignSystem.onPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: Y0DesignSystem.spacing3),
                
                _buildLinearProgress(context),
              ],
            ),
          ),
          
          Expanded(
            flex: 1,
            child: DailyProgressOrb(
              progress: progress,
              size: 80,
              progressColor: Y0DesignSystem.onPrimary,
              backgroundColor: Y0DesignSystem.onPrimary.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinearProgress(BuildContext context) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: Y0DesignSystem.onPrimary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerRight,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: Y0DesignSystem.onPrimary,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Y0DesignSystem.onPrimary.withValues(alpha: 0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
