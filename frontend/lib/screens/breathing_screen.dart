import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/cinematic_background.dart';
import '../widgets/eunoia_bear.dart';

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> {
  final AudioPlayer _player = AudioPlayer();
  Timer? _timer;
  Timer? _phaseTimer;
  int _duration = 60;
  int _remaining = 0;
  int _phase = 0;
  int _phaseSeconds = 4;
  bool _running = false;
  bool _soundPlaying = false;
  String? _selectedSound;

  static const _phaseNames = ['شهيق', 'ثبات', 'زفير'];
  static const _phaseLengths = [4, 2, 6];
  static const _sounds = [
    _SoundChoice('rain', 'رذاذ مطر', 'صوت مطر خفيف', Icons.grain_rounded),
    _SoundChoice('ocean', 'موج هادئ', 'إيقاع أمواج ناعم', Icons.waves_rounded),
    _SoundChoice(
        'tone', 'نغمة هادئة', 'طبقة موسيقية رقيقة', Icons.graphic_eq_rounded),
  ];

  Future<void> _playSound(String id) async {
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(id == 'tone' ? .24 : .42);
    await _player.play(AssetSource('audio/$id.wav'));
    if (mounted) setState(() => _soundPlaying = true);
  }

  Future<void> _chooseSound(String id) async {
    setState(() => _selectedSound = id);
    if (_soundPlaying || _running) {
      await _playSound(id);
    }
  }

  Future<void> _toggleSound() async {
    final sound = _selectedSound;
    if (sound == null) {
      _notice('اختار صوتًا من البطاقات أولًا.');
      return;
    }
    if (_soundPlaying) {
      await _player.pause();
      if (mounted) setState(() => _soundPlaying = false);
    } else {
      await _playSound(sound);
    }
  }

  Future<void> _start() async {
    if (_running) {
      _pause();
      return;
    }
    if (_remaining == 0) {
      _remaining = _duration;
      _phase = 0;
    }
    setState(() => _running = true);
    if (_selectedSound != null && !_soundPlaying) {
      await _playSound(_selectedSound!);
    }
    _nextPhase();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remaining <= 1) {
        timer.cancel();
        _phaseTimer?.cancel();
        await _player.stop();
        if (!mounted) return;
        setState(() {
          _remaining = 0;
          _running = false;
          _soundPlaying = false;
        });
        final store = EunoiaStore.instance;
        store.breathSessions++;
        await store.save();
        if (mounted) {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('خلص التمرين'),
              content: const Text('شكرًا إنك خصصت اللحظة دي لنفسك.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('تمام'),
                ),
              ],
            ),
          );
        }
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _nextPhase() {
    if (!_running) return;
    _phaseSeconds = _phaseLengths[_phase];
    setState(() {});
    _phaseTimer?.cancel();
    _phaseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_phaseSeconds > 1) {
        setState(() => _phaseSeconds--);
      } else {
        timer.cancel();
        _phase = (_phase + 1) % _phaseNames.length;
        _nextPhase();
      }
    });
  }

  Future<void> _pause() async {
    _timer?.cancel();
    _phaseTimer?.cancel();
    await _player.pause();
    if (mounted) {
      setState(() {
        _running = false;
        _soundPlaying = false;
      });
    }
  }

  void _setDuration(int value) {
    setState(() {
      _duration = value;
      _remaining = 0;
      _phase = 0;
      _phaseSeconds = 4;
    });
  }

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );

  @override
  void dispose() {
    _timer?.cancel();
    _phaseTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('لحظة هدوء ليك')),
        body: CinematicBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    Text('تنفّس على مهلك',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 32,
                            fontWeight: FontWeight.bold)),
                    Text(
                        'خد وقتك واتّبعي إيقاعًا مريحًا، من غير ما تجبري نفسك.',
                        textAlign: TextAlign.right,
                        style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 20),
                    _breathingPanel(),
                    const SizedBox(height: 18),
                    _soundPicker(),
                    const SizedBox(height: 14),
                    Text(
                      'خلي نفسك طبيعي ومريح. تقدر توقف في أي وقت لو حسّيت بدوخة أو ضيق.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _breathingPanel() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: .88),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.gold.withValues(alpha: .3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: .12),
              blurRadius: 40,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          children: [
            EunoiaBear(
              breathing: _running,
              count: '$_phaseSeconds',
              phase: _phase,
              phaseSeconds: _phaseSeconds,
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, .15),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Text(
                _running ? _phaseNames[_phase] : 'اختار المدة وابدأ',
                key: ValueKey('${_running}_$_phase'),
                style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 23,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 4),
            Text('شهيق ٤ ثوانٍ · ثبات ثانيتين · زفير ٦ ثوانٍ',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              children: [
                _durationChip(60, 'دقيقة واحدة'),
                _durationChip(120, 'دقيقتين'),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              _remaining == 0
                  ? 'جلسة هادئة لنفسك'
                  : 'باقي ${_remaining ~/ 60}:${(_remaining % 60).toString().padLeft(2, '0')}',
              style: TextStyle(color: AppColors.muted, fontSize: 15),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _start,
              icon: Icon(
                  _running ? Icons.pause_rounded : Icons.play_arrow_rounded),
              label: Text(_running
                  ? 'إيقاف مؤقت'
                  : _remaining > 0
                      ? 'كمّلي التمرين'
                      : 'ابدأ التمرين'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
              ),
            ),
          ],
        ),
      );

  Widget _durationChip(int value, String label) {
    final selected = _duration == value;
    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: _running ? null : (_) => _setDuration(value),
      selectedColor: AppColors.gold.withValues(alpha: .25),
      side: BorderSide(color: selected ? AppColors.gold : AppColors.border),
      labelStyle: TextStyle(color: selected ? AppColors.gold : AppColors.muted),
      showCheckmark: false,
    );
  }

  Widget _soundPicker() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: .8),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.spa_outlined, color: AppColors.gold),
                const SizedBox(width: 9),
                Text('اختار صوتًا يريحك',
                    style: TextStyle(
                        color: AppColors.cream,
                        fontWeight: FontWeight.bold,
                        fontSize: 17)),
                const Spacer(),
                TextButton.icon(
                  onPressed: _selectedSound == null ? null : _toggleSound,
                  icon: Icon(_soundPlaying
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline),
                  label: Text(_soundPlaying ? 'إيقاف الصوت' : 'معاينة'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, box) {
              final compact = box.maxWidth < 520;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _sounds
                    .map((sound) => SizedBox(
                          width: compact
                              ? (box.maxWidth - 10) / 2
                              : (box.maxWidth - 20) / 3,
                          child: _soundCard(sound),
                        ))
                    .toList(),
              );
            }),
            const SizedBox(height: 8),
            Text(
              _selectedSound == null
                  ? 'الصوت المختار يرافقك طوال التمرين.'
                  : 'الصوت المختار: ${_sounds.firstWhere((s) => s.id == _selectedSound).title} · ${_soundPlaying ? 'يعمل الآن' : 'متوقف مؤقتًا'}',
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      );

  Widget _soundCard(_SoundChoice sound) {
    final selected = _selectedSound == sound.id;
    return Semantics(
      button: true,
      selected: selected,
      label: '${sound.title}، ${sound.subtitle}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _chooseSound(sound.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 340),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.gold.withValues(alpha: .13)
                  : AppColors.rail.withValues(alpha: .72),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.gold : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: .23),
                        blurRadius: 20,
                      )
                    ]
                  : [],
            ),
            child: Row(
              children: [
                Icon(sound.icon,
                    color: selected ? AppColors.gold : AppColors.muted,
                    size: 24),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sound.title,
                          style: TextStyle(
                              color: AppColors.cream,
                              fontWeight: FontWeight.bold)),
                      Text(sound.subtitle,
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 11)),
                    ],
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded,
                      size: 18, color: AppColors.gold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SoundChoice {
  const _SoundChoice(this.id, this.title, this.subtitle, this.icon);
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}
