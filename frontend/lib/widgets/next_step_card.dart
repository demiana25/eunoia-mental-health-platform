import 'package:flutter/material.dart';

import '../data/recommendation_engine.dart';
import '../theme/app_theme.dart';

/// كارت "خطوتك الجاية": اقتراح واحد + السبب + زرارين (يلا / مش دلوقتي).
class NextStepCard extends StatelessWidget {
  const NextStepCard({
    super.key,
    required this.rec,
    required this.onGo,
    required this.onDismiss,
  });

  final Recommendation rec;
  final VoidCallback onGo, onDismiss;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.moodColor(rec.accentLabel);
    final dark = AppColors.darkMode;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.alphaBlend(accent.withValues(alpha: dark ? .12 : .18),
            AppColors.surface.withValues(alpha: .96)),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: .6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: dark ? .35 : .6),
                ),
                child: Icon(rec.icon, color: AppColors.cream, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('خطوتك الجاية',
                        style: TextStyle(
                            color: AppColors.coral,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(rec.title,
                        style: TextStyle(
                            color: AppColors.cream,
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text('ليه ده؟ ${rec.reason}',
                    style: TextStyle(
                        color: AppColors.muted, fontSize: 13.5, height: 1.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(onPressed: onGo, child: Text(rec.cta)),
              TextButton(
                onPressed: onDismiss,
                child: Text('مش دلوقتي',
                    style: TextStyle(color: AppColors.muted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}