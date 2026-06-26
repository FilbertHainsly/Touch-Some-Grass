import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/shop_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/shop_data.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Toko & Gacha', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.black87,
        elevation: 1,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Text('⭐ ', style: TextStyle(fontSize: 16)),
                    Text(
                      '${user?.points ?? 0}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Gacha Bibit', icon: Icon(Icons.casino)),
            Tab(text: 'Kosmetik', icon: Icon(Icons.brush)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _GachaTab(),
          _CosmeticTab(),
        ],
      ),
    );
  }
}

// ─── Gacha Tab ───────────────────────────────────────────────────────────────

class _GachaTab extends StatefulWidget {
  const _GachaTab();

  @override
  State<_GachaTab> createState() => _GachaTabState();
}

class _GachaTabState extends State<_GachaTab> {
  bool _isPulling = false;
  VirtualPlant? _lastPulled;

  Future<void> _performPull() async {
    final userProvider = context.read<UserProvider>();
    final shopProvider = context.read<ShopProvider>();
    
    final currentPoints = userProvider.user?.points ?? 0;
    const cost = 100;
    
    if (currentPoints < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Poin tidak cukup untuk gacha!')),
      );
      return;
    }
    
    setState(() {
      _isPulling = true;
      _lastPulled = null;
    });
    
    // Simulate API delay & Animation
    await Future.delayed(const Duration(seconds: 2));
    
    // Deduct points from UserProvider (Hits Firestore to sync points)
    if (userProvider.user != null) {
      await userProvider.deductPoints(userProvider.user!.uid, cost);
    }
    
    if (!mounted) return;
    
    final pulled = await shopProvider.pullGacha();
    
    setState(() {
      _isPulling = false;
      _lastPulled = pulled;
    });
    
    _showPullResult(pulled);
  }
  
  void _showPullResult(VirtualPlant plant) {
    Color glowColor;
    switch (plant.rarity) {
      case Rarity.common: glowColor = Colors.grey; break;
      case Rarity.rare: glowColor = Colors.blue; break;
      case Rarity.epic: glowColor = Colors.purple; break;
      case Rarity.legendary: glowColor = Colors.amber; break;
    }
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Berhasil Pull!', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: glowColor.withValues(alpha: 0.5), blurRadius: 30, spreadRadius: 10)
                ],
              ),
              child: plant.imagePath != null
                  ? ClipOval(
                      child: Image.asset(
                        plant.imagePath!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Text(plant.emoji, style: const TextStyle(fontSize: 80)),
            ),
            const SizedBox(height: 20),
            Text(plant.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(
              plant.rarity.name.toUpperCase(), 
              style: TextStyle(color: glowColor, fontWeight: FontWeight.w900, letterSpacing: 2)
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keren!'),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Mystery Seed Gacha',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Dapatkan tanaman legendaris untuk menghiasi profilmu!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 40),
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: _isPulling ? 180 : 200,
            width: _isPulling ? 180 : 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: _isPulling ? 50 : 20,
                  spreadRadius: _isPulling ? 20 : 5,
                )
              ]
            ),
            child: _isPulling 
                ? const Center(child: CircularProgressIndicator())
                : const Center(child: Text('🎁', style: TextStyle(fontSize: 100))),
          ),
          const SizedBox(height: 50),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            onPressed: _isPulling ? null : _performPull,
            child: const Text('PULL (100 Poin)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ─── Cosmetic Tab ────────────────────────────────────────────────────────────

class _CosmeticTab extends StatelessWidget {
  const _CosmeticTab();

  @override
  Widget build(BuildContext context) {
    final shopProvider = context.watch<ShopProvider>();
    final frames = kCosmetics.where((c) => c.type == 'frame').toList();
    final titles = kCosmetics.where((c) => c.type == 'title').toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Avatar Frames', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: frames.length,
            itemBuilder: (ctx, i) => _CosmeticCard(item: frames[i], shop: shopProvider),
          ),
        ),
        const SizedBox(height: 30),
        const Text('Profile Titles', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: titles.length,
            itemBuilder: (ctx, i) => _CosmeticCard(item: titles[i], shop: shopProvider),
          ),
        ),
      ],
    );
  }
}

class _CosmeticCard extends StatelessWidget {
  final CosmeticItem item;
  final ShopProvider shop;

  const _CosmeticCard({required this.item, required this.shop});

  @override
  Widget build(BuildContext context) {
    final isOwned = shop.hasCosmetic(item.id, item.type);
    final isActive = (item.type == 'frame' && shop.activeFrame == item.id) || 
                     (item.type == 'title' && shop.activeTitle == item.id);

    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isActive ? Border.all(color: AppColors.primary, width: 3) : null,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(item.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          if (!isOwned) Text('⭐ ${item.cost}', style: const TextStyle(color: AppColors.textOrange)),
          const Spacer(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isActive ? Colors.grey : (isOwned ? AppColors.primary : AppColors.textOrange),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 36),
            ),
            onPressed: () {
              if (isActive) {
                shop.unequipCosmetic(item.type);
              } else if (isOwned) {
                shop.equipCosmetic(item.type, item.id);
              } else {
                final userProvider = context.read<UserProvider>();
                final currentPoints = userProvider.user?.points ?? 0;
                
                if (currentPoints < item.cost) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Poin tidak cukup!'))
                  );
                  return;
                }
                
                // Deduct points
                if (userProvider.user != null) {
                  userProvider.deductPoints(userProvider.user!.uid, item.cost);
                }
                
                // Buy logic
                shop.buyCosmetic(item);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Berhasil membeli ${item.name}!'))
                );
              }
            },
            child: Text(isActive ? 'Unequip' : (isOwned ? 'Equip' : 'Beli')),
          )
        ],
      ),
    );
  }
}
