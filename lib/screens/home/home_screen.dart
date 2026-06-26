import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/timer_provider.dart';
import 'youtube_player_screen.dart';
import '../../core/theme.dart';
import '../shop/shop_screen.dart' as shop;
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<Map<String, String>> _articles = [
    {'title': '5 Cara Menjaga Fokus Saat WFH', 'category': 'Produktivitas', 'emoji': '🧠', 'color': '0xFF1976D2', 'desc': 'Temukan cara efektif menjaga konsentrasi di rumah dengan teknik proven dari para ahli.'},
    {'title': 'Kenapa Istirahat Itu Penting?', 'category': 'Wellbeing', 'emoji': '😌', 'color': '0xFF388E3C', 'desc': 'Tubuh dan pikiran butuh jeda. Pelajari sains di balik pentingnya rest agar lebih produktif.'},
    {'title': 'Digital Detox 7 Hari', 'category': 'Lifestyle', 'emoji': '📵', 'color': '0xFF7B1FA2', 'desc': 'Panduan lengkap menjalankan detox digital selama seminggu untuk kesehatan mental yang lebih baik.'},
    {'title': 'Manfaat Berjalan Kaki 30 Menit', 'category': 'Kesehatan', 'emoji': '🚶', 'color': '0xFFE64A19', 'desc': 'Jalan kaki adalah olahraga paling accessible. Ketahui manfaat luar biasanya untuk tubuhmu.'},
    {'title': 'Teknik Pomodoro untuk Pemula', 'category': 'Produktivitas', 'emoji': '🍅', 'color': '0xFFF57F17', 'desc': 'Kelola waktu lebih baik dengan teknik Pomodoro yang terbukti meningkatkan produktivitas.'},
    {'title': 'Mindfulness dalam 5 Menit', 'category': 'Meditasi', 'emoji': '🧘', 'color': '0xFF00838F', 'desc': 'Kamu tidak perlu berjam-jam untuk meditasi. Pelajari mindfulness singkat yang powerful.'},
  ];

  static const List<Map<String, String>> _videos = [
    {'id': 'GQyWIur03aw', 'title': 'Reset Fokus 5 Menit', 'category': 'Fokus', 'duration': '05:00'},
    {'id': '5MgBikgcWnY', 'title': 'Motivasi Singkat untuk Memulai Hari', 'category': 'Mindset', 'duration': '18:22'},
    {'id': 'inpok4MKVLM', 'title': 'Meditasi 5 Menit untuk Melepas Lelah', 'category': 'Meditasi', 'duration': '05:00'},
    {'id': '5qap5aO4i9A', 'title': 'Lo-fi untuk kerja lebih lama', 'category': 'Ambient', 'duration': 'LIVE'},
  ];

  int _selectedVideoIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final timer = context.read<TimerProvider>();
      timer.addListener(_onTimerChanged);
      timer.setPointsAwarder((points, minutes) async {
        final uid = context.read<AuthProvider>().firebaseUser?.uid;
        if (uid != null) {
          await context.read<UserProvider>().addPoints(uid, points, minutes);
        }
      });
    });
  }

  void _onTimerChanged() {
    final timer = context.read<TimerProvider>();
    if (timer.showOverloadDialog && mounted) {
      timer.dismissOverloadDialog();
      _showOverloadAlertDialog();
    }
  }

  void _showOverloadAlertDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(children: [
            Text('⚠️', style: TextStyle(fontSize: 28)),
            SizedBox(width: 10),
            Flexible(child: Text('Kamu Sudah 3 Jam Fokus!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ]),
          content: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bekerja tanpa henti selama 3 jam dapat menurunkan produktivitas dan merusak kesehatan. Tubuhmu membutuhkan istirahat yang cukup.', style: TextStyle(height: 1.5)),
            SizedBox(height: 12),
            Text('🌿 Ambil jeda 20–30 menit sekarang.', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
          ]),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.self_improvement),
                label: const Text('Istirahat Sekarang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryDark, foregroundColor: AppColors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  Navigator.pop(ctx);
                  context.read<TimerProvider>().stop();
                },
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    context.read<TimerProvider>().removeListener(_onTimerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: CustomScrollView(
              slivers: [
            SliverAppBar(
              expandedHeight: 160,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primaryDarker,
              elevation: 0,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.primaryDarker, AppColors.primaryLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 60, 22, 22),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text('Selamat datang,', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.white70)),
                              const SizedBox(height: 2),
                              Text(user?.name ?? '...', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.white, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const shop.ShopScreen()));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.white.withValues(alpha: 0.3)),
                            ),
                            child: Row(children: [
                              const Text('⭐', style: TextStyle(fontSize: 15)),
                              const SizedBox(width: 6),
                              Text('${user?.points ?? 0} pts', style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatsRow(user: user),
                    const SizedBox(height: 20),

                    // ── Focus Timer Card ─────────────────────────────────────
                    const _FocusTimerCard(),
                    const SizedBox(height: 16),

                    // ── Music Player (Retro) ─────────────────────────────────
                    const _RetroMusicPlayer(),
                    const SizedBox(height: 24),

                    // ── Artikel ──────────────────────────────────────────────
                    const _SectionTitle(title: 'Bacaan Rekomendasi', subtitle: 'Tingkatkan wellbeing dengan bacaan singkat'),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _articles.length,
                        itemBuilder: (ctx, i) => _ArticleCard(article: _articles[i]),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ── Video Rekomendasi ─────────────────────────────────────
                    const _SectionTitle(title: 'Tontonan Rekomendasi', subtitle: 'Pilih video untuk fokus dan relaksasi'),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _videos.length,
                        itemBuilder: (ctx, i) => _VideoThumbnailCard(
                          video: _videos[i],
                          isSelected: i == _selectedVideoIndex,
                          onTap: () => setState(() => _selectedVideoIndex = i),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _YoutubeOpenCard(video: _videos[_selectedVideoIndex]),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
}
}

// ─── Stats Row ────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final dynamic user;
  const _StatsRow({this.user});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: _StatCard(label: 'Total Poin', value: '${user?.points ?? 0}', icon: '⭐', iconBg: AppColors.backgroundLightOrange, accent: AppColors.textOrange)),
      const SizedBox(width: 12),
      Expanded(child: _StatCard(label: 'Menit Fokus', value: '${user?.totalFocusMinutes ?? 0}', icon: '⏱️', iconBg: AppColors.backgroundLightBlue, accent: AppColors.textDarkBlue)),
      const SizedBox(width: 12),
      Expanded(child: _StatCard(label: 'Role', value: user?.role ?? '-', icon: '🏅', iconBg: AppColors.backgroundLightPurple, accent: AppColors.textDarkPurple)),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, icon;
  final Color iconBg, accent;
  const _StatCard({required this.label, required this.value, required this.icon, required this.iconBg, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.center,
          child: Text(icon, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(height: 10),
        Text(value, style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 18, height: 1.1), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w500), maxLines: 1),
      ]),
    );
  }
}

// ─── Focus Timer Card ─────────────────────────────────────────────────────────
class _FocusTimerCard extends StatelessWidget {
  const _FocusTimerCard();

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final theme = Theme.of(context);

    final isRunning = timer.state == TimerState.running;
    final isStopped = timer.state == TimerState.stopped;
    final isIdle = timer.state == TimerState.idle;
    final isRest = timer.isRestMode;

    // Warna ring
    final Color ringColor;
    final Color restRingColor = Colors.teal.shade500;
    if (isRest) {
      ringColor = restRingColor;
    } else {
      switch (timer.statusLabel) {
        case 'overload': ringColor = Colors.red.shade600; break;
        case 'long_break': ringColor = AppColors.primaryDarker; break;
        default: ringColor = AppColors.primary;
      }
    }

    final targetLabel = timer.formatTarget();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Header
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.backgroundGreenLight, borderRadius: BorderRadius.circular(12)),
              child: const Text('⏱️', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Focus Timer', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.1)),
                Text('Mulai sesi fokusmu hari ini', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              ]),
            ),
            if (timer.statusLabel == 'overload') ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                child: Text('OVERLOAD', style: TextStyle(color: Colors.red.shade700, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
            ],
            IconButton(
              icon: Icon(timer.isSoundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: Colors.grey.shade600),
              onPressed: () => context.read<TimerProvider>().toggleSound(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ]),

          // Session progress bar
          const SizedBox(height: 20),
          if (!isIdle) ...[
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Progres sesi', style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
              Text('${(timer.sessionProgress * 100).toInt()}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: timer.sessionProgress,
                backgroundColor: Colors.grey.shade100,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Ring + waktu
          Center(
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(
                width: 184,
                height: 184,
                child: CircularProgressIndicator(
                  value: timer.progress,
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                // Mode badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isRest ? Colors.teal.shade50 : AppColors.backgroundGreenLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isRest ? '😌 REST' : '🎯 FOKUS',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1, color: isRest ? Colors.teal.shade700 : AppColors.primaryDark),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  timer.formattedTime,
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 1.5, height: 1.0, color: isRest ? Colors.teal.shade700 : (timer.statusLabel == 'overload' ? Colors.red.shade700 : AppColors.primaryDarker)),
                ),
                const SizedBox(height: 4),
                Text(
                  isRest ? 'Sisa istirahat' : 'Sisa: $targetLabel',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // 20-20-2 info banner
          if (isRest) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.teal.shade200)),
              child: Row(children: [
                Text('👁️', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Istirahat Mata – Prinsip 20-20-2', style: TextStyle(color: Colors.teal.shade800, fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('Lihat benda sejauh 6 meter selama 20 detik untuk pulihkan matamu!', style: TextStyle(color: Colors.teal.shade700, fontSize: 11, height: 1.3)),
                ])),
              ]),
            ),
            const SizedBox(height: 12),
          ],

          // Target selector (hanya saat idle)
          if (isIdle) ...[
            Row(children: [
              const Text('🎯', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text('Target: $targetLabel', style: const TextStyle(fontSize: 13)),
            ]),
            Slider(
              value: timer.targetMinutes.toDouble(),
              min: 30,
              max: 480,
              label: targetLabel,
              activeColor: AppColors.primaryDark,
              onChanged: (val) => context.read<TimerProvider>().setTarget(val),
            ),
            // Pilihan cepat
            Wrap(
              spacing: 8,
              children: [
                {'label': '30m', 'min': 30.0},
                {'label': '1 jam', 'min': 60.0},
                {'label': '2 jam', 'min': 120.0},
                {'label': '4 jam', 'min': 240.0},
                {'label': '8 jam', 'min': 480.0},
              ].map((opt) {
                final min = opt['min'] as double;
                final isSelected = timer.targetMinutes == min.toInt();
                return ChoiceChip(
                  label: Text(opt['label'] as String),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(color: isSelected ? AppColors.white : null, fontSize: 12),
                  onSelected: (_) => context.read<TimerProvider>().setTarget(min),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 8),

          // Tombol kontrol
          Row(children: [
            if (isIdle || isStopped)
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                  label: Text(isStopped ? 'Lanjut' : 'Mulai', style: const TextStyle(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed: () => context.read<TimerProvider>().start(),
                ),
              ),
            if (isRunning)
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.pause_rounded, size: 22),
                  label: const Text('Pause', style: TextStyle(fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    side: const BorderSide(color: AppColors.primaryDark, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => context.read<TimerProvider>().stop(),
                ),
              ),
            if (isStopped || isRunning) ...[
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle_rounded, size: 22),
                  label: const Text('Selesai', style: TextStyle(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    final result = await context.read<TimerProvider>().finish();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('🎉 Sesi selesai! +${result['points']} poin diperoleh'),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ));
                    }
                  },
                ),
              ),
            ],
            if (isStopped) ...[
              const SizedBox(width: 6),
              Container(
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                child: IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: () => context.read<TimerProvider>().reset(), tooltip: 'Reset', color: Colors.grey.shade700),
              ),
            ],
          ]),

          // Status text
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              timer.state == TimerState.idle
                  ? '⚡ Pilih durasi & mulai sesi fokusmu'
                  : timer.isRestMode && timer.state == TimerState.running
                      ? '😌 Istirahat sebentar – matamu butuh jeda!'
                      : '+${timer.earnedPoints} poin terkumpul sejauh ini',
              textAlign: TextAlign.center,
              style: TextStyle(color: isRest ? Colors.teal.shade600 : AppColors.primaryDark, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Retro Music Player ───────────────────────────────────────────────────────
class _RetroMusicPlayer extends StatelessWidget {
  const _RetroMusicPlayer();

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final vibe = kMusicVibes[timer.selectedVibeIndex];
    final isPlaying = timer.isAudioPlaying;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkThemeBg1, AppColors.darkThemeBg2, AppColors.darkThemeBg3],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
              ),
              child: const Text('📻', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Radio Musik Fokus', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              Text(isPlaying ? '▶ Sedang diputar' : '■ Siap diputar', style: TextStyle(color: isPlaying ? AppColors.primary : AppColors.white54, fontSize: 11)),
            ]),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isPlaying ? AppColors.primary.withValues(alpha: 0.2) : AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isPlaying ? AppColors.primary : AppColors.white30),
              ),
              child: Text(isPlaying ? 'LIVE' : 'OFF', style: TextStyle(color: isPlaying ? AppColors.primary : AppColors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ]),

          const SizedBox(height: 20),

          // Now Playing
          Row(children: [
            // Vinyl disk animation placeholder
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.darkThemeBg3,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: Center(child: Text(vibe['emoji']!, style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(vibe['label']!, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 2),
              Text('Focus • Loop mode aktif', style: TextStyle(color: AppColors.white60, fontSize: 12)),
              const SizedBox(height: 6),
              // Equalizer bars (decorative)
              if (isPlaying)
                Row(children: List.generate(12, (i) {
                  final heights = [8.0, 14.0, 10.0, 18.0, 12.0, 20.0, 8.0, 16.0, 12.0, 10.0, 18.0, 14.0];
                  return Container(
                    width: 3,
                    height: heights[i % heights.length],
                    margin: const EdgeInsets.only(right: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }))
              else
                Text('Tekan ▶ untuk mulai', style: TextStyle(color: AppColors.white38, fontSize: 11)),
            ])),
            // Controls
            Column(children: [
              GestureDetector(
                onTap: () async {
                  if (isPlaying) {
                    await timer.pauseAudio();
                  } else {
                    await timer.playVibeStandalone(timer.selectedVibeIndex);
                  }
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 12)],
                  ),
                  child: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: AppColors.white, size: 28),
                ),
              ),
            ]),
          ]),

          const SizedBox(height: 20),

          // Vibe selector
          const Text('PILIH VIBE', style: TextStyle(color: AppColors.white38, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: kMusicVibes.length,
              itemBuilder: (ctx, i) {
                final v = kMusicVibes[i];
                final isSelected = i == timer.selectedVibeIndex;
                return GestureDetector(
                  onTap: () async {
                    if (isSelected && isPlaying) {
                      await timer.pauseAudio();
                    } else {
                      await timer.playVibeStandalone(i);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 76,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary.withValues(alpha: 0.2) : AppColors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.white24,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(v['emoji']!, style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 2),
                      Text(v['label']!, style: TextStyle(color: isSelected ? AppColors.primary : AppColors.white60, fontSize: 10, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    ]),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Video Thumbnail Card ─────────────────────────────────────────────────────
class _VideoThumbnailCard extends StatelessWidget {
  final Map<String, String> video;
  final bool isSelected;
  final VoidCallback onTap;
  const _VideoThumbnailCard({required this.video, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? AppColors.primaryDark : AppColors.transparent, width: 2),
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(children: [
            Image.network(
              'https://img.youtube.com/vi/${video['id']!}/hqdefault.jpg',
              height: 140, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 140, color: AppColors.backgroundGreenLight, alignment: Alignment.center, child: const Icon(Icons.play_circle_fill, color: AppColors.primaryDark, size: 40)),
            ),
            Positioned.fill(child: Container(color: AppColors.black.withValues(alpha: 0.25))),
            Positioned(left: 8, top: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: AppColors.black54, borderRadius: BorderRadius.circular(20)),
              child: Text(video['category']!, style: const TextStyle(color: AppColors.white, fontSize: 9, fontWeight: FontWeight.w600)),
            )),
            Positioned(right: 8, bottom: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: AppColors.black54, borderRadius: BorderRadius.circular(20)),
              child: Text(video['duration']!, style: const TextStyle(color: AppColors.white, fontSize: 9, fontWeight: FontWeight.w600)),
            )),
            if (isSelected) Positioned(right: 8, top: 8, child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: AppColors.primaryDark, shape: BoxShape.circle),
              child: const Icon(Icons.check, color: AppColors.white, size: 12),
            )),
            Positioned.fill(child: Center(child: Icon(Icons.play_circle_outline, color: AppColors.white.withValues(alpha: 0.85), size: 36))),
          ]),
        ),
      ),
    );
  }
}

// ─── YouTube Open Card ────────────────────────────────────────────────────────
class _YoutubeOpenCard extends StatelessWidget {
  final Map<String, String> video;
  const _YoutubeOpenCard({required this.video});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              'https://img.youtube.com/vi/${video['id']!}/default.jpg',
              width: 80, height: 55, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 80, height: 55, color: AppColors.backgroundGreenLight, child: const Icon(Icons.play_circle_fill, color: AppColors.primaryDark)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(video['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text('${video['category']} • ${video['duration']}', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
          ])),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => YoutubePlayerScreen(
                    videoId: video['id']!,
                    title: video['title']!,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600, foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.play_arrow, size: 16),
              SizedBox(width: 4),
              Text('Lihat', style: TextStyle(fontSize: 12)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ─── Section Title ────────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const _SectionTitle({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.2, color: AppColors.primaryDarker)),
      if (subtitle != null) ...[
        const SizedBox(height: 4),
        Text(subtitle!, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
      ],
    ]);
  }
}

// ─── Article Card ─────────────────────────────────────────────────────────────
class _ArticleCard extends StatelessWidget {
  final Map<String, String> article;
  const _ArticleCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(article['color']!));
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(article['title']!),
              content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                  child: Text(article['category']!, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 14),
                Text(article['desc']!, style: const TextStyle(height: 1.5)),
              ]),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 46, height: 46,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: Text(article['emoji']!, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(article['category']!, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(article['title']!, style: const TextStyle(color: AppColors.primaryDarker, fontWeight: FontWeight.w700, fontSize: 13, height: 1.3), maxLines: 3, overflow: TextOverflow.ellipsis),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
