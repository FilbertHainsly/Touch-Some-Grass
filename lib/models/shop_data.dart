import 'package:flutter/material.dart';

enum Rarity { common, rare, epic, legendary }

class VirtualPlant {
  final String id;
  final String name;
  final Rarity rarity;
  final String emoji;
  final String? imagePath;
  final double dropRate; // out of 100

  const VirtualPlant({
    required this.id,
    required this.name,
    required this.rarity,
    required this.emoji,
    this.imagePath,
    required this.dropRate,
  });
}

class CosmeticItem {
  final String id;
  final String name;
  final int cost;
  final String emoji;
  final String type; // 'frame' or 'title'
  final Color? colorHint;

  const CosmeticItem({
    required this.id,
    required this.name,
    required this.cost,
    required this.emoji,
    required this.type,
    this.colorHint,
  });
}

// ─── Gacha Pool (Virtual Plants) ─────────────────────────────────────────────
const List<VirtualPlant> kGachaPool = [
  VirtualPlant(
      id: 'p1',
      name: 'Rumput Biasa',
      rarity: Rarity.common,
      emoji: '🌱',
      dropRate: 50.0),
  VirtualPlant(
      id: 'p2',
      name: 'Kaktus Mini',
      rarity: Rarity.common,
      emoji: '🌵',
      dropRate: 30.0),
  VirtualPlant(
      id: 'p3',
      name: 'Bunga Matahari',
      rarity: Rarity.rare,
      emoji: '🌻',
      dropRate: 10.0),
  VirtualPlant(
      id: 'p4',
      name: 'Jamur Hutan',
      rarity: Rarity.rare,
      emoji: '🍄',
      dropRate: 7.0),
  VirtualPlant(
      id: 'p5',
      name: 'Mawar Merah',
      rarity: Rarity.epic,
      emoji: '🌹',
      dropRate: 2.5),
  VirtualPlant(
      id: 'p6',
      name: 'Bonsai Kuno',
      rarity: Rarity.epic,
      emoji: '🪴',
      dropRate: 0.4),
  VirtualPlant(
      id: 'p7',
      name: 'Teratai Kristal',
      rarity: Rarity.legendary,
      emoji: '🪷',
      dropRate: 1.5),
  VirtualPlant(
      id: 'p8',
      name: 'Bolu Ketan',
      rarity: Rarity.legendary,
      emoji: '🍰',
      imagePath: 'assets/images/meme/boluketan.png',
      dropRate: 1.5),
  VirtualPlant(
      id: 'p9',
      name: 'Pohon Dunia',
      rarity: Rarity.legendary,
      emoji: '🌳',
      dropRate: 1.5),
];

// ─── Cosmetics (Frames & Titles) ─────────────────────────────────────────────
const List<CosmeticItem> kCosmetics = [
  // Frames
  CosmeticItem(
      id: 'f_wood',
      name: 'Wooden Frame',
      cost: 100,
      emoji: '🪵',
      type: 'frame',
      colorHint: Colors.brown),
  CosmeticItem(
      id: 'f_silver',
      name: 'Silver Frame',
      cost: 500,
      emoji: '🥈',
      type: 'frame',
      colorHint: Colors.grey),
  CosmeticItem(
      id: 'f_gold',
      name: 'Golden Frame',
      cost: 1500,
      emoji: '🥇',
      type: 'frame',
      colorHint: Colors.amber),
  CosmeticItem(
      id: 'f_fire',
      name: 'Fire Aura',
      cost: 3000,
      emoji: '🔥',
      type: 'frame',
      colorHint: Colors.deepOrange),
  CosmeticItem(
      id: 'f_magic',
      name: 'Mystic Aura',
      cost: 5000,
      emoji: '✨',
      type: 'frame',
      colorHint: Colors.purpleAccent),

  // Titles
  CosmeticItem(
      id: 't_novice',
      name: 'Novice Toucher',
      cost: 50,
      emoji: '🌱',
      type: 'title',
      colorHint: Colors.green),
  CosmeticItem(
      id: 't_focused',
      name: 'Master of Focus',
      cost: 1000,
      emoji: '🧠',
      type: 'title',
      colorHint: Colors.blueAccent),
  CosmeticItem(
      id: 't_druid',
      name: 'Forest Druid',
      cost: 2500,
      emoji: '🦌',
      type: 'title',
      colorHint: Colors.teal),
  CosmeticItem(
      id: 't_legend',
      name: 'The Legend',
      cost: 10000,
      emoji: '👑',
      type: 'title',
      colorHint: Colors.amberAccent),
];
