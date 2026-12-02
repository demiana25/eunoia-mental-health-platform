import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/mood_garden.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final store = EunoiaStore.instance;

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth > 900;
          final stats = _reflectionCard();
          final charts = _problemCharts();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 42),
            children: [
              PageHeading(
                eyebrow: 'متابعة أسبوعك',
                title: 'تقييمي',
                subtitle: 'نظرة على يومياتك وتقدمك في المشاكل اللي بتتابعها.',
              ),
<<<<<<< Updated upstream
              child: Text(
                'ده ملخص لنشاطك واختياراتك. مش تشخيص أو قياس طبي لحالتك.',
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: AppColors.coral, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 14),
            MoodGarden(),
            const SizedBox(height: 14),
            RecentActivityCard(),
            const SizedBox(height: 14),
            if (wide)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5, child: stats),
                const SizedBox(width: 16),
                Expanded(flex: 8, child: charts),
              ])
            else ...[
              stats,
=======
>>>>>>> Stashed changes
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: AppColors.coral.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: AppColors.coral.withValues(alpha: .48)),
                ),
                child: Text(
                  'ده ملخص لنشاطك واختياراتك. مش تشخيص أو قياس طبي لحالتك.',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.coral,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              MoodGarden(),
              const SizedBox(height: 14),
              RecentActivityCard(),
              const SizedBox(height: 14),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: stats),
                    const SizedBox(width: 16),
                    Expanded(flex: 8, child: charts),
                  ],
                )
              else ...[
                stats,
                const SizedBox(height: 14),
                charts,
              ],
            ],
          );
        },
      );

  Widget _reflectionCard() {
    final now = DateTime.now();
    final recentSessions = store.chatSessions.where((session) {
      final date = DateTime.tryParse(session['createdAt'] ?? '');
      return date != null && now.difference(date).inDays < 7;
    }).length;
    final recentMoods = store.moods.where((mood) {
      final date = DateTime.tryParse(mood['date']?.toString() ?? '');
      return date != null && now.difference(date).inDays < 7;
    }).toList();
    final latestLabels = recentMoods.reversed
        .map((mood) => mood['label']?.toString() ?? '')
        .where((label) => label.isNotEmpty)
        .take(4)
        .toSet();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'مساحة فضفضة',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'جلسات احكي المسجلة · هذا الأسبوع',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  '$recentSessions',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 31,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'إزاي كانت المساحة مفيدة ليك الأسبوع ده؟',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final label in latestLabels.isEmpty
                  ? const ['لسه بجرب', 'رتّبت أفكاري', 'اخترت خطوة صغيرة']
                  : latestLabels)
                Chip(
                  label: Text(label),
                  side: BorderSide(color: AppColors.border),
                  backgroundColor: AppColors.rail,
                  labelStyle: TextStyle(color: AppColors.muted, fontSize: 11),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _problemCharts() => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تقدم المشاكل اللي سجلتيها',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            if (store.problemPlans.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  'لما تسجل مشكلة، هيظهر رسم تقدمها وموعد مراجعتها هنا.',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              ...store.problemPlans.reversed.map(_problemChart),
          ],
        ),
      );

  Widget _problemChart(Map<String, dynamic> problem) {
    final resolved = problem['status'] == 'resolved';
    final storedProgress = problem['progress'];
    final progress = resolved
        ? 100
        : (storedProgress is num ? storedProgress.toInt() : 0).clamp(0, 100);
    final start = DateTime.tryParse(problem['createdAt']?.toString() ?? '') ??
        DateTime.now();
    final due = DateTime.tryParse(problem['dueAt']?.toString() ?? '') ??
        start.add(const Duration(days: 7));
    // Keep the chart bounded even if old or imported data contains a bad date.
    final periodDays = due.difference(start).inDays.clamp(1, 7).toInt();
    final rawUpdates = problem['updates'];
    final updates = rawUpdates is List
        ? rawUpdates.whereType<Map>().toList(growable: false)
        : const <Map>[];
    final elapsedDays =
        DateTime.now().difference(start).inDays.clamp(0, periodDays);
    final last = updates.isEmpty ? null : updates.last;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.rail,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  problem['title']?.toString() ?? 'مشكلة',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.cream,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$progress%',
                style: TextStyle(
                  color: resolved ? const Color(0xFF8BBF96) : AppColors.gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress / 100,
            minHeight: 7,
            color: resolved ? const Color(0xFF8BBF96) : AppColors.gold,
            backgroundColor: AppColors.border,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int day = 0; day < periodDays; day++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 62 *
                                (_dayProgress(problem, day + 1, resolved) /
                                    100),
                            constraints: const BoxConstraints(minHeight: 8),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.gold.withValues(alpha: .2),
                                  blurRadius: 9,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'يوم ${day + 1}',
                            maxLines: 1,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  resolved
                      ? 'المشكلة اتحلت'
                      : 'اليوم $elapsedDays من $periodDays · مراجعة ${_date(due)}',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.muted, fontSize: 10),
                ),
              ),
              Text(
                '${updates.length} تحديث',
                style: TextStyle(color: AppColors.coral, fontSize: 10),
              ),
            ],
          ),
          if (last != null) ...[
            const SizedBox(height: 8),
            Text(
              'آخر تحديث: ${last['text']}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  int _dayProgress(Map<String, dynamic> problem, int day, bool resolved) {
    if (resolved) return 100;
    final start = DateTime.tryParse(problem['createdAt']?.toString() ?? '') ??
        DateTime.now();
    final rawUpdates = problem['updates'];
    final updates = rawUpdates is List
        ? rawUpdates.whereType<Map>().toList(growable: false)
        : const <Map>[];
    final cutoff = start.add(Duration(days: day));
    final count = updates.where((update) {
      final date = DateTime.tryParse(update['date']?.toString() ?? '');
      return date != null && !date.isAfter(cutoff);
    }).length;
    return (count * 20).clamp(0, 95);
  }

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';
}