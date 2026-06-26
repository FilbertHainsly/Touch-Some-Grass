import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/timer_provider.dart';
import '../redeem/redeem_screen.dart';
import '../../core/theme.dart';
import '../../providers/shop_provider.dart';
import '../../models/shop_data.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  bool _isEditing = false;
  bool _isSaving = false;

  String _selectedEmoji = '🌿';
  static const List<String> _emojiOptions = [
    '👨‍💻',
    '☕',
    '🌿',
    '🦊',
    '🎮',
    '🎨',
    '📚',
    '🏃',
    '🧘',
    '🌸',
  ];

  final _roleOptions = [
    'Member',
    'Mahasiswa',
    'Karyawan',
    'Freelancer',
    'Pengajar',
    'Wirausaha',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  void _startEdit(String name, String role, String avatarEmoji) {
    _nameCtrl.text = name;
    _roleCtrl.text = role;
    _selectedEmoji = avatarEmoji;
    setState(() => _isEditing = true);
  }

  Future<void> _saveEdit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final uid = context.read<AuthProvider>().firebaseUser?.uid;
    if (uid != null) {
      await context.read<UserProvider>().updateProfile(
            uid,
            _nameCtrl.text.trim(),
            _roleCtrl.text.trim(),
            avatarEmoji: _selectedEmoji,
          );
    }

    if (mounted) {
      setState(() {
        _isEditing = false;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Profil berhasil diperbarui'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    }
  }

  void _cancelEdit() => setState(() => _isEditing = false);

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final timer = context.read<TimerProvider>();
              final user = context.read<UserProvider>();
              final auth = context.read<AuthProvider>();
              Navigator.pop(ctx);
              await timer.reset();
              user.clearUser();
              await auth.logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount() {
    final passwordCtrl = TextEditingController();
    bool isDeleting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (context, setStateDialog) {
        final authProvider = context.watch<AuthProvider>();

        return AlertDialog(
          title: const Text('Hapus Akun',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                  'Tindakan ini tidak bisa dibatalkan. Semua data riwayat fokus, poin, dan koleksi tanaman akan terhapus selamanya.\n\nMasukkan password untuk konfirmasi:'),
              const SizedBox(height: 16),
              TextField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                onChanged: (val) {
                  setStateDialog(() {}); // update button state
                },
              ),
              if (authProvider.errorMessage != null && isDeleting == false)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    authProvider.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                )
            ],
          ),
          actions: [
            TextButton(
              onPressed: isDeleting ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: (passwordCtrl.text.isEmpty || isDeleting)
                  ? null
                  : () async {
                      setStateDialog(() => isDeleting = true);
                      final auth = context.read<AuthProvider>();
                      final timer = context.read<TimerProvider>();
                      final user = context.read<UserProvider>();
                      final messenger = ScaffoldMessenger.of(context);
                      final nav = Navigator.of(ctx);
                      final success =
                          await auth.deleteAccount(passwordCtrl.text);

                      if (success) {
                        nav.pop();
                        await timer.reset();
                        user.clearUser();
                        messenger.showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Akun berhasil dihapus selamanya.')),
                        );
                      } else {
                        setStateDialog(() => isDeleting = false);
                      }
                    },
              child: isDeleting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Hapus Permanen'),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final authProvider = context.watch<AuthProvider>();
    final shopProvider = context.watch<ShopProvider>();
    final user = userProvider.user;

    CosmeticItem? activeFrame;
    if (shopProvider.activeFrame != null) {
      activeFrame = kCosmetics.firstWhere((c) => c.id == shopProvider.activeFrame, orElse: () => kCosmetics.first);
    }
    
    CosmeticItem? activeTitle;
    if (shopProvider.activeTitle != null) {
      activeTitle = kCosmetics.firstWhere((c) => c.id == shopProvider.activeTitle, orElse: () => kCosmetics.first);
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          if (!_isEditing && user != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () =>
                  _startEdit(user.name, user.role, user.avatarEmoji),
              tooltip: 'Edit Profil',
            ),
        ],
      ),
      body: userProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? const Center(child: Text('Data tidak ditemukan'))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // ─── Header ─────────────────────────────────────────
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryDarker,
                              AppColors.primaryLight
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
                        child: Column(
                          children: [
                            // ── Avatar Emoji ───────────────────────────────
                            Container(
                              width: 100, height: 100,
                              decoration: BoxDecoration(
                                color: activeFrame != null ? activeFrame.colorHint?.withOpacity(0.2) : AppColors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: activeFrame != null ? (activeFrame.colorHint ?? AppColors.white) : AppColors.white, 
                                    width: activeFrame != null ? 5 : 3),
                                boxShadow: [
                                  if (activeFrame != null)
                                    BoxShadow(
                                      color: (activeFrame.colorHint ?? Colors.black).withOpacity(0.5),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    )
                                  else
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.15),
                                      blurRadius: 12,
                                    ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    user.avatarEmoji.isNotEmpty ? user.avatarEmoji : '🌿',
                                    style: const TextStyle(fontSize: 44),
                                  ),
                                  if (activeFrame != null)
                                    Positioned(
                                      bottom: -5,
                                      child: Text(activeFrame.emoji, style: const TextStyle(fontSize: 24)),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              user.name,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (activeTitle != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  '${activeTitle.emoji} ${activeTitle.name}',
                                  style: TextStyle(
                                    color: activeTitle.colorHint ?? AppColors.white70,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(user.role,
                                  style: const TextStyle(
                                      color: AppColors.white70, fontSize: 13)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              authProvider.firebaseUser?.email ?? '',
                              style: const TextStyle(
                                  color: AppColors.white54, fontSize: 12),
                            ),
                          ],
                        ),
                      ),

                      // ─── Stats Card ──────────────────────────────────────
                      Transform.translate(
                        offset: const Offset(0, -20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _StatItem(
                                      label: 'Poin',
                                      value: '${user.points}',
                                      emoji: '⭐'),
                                  _divider(),
                                  _StatItem(
                                      label: 'Menit Fokus',
                                      value: '${user.totalFocusMinutes}',
                                      emoji: '⏱️'),
                                  _divider(),
                                  _StatItem(
                                      label: 'Jam Fokus',
                                      value: (user.totalFocusMinutes / 60)
                                          .toStringAsFixed(1),
                                      emoji: '🎯'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // ─── Form Edit ─────────────────────────────────
                            if (_isEditing) ...[
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const Text('Edit Profil',
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 16),

                                        // [BARU] Pemilih emoji horizontal
                                        const Text('Pilih Avatar',
                                            style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 8),
                                        SizedBox(
                                          height: 60,
                                          child: ListView.builder(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: _emojiOptions.length,
                                            itemBuilder: (_, i) {
                                              final emoji = _emojiOptions[i];
                                              final isSelected =
                                                  emoji == _selectedEmoji;
                                              return GestureDetector(
                                                onTap: () => setState(() =>
                                                    _selectedEmoji = emoji),
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                      milliseconds: 200),
                                                  margin: const EdgeInsets.only(
                                                      right: 10),
                                                  width: 52,
                                                  height: 52,
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? AppColors
                                                            .backgroundGreenLight
                                                        : Colors.grey.shade100,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: isSelected
                                                          ? const Color(
                                                              0xFF2E7D32)
                                                          : AppColors
                                                              .transparent,
                                                      width: 2.5,
                                                    ),
                                                  ),
                                                  child: Center(
                                                    child: Text(emoji,
                                                        style: const TextStyle(
                                                            fontSize: 26)),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 16),

                                        // Nama
                                        TextFormField(
                                          controller: _nameCtrl,
                                          decoration: const InputDecoration(
                                            labelText: 'Nama Lengkap',
                                            prefixIcon:
                                                Icon(Icons.person_outlined),
                                          ),
                                          validator: (v) =>
                                              v == null || v.trim().isEmpty
                                                  ? 'Nama tidak boleh kosong'
                                                  : null,
                                        ),
                                        const SizedBox(height: 14),

                                        // Role Dropdown
                                        DropdownButtonFormField<String>(
                                          initialValue: _roleOptions
                                                  .contains(_roleCtrl.text)
                                              ? _roleCtrl.text
                                              : _roleOptions.first,
                                          decoration: const InputDecoration(
                                            labelText: 'Role / Status',
                                            prefixIcon:
                                                Icon(Icons.work_outline),
                                          ),
                                          items: _roleOptions
                                              .map((r) => DropdownMenuItem(
                                                  value: r, child: Text(r)))
                                              .toList(),
                                          onChanged: (v) {
                                            if (v != null) _roleCtrl.text = v;
                                          },
                                        ),
                                        const SizedBox(height: 20),

                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: _cancelEdit,
                                                child: const Text('Batal'),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: ElevatedButton(
                                                onPressed: _isSaving
                                                    ? null
                                                    : _saveEdit,
                                                child: _isSaving
                                                    ? const SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child:
                                                            CircularProgressIndicator(
                                                          color:
                                                              AppColors.white,
                                                          strokeWidth: 2,
                                                        ),
                                                      )
                                                    : const Text('Simpan'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // ─── Info Display (view mode) ──────────────────
                            if (!_isEditing) ...[
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Informasi Akun',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15)),
                                      const SizedBox(height: 12),
                                      _InfoTile(
                                          icon: Icons.person_outlined,
                                          label: 'Nama',
                                          value: user.name),
                                      const Divider(),
                                      _InfoTile(
                                          icon: Icons.work_outline,
                                          label: 'Role',
                                          value: user.role),
                                      const Divider(),
                                      _InfoTile(
                                          icon: Icons.email_outlined,
                                          label: 'Email',
                                          value: authProvider
                                                  .firebaseUser?.email ??
                                              '-'),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // ─── Virtual Garden ────────────────────────────
                              if (shopProvider.ownedPlants.isNotEmpty) ...[
                                Row(
                                  children: [
                                    const Text('Virtual Garden', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                                      child: Text('${shopProvider.ownedPlants.toSet().length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Wrap(
                                      spacing: 16,
                                      runSpacing: 16,
                                      children: shopProvider.ownedPlants.toSet().map((pid) {
                                        final count = shopProvider.ownedPlants.where((id) => id == pid).length;
                                        final plant = kGachaPool.firstWhere((p) => p.id == pid, orElse: () => kGachaPool.first);
                                        Color glowColor = Colors.grey;
                                        switch (plant.rarity) {
                                          case Rarity.common: glowColor = Colors.grey; break;
                                          case Rarity.rare: glowColor = Colors.blue; break;
                                          case Rarity.epic: glowColor = Colors.purple; break;
                                          case Rarity.legendary: glowColor = Colors.amber; break;
                                        }
                                        return Tooltip(
                                          message: plant.name,
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: glowColor.withValues(alpha: 0.1),
                                              border: Border.all(color: glowColor.withValues(alpha: 0.5)),
                                            ),
                                            child: plant.imagePath != null
                                                ? ClipOval(
                                                    child: Image.asset(
                                                      plant.imagePath!,
                                                      width: 32,
                                                      height: 32,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  )
                                                : Text(plant.emoji, style: const TextStyle(fontSize: 32)),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // ─── [BARU] Tombol Katalog Tukar Poin ────────
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Text('🎁',
                                      style: TextStyle(fontSize: 20)),
                                  label: const Text(
                                    'Katalog Tukar Poin',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1976D2),
                                    foregroundColor: AppColors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RedeemScreen(),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // ─── Logout ─────────────────────────────────────
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.logout),
                                label: const Text('Logout',
                                    style: TextStyle(fontSize: 16)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                                onPressed: _confirmLogout,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // ─── Delete Account ─────────────────────────────
                            SizedBox(
                              width: double.infinity,
                              child: TextButton.icon(
                                icon: const Icon(Icons.delete_forever,
                                    color: Colors.red),
                                label: const Text('Hapus Akun',
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold)),
                                style: TextButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                                onPressed: _confirmDeleteAccount,
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Footer
                            Center(
                              child: Text(
                                '🌿 © 2026 TouchSomeGrass',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 11,
                                    height: 1.5),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _divider() =>
      Container(height: 40, width: 1, color: Colors.grey.shade200);
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────
class _StatItem extends StatelessWidget {
  final String label, value, emoji;
  const _StatItem(
      {required this.label, required this.value, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }
}
