import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/cinematic_background.dart';

enum TensionArea { head, jaw, shoulders, chest, stomach, back }

class _Exercise {
  const _Exercise(this.title, this.duration, this.steps, this.note);
  final String title;
  final int duration;
  final List<String> steps;
  final String note;
}

// Local sample content keeps the UI usable while the exercise JSON/API is being prepared.
const Map<TensionArea, _Exercise> _sampleExercises = {
  TensionArea.head: _Exercise('إراحة الرأس', 3, [
    'اجلس في وضع مريح، وسيب فكك مرتاح.',
    'غمّض عينيك لو ده مريح ليك، وخد شهيق هادي.',
    'مع الزفير، سيب عضلات وجهك تهدى. كرر بهدوء.',
  ], 'خد وقتك، ومش لازم تغيّر إحساسك دلوقتي.'),
  TensionArea.jaw: _Exercise('إرخاء الفك والكتفين', 3, [
    'ارفع كتافك ناحية ودانك ٥ ثواني، وبعدين سيبهم ينزلوا براحة.',
    'سيب مسافة بسيطة بين أسنانك، وخلي لسانك مرتاح.',
    'كرر الحركة ٦ مرات مع نفس هادي.',
  ], 'لو حسيت بأي ألم، وقف التمرين وخد راحتك.'),
  TensionArea.shoulders: _Exercise('إرخاء الكتفين', 3, [
    'ارفع كتافك ناحية ودانك ٥ ثواني.',
    'سيب كتافك ينزلوا براحة مع الزفير.',
    'كرر الحركة ٦ مرات مع نفس هادي.',
  ], 'خلي الحركة بسيطة ومريحة ليك.'),
  TensionArea.chest: _Exercise('تنفّس مريح للصدر', 3, [
    'حط إيدك على بطنك وخد شهيق هادي من مناخيرك.',
    'طلّع النفس براحة وببطء أكتر من الشهيق.',
    'كرر من غير ما تجبر نفسك على نفس عميق.',
  ], 'لو التوتر مصحوب بألم صدر أو صعوبة تنفس، اطلب مساعدة طبية.'),
  TensionArea.stomach: _Exercise('تهدئة البطن', 3, [
    'اقعد براحة وحط إيدك على بطنك.',
    'لاحظ حركة بطنك الطبيعية مع النفس من غير ما تغيرها.',
    'مع كل زفير، سيب بطنك ترتاح شوية.',
  ], 'خد نفس طبيعي ومريح.'),
  TensionArea.back: _Exercise('إراحة الظهر', 3, [
    'اقعد وظهرك مسنود ورجليك على الأرض.',
    'لف كتافك لورا ببطء، وبعدها ارخيهم.',
    'كرر الحركة ٥ مرات من غير شد أو ألم.',
  ], 'وقف لو الحركة سببت لك ألم.'),
};

const Map<TensionArea, String> _areaLabels = {
  TensionArea.head: 'الرأس',
  TensionArea.jaw: 'الفك',
  TensionArea.shoulders: 'الكتفين',
  TensionArea.chest: 'الصدر',
  TensionArea.stomach: 'المعدة',
  TensionArea.back: 'الظهر',
};

class TensionReliefScreen extends StatefulWidget {
  const TensionReliefScreen({super.key});

  @override
  State<TensionReliefScreen> createState() => _TensionReliefScreenState();
}

class _TensionReliefScreenState extends State<TensionReliefScreen> {
  TensionArea _area = TensionArea.shoulders;
  int _severity = 3;
  bool _inExercise = false;
  bool _paused = false;
  int _secondsLeft = 180;
  int _stepIndex = 0;
  Timer? _timer;

  _Exercise get _exercise => _sampleExercises[_area]!;

  void _selectArea(TensionArea area) => setState(() => _area = area);

  void _startExercise() {
    setState(() {
      _inExercise = true;
      _paused = false;
      _secondsLeft = _exercise.duration * 60;
      _stepIndex = 0;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _paused) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _endExercise() {
    _timer?.cancel();
    setState(() {
      _inExercise = false;
      _paused = false;
    });
  }

  void _backToSelection() {
    _timer?.cancel();
    setState(() {
      _inExercise = false;
      _paused = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.rail,
          foregroundColor: AppColors.cream,
          leading: IconButton(
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_back),
            onPressed: _inExercise
                ? _backToSelection
                : () => Navigator.maybePop(context),
          ),
          title: const Text('تخفيف التوتر'),
        ),
        body: CinematicBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: _inExercise ? _buildExercise() : _buildSelection(),
              ),
            ),
          ),
        ),
      );

  Widget _buildSelection() => LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
            children: [
              _selectionControls(),
              const SizedBox(height: 18),
              _bodyMap(height: 390),
            ],
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
          child: SizedBox(
            height: 620,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: _bodyMap(height: 600)),
                const SizedBox(width: 22),
                Expanded(flex: 6, child: _selectionControls()),
              ],
            ),
          ),
        );
      });

  Widget _selectionControls() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('فين حاسس بالتوتر دلوقتي؟', textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.gold, fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('اختار المكان الأقرب لإحساسك، وبعدها اختار شدته.', textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.muted, height: 1.7)),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 6,
            children: TensionArea.values.map((area) => ChoiceChip(
              label: Text(_areaLabels[area]!),
              selected: _area == area,
              onSelected: (_) => _selectArea(area),
              selectedColor: AppColors.gold,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(color: _area == area ? AppColors.background : AppColors.cream, fontWeight: FontWeight.w700),
              side: BorderSide(color: AppColors.border),
            )).toList(),
          ),
          const SizedBox(height: 12),
          Text('قد إيه؟', textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.cream, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              for (var value = 1; value <= 5; value++)
                Expanded(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChip(
                    label: SizedBox(width: double.infinity, child: Text('$value', textAlign: TextAlign.center)),
                    selected: _severity == value,
                    onSelected: (_) => setState(() => _severity = value),
                    selectedColor: AppColors.coral,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(color: _severity == value ? AppColors.background : AppColors.cream, fontWeight: FontWeight.bold),
                  ),
                )),
            ],
          ),
          const SizedBox(height: 10),
          _recommendationCard(compact: true),
        ],
      );

  Widget _bodyMap({double height = 390}) => Container(
        height: height,
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.border)),
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          final h = box.maxHeight;
          final activeAlpha = .20 + (_severity * .11);
          Widget marker(TensionArea area, double x, double y, {double size = 30}) => Positioned(
            left: w * x - size / 2,
            top: h * y - size / 2,
            child: GestureDetector(
              onTap: () => _selectArea(area),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: size, height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _area == area ? AppColors.gold.withValues(alpha: activeAlpha) : Colors.transparent,
                  border: Border.all(color: _area == area ? AppColors.gold : AppColors.muted.withValues(alpha: .7), width: _area == area ? 2 : 1.5),
                  boxShadow: _area == area ? [BoxShadow(color: AppColors.gold.withValues(alpha: activeAlpha), blurRadius: 25 + _severity * 3, spreadRadius: _severity.toDouble())] : [],
                ),
                child: Center(child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: _area == area ? AppColors.gold : AppColors.muted))),
              ),
            ),
          );
          return Stack(children: [
            Center(child: CustomPaint(size: Size(w * .70, h * .92), painter: _BodyPainter())),
            marker(TensionArea.head, .50, .15, size: 38),
            marker(TensionArea.jaw, .50, .26, size: 32),
            marker(TensionArea.shoulders, .36, .34),
            marker(TensionArea.shoulders, .64, .34),
            marker(TensionArea.chest, .50, .45),
            marker(TensionArea.stomach, .50, .59),
            marker(TensionArea.back, .50, .73),
            Positioned(bottom: 12, left: 0, right: 0, child: Text('اضغط على مكان التوتر في الرسم', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12))),
          ]);
        }),
      );

  Widget _recommendationCard({bool compact = false}) => Container(
        padding: EdgeInsets.all(compact ? 14 : 20),
        decoration: BoxDecoration(color: AppColors.rail, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('اقتراح للـ${_areaLabels[_area]} · ${_exercise.duration} دقايق', textAlign: TextAlign.right, style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(_exercise.title, textAlign: TextAlign.right, style: TextStyle(color: AppColors.gold, fontSize: compact ? 18 : 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(_exercise.steps.first, textAlign: TextAlign.right, style: TextStyle(color: AppColors.muted, height: 1.8)),
          const SizedBox(height: 16),
          FilledButton(onPressed: _startExercise, style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.background, padding: EdgeInsets.symmetric(vertical: compact ? 10 : 14)), child: const Text('ابدأ التمرين')),
          const SizedBox(height: 10),
          Text('ده اقتراح استرشادي، وتقدر توقف في أي وقت.', textAlign: TextAlign.right, style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ]),
      );

  Widget _buildExercise() {
    final complete = _secondsLeft == 0;
    final step = _exercise.steps[_stepIndex];
    final time = '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_secondsLeft % 60).toString().padLeft(2, '0')}';
    return ListView(padding: const EdgeInsets.all(22), children: [
      Text(_exercise.title, textAlign: TextAlign.right, style: TextStyle(color: AppColors.gold, fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text('تمرين مناسب لمنطقة ${_areaLabels[_area]}', textAlign: TextAlign.right, style: TextStyle(color: AppColors.muted)),
      const SizedBox(height: 34),
      Center(child: SizedBox(width: 210, height: 210, child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(child: CircularProgressIndicator(value: complete ? 1 : _secondsLeft / (_exercise.duration * 60), strokeWidth: 8, color: AppColors.gold, backgroundColor: AppColors.border)),
        Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.self_improvement, color: AppColors.gold, size: 48), const SizedBox(height: 8), Text(complete ? 'خلصت' : time, style: TextStyle(color: AppColors.cream, fontSize: 30, fontWeight: FontWeight.bold))]),
      ]))),
      const SizedBox(height: 28),
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)), child: Column(children: [
        Text(complete ? 'أحسنت، خلصت التمرين' : 'الخطوة ${_stepIndex + 1} من ${_exercise.steps.length}', style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(complete ? 'خد لحظة ولاحظ إحساسك دلوقتي.' : step, textAlign: TextAlign.center, style: TextStyle(color: AppColors.cream, fontSize: 19, height: 1.8)),
        const SizedBox(height: 12),
        Text(_exercise.note, textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.6)),
        if (!complete) TextButton(onPressed: () => setState(() => _stepIndex = (_stepIndex + 1) % _exercise.steps.length), child: Text('الخطوة التالية', style: TextStyle(color: AppColors.gold))),
      ])),
      const SizedBox(height: 20),
      if (!complete) OutlinedButton.icon(onPressed: () => setState(() => _paused = !_paused), icon: Icon(_paused ? Icons.play_arrow : Icons.pause), label: Text(_paused ? 'استكمال' : 'إيقاف مؤقت')),
      const SizedBox(height: 8),
      FilledButton(onPressed: _endExercise, style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.background), child: Text(complete ? 'إنهاء' : 'إنهاء التمرين')),
    ]);
  }
}

class _BodyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = AppColors.gold.withValues(alpha: .34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    final fill = Paint()..color = AppColors.gold.withValues(alpha: .12);
    final cx = size.width / 2;
    final head = Offset(cx, size.height * .15);
    final headRadius = size.width * .12;
    canvas.drawCircle(head, headRadius, fill);
    canvas.drawCircle(head, headRadius, outline);

    // Simple upright boy pictogram, matching the reference silhouette.
    final torso = Path()
      ..moveTo(cx - size.width * .16, size.height * .31)
      ..quadraticBezierTo(cx - size.width * .11, size.height * .27,
          cx - size.width * .055, size.height * .29)
      ..lineTo(cx + size.width * .055, size.height * .29)
      ..quadraticBezierTo(cx + size.width * .11, size.height * .27,
          cx + size.width * .16, size.height * .31)
      ..lineTo(cx + size.width * .21, size.height * .68)
      ..lineTo(cx + size.width * .085, size.height * .72)
      ..lineTo(cx - size.width * .085, size.height * .72)
      ..lineTo(cx - size.width * .21, size.height * .68)
      ..close();
    canvas.drawPath(torso, fill);
    canvas.drawPath(torso, outline);

    final armPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .095
      ..strokeCap = StrokeCap.round;
    final armOutline = Paint()
      ..color = AppColors.gold.withValues(alpha: .34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .095 + 2
      ..strokeCap = StrokeCap.round;
    for (final side in [-1.0, 1.0]) {
      final arm = Path()
        ..moveTo(cx + side * size.width * .16, size.height * .34)
        ..lineTo(cx + side * size.width * .30, size.height * .65);
      canvas.drawPath(arm, armOutline);
      canvas.drawPath(arm, armPaint);
    }

    for (final side in [-1.0, 1.0]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          cx + side * size.width * .19 - size.width * .065,
          size.height * .69,
          cx + side * size.width * .19 + size.width * .065,
          size.height * .98,
        ),
        Radius.circular(size.width * .055),
      );
      canvas.drawRRect(leg, fill);
      canvas.drawRRect(leg, outline);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
