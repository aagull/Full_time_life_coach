// ─────────────────────────────────────────────────────────────────────────────
//  workouts_tab.dart   –  lib/workouts_tab.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

// ─── Renk Paleti ─────────────────────────────────────────────────────────────
class _C {
  static const accent = Color(0xFFF9D892);
  static const accent2 = Color(0xFFE3738C);
  static const willow = Color(0xFFBFCC6B);
  static const muted = Color(0xFF90908E);
  static const textLight = Color(0xFFF5EDD8);
  static const cardBg = Color(0x33FFFFFF);
  static const cardBorder = Color(0x55FFFFFF);
  static const activeBg = Color(0x2266FF77);
  static const activeBrd = Color(0xFF66FF77);
}

// ─────────────────────────────────────────────────────────────────────────────
//  VERİ MODELLERİ
// ─────────────────────────────────────────────────────────────────────────────
class WCategory {
  final String id, title, emoji, description;
  final List<WSubCategory> subs;
  const WCategory({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.subs,
  });
}

class WSubCategory {
  final String id, title, emoji;
  final List<WMove> moves;
  final Map<int, List<WMove>>? movesByLevel;
  const WSubCategory({
    required this.id,
    required this.title,
    required this.emoji,
    required this.moves,
    this.movesByLevel,
  });
  List<WMove> movesForLevel(int level) => movesByLevel?[level] ?? moves;
}

class WMove {
  final String id, name, targetMuscles, description, videoUrl, gifAsset;
  final String muscleAsset;
  final String reps;
  const WMove({
    required this.id,
    required this.name,
    required this.targetMuscles,
    required this.description,
    required this.videoUrl,
    required this.gifAsset,
    this.muscleAsset = '',
    this.reps = '',
  });
}

class DifficultyInfo {
  final int level, sets, restSeconds;
  final String label, movesType;
  const DifficultyInfo({
    required this.level,
    required this.sets,
    required this.restSeconds,
    required this.label,
    required this.movesType,
  });
}

const _difficulties = [
  DifficultyInfo(
    level: 1,
    sets: 2,
    restSeconds: 75,
    label: 'Başlangıç',
    movesType: 'Temel',
  ),
  DifficultyInfo(
    level: 2,
    sets: 2,
    restSeconds: 60,
    label: 'Orta-Alt',
    movesType: 'Temel+Bileşik',
  ),
  DifficultyInfo(
    level: 3,
    sets: 3,
    restSeconds: 45,
    label: 'Orta',
    movesType: 'Bileşik',
  ),
  DifficultyInfo(
    level: 4,
    sets: 4,
    restSeconds: 30,
    label: 'Orta-Üst',
    movesType: 'Patlayıcı+Bileşik',
  ),
  DifficultyInfo(
    level: 5,
    sets: 4,
    restSeconds: 20,
    label: 'İleri',
    movesType: 'Patlayıcı',
  ),
];

// ─── Veri ────────────────────────────────────────────────────────────────────
const _kCategories = [
  WCategory(
    id: 'fitness_home',
    title: 'Fitness – Ev',
    emoji: 'assets/icons/ic_cat_home.png',
    description: 'Ekipman gerektirmeyen ev antrenmanları',
    subs: [
      WSubCategory(
        id: 'fh_upper',
        title: 'Kol ve Göğüs',
        emoji: 'assets/icons/ic_sub_upper.png',
        moves: const [],
        movesByLevel: {
          1: [
            WMove(
              id: 'yj_ug1',
              name: 'Yıldız Sıçrayışı',
              reps: '30 sn',
              targetMuscles: 'Tüm Vücut, Isınma',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat. Ritmik ve hızlı yap.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'incline1',
              name: 'İncline Şınav',
              reps: '12x',
              targetMuscles: 'Alt Göğüs, Triceps',
              description:
                  'Elleri yüksek bir yüzeye koy (sandalye, sehpa). Gövde eğimli şınav yap.',
              videoUrl: 'https://youtube.com/watch?v=cfns5QLCVMU',
              gifAsset: 'assets/moves/incline_push.mp4',
            ),
            WMove(
              id: 'boks1',
              name: 'Boks Şınavı',
              reps: '6x',
              targetMuscles: 'İç Göğüs, Triceps',
              description:
                  'Normal şınav pozisyonu, ama eller birbirine daha yakın. Triceps ağırlıklı çalışır.',
              videoUrl: 'https://youtube.com/watch?v=J0DXZ_RJmQo',
              gifAsset: 'assets/moves/boks.mp4',
            ),
            WMove(
              id: 'sinav1',
              name: 'Şınav',
              reps: '6x',
              targetMuscles: 'Orta Göğüs, Ön Omuz, Triceps',
              description:
                  'Elleri omuz genişliğinde, vücudu düz tutarak göğsü yere indirip kaldır.',
              videoUrl: 'https://youtube.com/watch?v=IODxDxX7oi4',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'kobra_ug1',
              name: 'Kobra Gerinmesi',
              reps: 'Son set',
              targetMuscles: 'Karın ve Göğüs Esnetme',
              description:
                  'Yüz üstü yat, elleri göğüs yanına koy ve üst gövdeyi yavaşça kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_ug1',
              name: 'Çocuk Duruşu',
              reps: 'Son set',
              targetMuscles: 'Sırt Esnetme',
              description:
                  'Diz üstü çök, gövdeni öne eğerek elleri uzat. Alnı yere değdir.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          2: [
            WMove(
              id: 'yj_ug2',
              name: 'Yıldız Sıçrayışı',
              reps: '30 sn',
              targetMuscles: 'Tüm Vücut, Isınma',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'incline2',
              name: 'İncline Şınav',
              reps: '12x',
              targetMuscles: 'Alt Göğüs, Triceps',
              description:
                  'Elleri yüksek bir yüzeye koy. Gövde eğimli şınav yap.',
              videoUrl: 'https://youtube.com/watch?v=cfns5QLCVMU',
              gifAsset: 'assets/moves/incline_push.mp4',
            ),
            WMove(
              id: 'sinav2',
              name: 'Şınav',
              reps: '10x',
              targetMuscles: 'Orta Göğüs, Ön Omuz, Triceps',
              description:
                  'Elleri omuz genişliğinde, vücudu düz tutarak göğsü yere indirip kaldır.',
              videoUrl: 'https://youtube.com/watch?v=IODxDxX7oi4',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'wide2',
              name: 'Geniş Kol Şınavı',
              reps: '10x',
              targetMuscles: 'Dış Göğüs',
              description:
                  'Elleri omuzdan geniş açarak yapılan şınav. Dış göğsü daha fazla çalıştırır.',
              videoUrl: 'https://youtube.com/watch?v=kBlxsmqMkrw',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'kobra_ug2',
              name: 'Kobra Gerinmesi',
              reps: 'Son set',
              targetMuscles: 'Karın ve Göğüs Esnetme',
              description:
                  'Yüz üstü yat, elleri göğüs yanına koy ve üst gövdeyi yavaşça kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_ug2',
              name: 'Çocuk Duruşu',
              reps: 'Son set',
              targetMuscles: 'Sırt Esnetme',
              description: 'Diz üstü çök, gövdeni öne eğerek elleri uzat.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          3: [
            WMove(
              id: 'yj_ug3',
              name: 'Yıldız Sıçrayışı',
              reps: '30 sn',
              targetMuscles: 'Tüm Vücut, Isınma',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'sinav3',
              name: 'Şınav',
              reps: '12x',
              targetMuscles: 'Orta Göğüs, Ön Omuz, Triceps',
              description:
                  'Elleri omuz genişliğinde, vücudu düz tutarak göğsü yere indirip kaldır.',
              videoUrl: 'https://youtube.com/watch?v=IODxDxX7oi4',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'incline3',
              name: 'İncline Şınav',
              reps: '10x',
              targetMuscles: 'Alt Göğüs, Triceps',
              description:
                  'Elleri yüksek bir yüzeye koy. Gövde eğimli şınav yap.',
              videoUrl: 'https://youtube.com/watch?v=cfns5QLCVMU',
              gifAsset: 'assets/moves/incline_push.mp4',
            ),
            WMove(
              id: 'decline3',
              name: 'Decline Şınav',
              reps: '6x',
              targetMuscles: 'Üst Göğüs, Ön Omuz',
              description:
                  'Ayakları yüksek yüzeyde, eller yerde. Üst göğsü hedefler.',
              videoUrl: 'https://youtube.com/watch?v=SKPab2YC8BE',
              gifAsset: 'assets/moves/decline.mp4',
            ),
            WMove(
              id: 'wide3',
              name: 'Geniş Kol Şınavı',
              reps: '10x',
              targetMuscles: 'Dış Göğüs',
              description: 'Elleri omuzdan geniş açarak yapılan şınav.',
              videoUrl: 'https://youtube.com/watch?v=kBlxsmqMkrw',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'kobra_ug3',
              name: 'Kobra Gerinmesi',
              reps: 'Son set',
              targetMuscles: 'Karın ve Göğüs Esnetme',
              description: 'Yüz üstü yat, üst gövdeyi yavaşça kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_ug3',
              name: 'Çocuk Duruşu',
              reps: 'Son set',
              targetMuscles: 'Sırt Esnetme',
              description: 'Diz üstü çök, gövdeni öne eğerek elleri uzat.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          4: [
            WMove(
              id: 'yj_ug4',
              name: 'Yıldız Sıçrayışı',
              reps: '30 sn',
              targetMuscles: 'Tüm Vücut, Isınma',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'sinav4',
              name: 'Şınav',
              reps: '16x',
              targetMuscles: 'Orta Göğüs, Ön Omuz, Triceps',
              description:
                  'Elleri omuz genişliğinde, vücudu düz tutarak göğsü yere indirip kaldır.',
              videoUrl: 'https://youtube.com/watch?v=IODxDxX7oi4',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'incline4',
              name: 'İncline Şınav',
              reps: '12x',
              targetMuscles: 'Alt Göğüs, Triceps',
              description:
                  'Elleri yüksek bir yüzeye koy. Gövde eğimli şınav yap.',
              videoUrl: 'https://youtube.com/watch?v=cfns5QLCVMU',
              gifAsset: 'assets/moves/incline_push.mp4',
            ),
            WMove(
              id: 'decline4',
              name: 'Decline Şınav',
              reps: '12x',
              targetMuscles: 'Üst Göğüs, Ön Omuz',
              description:
                  'Ayakları yüksek yüzeyde, eller yerde. Üst göğsü hedefler.',
              videoUrl: 'https://youtube.com/watch?v=SKPab2YC8BE',
              gifAsset: 'assets/moves/decline.mp4',
            ),
            WMove(
              id: 'wide4',
              name: 'Geniş Kol Şınavı',
              reps: '10x',
              targetMuscles: 'Dış Göğüs',
              description: 'Elleri omuzdan geniş açarak yapılan şınav.',
              videoUrl: 'https://youtube.com/watch?v=kBlxsmqMkrw',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'jump4',
              name: 'Sıçramalı Şınav',
              reps: '5x',
              targetMuscles: 'Göğüs, Patlayıcı Güç',
              description:
                  'Normal şınav yap, yukarı iterken ellerini yerden kaldır. Yumuşak in.',
              videoUrl: 'https://youtube.com/watch?v=N-8e4NMSmAo',
              gifAsset: 'assets/moves/expp.mp4',
            ),
            WMove(
              id: 'kobra_ug4',
              name: 'Kobra Gerinmesi',
              reps: 'Son set',
              targetMuscles: 'Karın ve Göğüs Esnetme',
              description: 'Yüz üstü yat, üst gövdeyi yavaşça kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_ug4',
              name: 'Çocuk Duruşu',
              reps: 'Son set',
              targetMuscles: 'Sırt Esnetme',
              description: 'Diz üstü çök, gövdeni öne eğerek elleri uzat.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          5: [
            WMove(
              id: 'yj_ug5',
              name: 'Yıldız Sıçrayışı',
              reps: '30 sn',
              targetMuscles: 'Tüm Vücut, Isınma',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'sinav5',
              name: 'Şınav',
              reps: '20x',
              targetMuscles: 'Orta Göğüs, Ön Omuz, Triceps',
              description:
                  'Elleri omuz genişliğinde, vücudu düz tutarak göğsü yere indirip kaldır.',
              videoUrl: 'https://youtube.com/watch?v=IODxDxX7oi4',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'incline5',
              name: 'İncline Şınav',
              reps: '14x',
              targetMuscles: 'Alt Göğüs, Triceps',
              description:
                  'Elleri yüksek bir yüzeye koy. Gövde eğimli şınav yap.',
              videoUrl: 'https://youtube.com/watch?v=cfns5QLCVMU',
              gifAsset: 'assets/moves/incline_push.mp4',
            ),
            WMove(
              id: 'decline5',
              name: 'Decline Şınav',
              reps: '14x',
              targetMuscles: 'Üst Göğüs, Ön Omuz',
              description:
                  'Ayakları yüksek yüzeyde, eller yerde. Üst göğsü hedefler.',
              videoUrl: 'https://youtube.com/watch?v=SKPab2YC8BE',
              gifAsset: 'assets/moves/decline.mp4',
            ),
            WMove(
              id: 'wide5',
              name: 'Geniş Kol Şınavı',
              reps: '12x',
              targetMuscles: 'Dış Göğüs',
              description: 'Elleri omuzdan geniş açarak yapılan şınav.',
              videoUrl: 'https://youtube.com/watch?v=kBlxsmqMkrw',
              gifAsset: 'assets/moves/Push.mp4',
            ),
            WMove(
              id: 'jump5',
              name: 'Sıçramalı Şınav',
              reps: '10x',
              targetMuscles: 'Göğüs, Patlayıcı Güç',
              description:
                  'Normal şınav yap, yukarı iterken ellerini yerden kaldır.',
              videoUrl: 'https://youtube.com/watch?v=N-8e4NMSmAo',
              gifAsset: 'assets/moves/expp.mp4',
            ),
            WMove(
              id: 'kobra_ug5',
              name: 'Kobra Gerinmesi',
              reps: 'Son set',
              targetMuscles: 'Karın ve Göğüs Esnetme',
              description: 'Yüz üstü yat, üst gövdeyi yavaşça kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_ug5',
              name: 'Çocuk Duruşu',
              reps: 'Son set',
              targetMuscles: 'Sırt Esnetme',
              description: 'Diz üstü çök, gövdeni öne eğerek elleri uzat.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
        },
      ),
      WSubCategory(
        id: 'fh_lower',
        title: 'Alt Vücut',
        emoji: 'assets/icons/ic_sub_lower.png',
        moves: const [],
        movesByLevel: {
          1: [
            WMove(
              id: 'dizler1',
              name: 'Dizler Yukarıda',
              reps: '30 sn',
              targetMuscles: 'Kardiyo, Ön Bacak',
              description:
                  'Yerinde koş, dizlerini her adımda kalça hizasına kadar kaldır. Hızlı ve ritmik yap.',
              videoUrl: 'https://youtube.com/watch?v=8opcQdC-V-U',
              gifAsset: 'assets/moves/Hknee.mp4',
            ),
            WMove(
              id: 'squat1',
              name: 'Çömelme (Squat)',
              reps: '12x',
              targetMuscles: 'Ön Bacak, Kalça',
              description:
                  'Ayaklar omuz genişliğinde, dizler ayak ucunu geçmeden çömel. Sırt dik, topuklar yerde.',
              videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
              gifAsset: 'assets/moves/Squat.mp4',
            ),
            WMove(
              id: 'yanacma1',
              name: 'Yan Bacak Açma',
              reps: 'Sağ-Sol 12x',
              targetMuscles: 'Dış Bacak, Abduktör',
              description:
                  'Yan yat, üst bacağı düz tutarak yukarı kaldır ve kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=OuMNKmUKlZA',
              gifAsset: 'assets/moves/Yanbacak.mp4',
            ),
            WMove(
              id: 'yanhamle1',
              name: 'Yan Hamle (Side Lunge)',
              reps: '14x',
              targetMuscles: 'İç Bacak, Kalça',
              description:
                  'Yana büyük adım at, o taraftaki dizi bükerek çömel. Öbür bacak düz kalır.',
              videoUrl: 'https://youtube.com/watch?v=gwWv7aPcD88',
              gifAsset: 'assets/moves/side_lunge.mp4',
            ),
            WMove(
              id: 'kobra1',
              name: 'Kobra Gerinmesi',
              reps: 'Son set',
              targetMuscles: 'Karın Esnetme',
              description:
                  'Yüz üstü yat, elleri göğüs yanına koy ve üst gövdeyi yavaşça kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk1',
              name: 'Çocuk Duruşu',
              reps: 'Son set',
              targetMuscles: 'Sırt, Bel Esnetme',
              description:
                  'Diz üstü çök, gövdeni öne eğerek elleri uzat. Alnı yere değdir.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          2: [
            WMove(
              id: 'dizler2',
              name: 'Dizler Yukarıda',
              reps: '30 sn',
              targetMuscles: 'Kardiyo, Ön Bacak',
              description:
                  'Yerinde koş, dizlerini her adımda kalça hizasına kadar kaldır.',
              videoUrl: 'https://youtube.com/watch?v=8opcQdC-V-U',
              gifAsset: 'assets/moves/Hknee.mp4',
            ),
            WMove(
              id: 'squat2',
              name: 'Çömelme',
              reps: '18x',
              targetMuscles: 'Ön Bacak, Kalça',
              description:
                  'Ayaklar omuz genişliğinde çömel. Sırt dik, topuklar yerde.',
              videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
              gifAsset: 'assets/moves/Squat.mp4',
            ),
            WMove(
              id: 'yanacma2',
              name: 'Yan Bacak Açma',
              reps: 'Sağ-Sol 16x',
              targetMuscles: 'Dış Bacak, Abduktör',
              description:
                  'Yan yat, üst bacağı düz tutarak yukarı kaldır ve kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=OuMNKmUKlZA',
              gifAsset: 'assets/moves/Yanbacak.mp4',
            ),
            WMove(
              id: 'yanhamle2',
              name: 'Yan Hamle',
              reps: '18x',
              targetMuscles: 'İç Bacak, Kalça',
              description:
                  'Yana büyük adım at, o taraftaki dizi bükerek çömel.',
              videoUrl: 'https://youtube.com/watch?v=gwWv7aPcD88',
              gifAsset: 'assets/moves/side_lunge.mp4',
            ),
            WMove(
              id: 'kobra2',
              name: 'Kobra Gerinmesi',
              reps: 'Son set',
              targetMuscles: 'Karın Esnetme',
              description:
                  'Yüz üstü yat, elleri göğüs yanına koy ve üst gövdeyi yavaşça kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk2',
              name: 'Çocuk Duruşu',
              reps: 'Son set',
              targetMuscles: 'Sırt, Bel Esnetme',
              description: 'Diz üstü çök, gövdeni öne eğerek elleri uzat.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          3: [
            WMove(
              id: 'dizler3',
              name: 'Dizler Yukarıda',
              reps: '30 sn',
              targetMuscles: 'Kardiyo, Ön Bacak',
              description:
                  'Yerinde koş, dizlerini her adımda kalça hizasına kadar kaldır.',
              videoUrl: 'https://youtube.com/watch?v=8opcQdC-V-U',
              gifAsset: 'assets/moves/Hknee.mp4',
            ),
            WMove(
              id: 'zipsquat3',
              name: 'Zıplamalı Çömelme',
              reps: '16x',
              targetMuscles: 'Ön Bacak, Kalça, Patlayıcı Güç',
              description:
                  'Normal squat yap, yukarı çıkarken patlayıcı bir sıçrama yap. Yumuşak in.',
              videoUrl: 'https://youtube.com/watch?v=U4s4mEQ5VOU',
              gifAsset: 'assets/moves/jump_squat.mp4',
            ),
            WMove(
              id: 'revlunge3',
              name: 'Geriye Adımlama',
              reps: '16x',
              targetMuscles: 'Arka Bacak, Kalça',
              description:
                  'Arkaya büyük adım at, her iki dizi 90° bükerek çömel, geri gel.',
              videoUrl: 'https://youtube.com/watch?v=xrPteyQLGAo',
              gifAsset: 'assets/moves/reverse_lunge.mp4',
            ),
            WMove(
              id: 'yanacma3',
              name: 'Yan Bacak Açma',
              reps: '16x',
              targetMuscles: 'Dış Bacak, Abduktör',
              description:
                  'Yan yat, üst bacağı düz tutarak yukarı kaldır ve kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=OuMNKmUKlZA',
              gifAsset: 'assets/moves/Yanbacak.mp4',
            ),
            WMove(
              id: 'squat3',
              name: 'Çömelme',
              reps: '10x',
              targetMuscles: 'Ön Bacak, Kalça',
              description: 'Ayaklar omuz genişliğinde çömel.',
              videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
              gifAsset: 'assets/moves/Squat.mp4',
            ),
            WMove(
              id: 'bacakgerme3',
              name: 'Bacak Germe',
              reps: 'Son set',
              targetMuscles: 'Bacak Esnetme',
              description:
                  'Ayakta veya yerde her bacak kasını ayrı ayrı ger, 20-30 sn tut.',
              videoUrl: 'https://youtube.com/watch?v=Sz8xXe1XFTU',
              gifAsset: 'assets/moves/leg_st.mp4',
            ),
          ],
          4: [
            WMove(
              id: 'dizler4',
              name: 'Dizler Yukarıda',
              reps: '30 sn',
              targetMuscles: 'Kardiyo, Ön Bacak',
              description:
                  'Yerinde koş, dizlerini her adımda kalça hizasına kadar kaldır.',
              videoUrl: 'https://youtube.com/watch?v=8opcQdC-V-U',
              gifAsset: 'assets/moves/Hknee.mp4',
            ),
            WMove(
              id: 'zipsquat4',
              name: 'Zıplamalı Çömelme',
              reps: '20x',
              targetMuscles: 'Ön Bacak, Kalça, Patlayıcı Güç',
              description:
                  'Normal squat yap, yukarı çıkarken patlayıcı bir sıçrama yap. Yumuşak in.',
              videoUrl: 'https://youtube.com/watch?v=U4s4mEQ5VOU',
              gifAsset: 'assets/moves/jump_squat.mp4',
            ),
            WMove(
              id: 'revlunge4',
              name: 'Geriye Adımlama',
              reps: '20x',
              targetMuscles: 'Arka Bacak, Kalça',
              description:
                  'Arkaya büyük adım at, her iki dizi 90° bükerek çömel, geri gel.',
              videoUrl: 'https://youtube.com/watch?v=xrPteyQLGAo',
              gifAsset: 'assets/moves/reverse_lunge.mp4',
            ),
            WMove(
              id: 'yanacma4',
              name: 'Yan Bacak Açma',
              reps: '20x',
              targetMuscles: 'Dış Bacak, Abduktör',
              description:
                  'Yan yat, üst bacağı düz tutarak yukarı kaldır ve kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=OuMNKmUKlZA',
              gifAsset: 'assets/moves/Yanbacak.mp4',
            ),
            WMove(
              id: 'squat4',
              name: 'Çömelme',
              reps: '14x',
              targetMuscles: 'Ön Bacak, Kalça',
              description: 'Ayaklar omuz genişliğinde çömel. Kontrollü tempo.',
              videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
              gifAsset: 'assets/moves/Squat.mp4',
            ),
            WMove(
              id: 'wallsit4',
              name: 'Duvara Oturma',
              reps: '45 sn',
              targetMuscles: 'Ön Bacak, İzometrik',
              description:
                  'Sırta duvara dayan, dizler 90° bükülerek sandalyede oturur gibi dur.',
              videoUrl: 'https://youtube.com/watch?v=y-wV4Venusw',
              gifAsset: 'assets/moves/wall_sit.mp4',
            ),
            WMove(
              id: 'bacakgerme4',
              name: 'Bacak Germe',
              reps: 'Son set',
              targetMuscles: 'Bacak Esnetme',
              description: 'Her bacak kasını ayrı ayrı ger, 20-30 sn tut.',
              videoUrl: 'https://youtube.com/watch?v=Sz8xXe1XFTU',
              gifAsset: 'assets/moves/leg_st.mp4',
            ),
          ],
          5: [
            WMove(
              id: 'dizler5',
              name: 'Dizler Yukarıda',
              reps: '30 sn',
              targetMuscles: 'Kardiyo, Ön Bacak',
              description:
                  'Yerinde koş, dizlerini her adımda kalça hizasına kadar kaldır.',
              videoUrl: 'https://youtube.com/watch?v=8opcQdC-V-U',
              gifAsset: 'assets/moves/Hknee.mp4',
            ),
            WMove(
              id: 'zipsquat5',
              name: 'Zıplamalı Çömelme',
              reps: '24x',
              targetMuscles: 'Ön Bacak, Kalça, Patlayıcı Güç',
              description:
                  'Normal squat yap, yukarı çıkarken patlayıcı sıçrama. Yumuşak in.',
              videoUrl: 'https://youtube.com/watch?v=U4s4mEQ5VOU',
              gifAsset: 'assets/moves/jump_squat.mp4',
            ),
            WMove(
              id: 'revlunge5',
              name: 'Geriye Adımlama',
              reps: '26x',
              targetMuscles: 'Arka Bacak, Kalça',
              description:
                  'Arkaya büyük adım at, her iki dizi 90° bükerek çömel.',
              videoUrl: 'https://youtube.com/watch?v=xrPteyQLGAo',
              gifAsset: 'assets/moves/reverse_lunge.mp4',
            ),
            WMove(
              id: 'yanacma5',
              name: 'Yan Bacak Açma',
              reps: '26x',
              targetMuscles: 'Dış Bacak, Abduktör',
              description:
                  'Yan yat, üst bacağı düz tutarak yukarı kaldır ve kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=OuMNKmUKlZA',
              gifAsset: 'assets/moves/Yanbacak.mp4',
            ),
            WMove(
              id: 'squat5',
              name: 'Çömelme',
              reps: '20x',
              targetMuscles: 'Ön Bacak, Kalça',
              description: 'Ayaklar omuz genişliğinde çömel. Kontrollü tempo.',
              videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
              gifAsset: 'assets/moves/Squat.mp4',
            ),
            WMove(
              id: 'wallsit5',
              name: 'Duvara Oturma',
              reps: '60 sn',
              targetMuscles: 'Ön Bacak, İzometrik',
              description:
                  'Sırta duvara dayan, dizler 90° sandalyede oturur gibi dur.',
              videoUrl: 'https://youtube.com/watch?v=y-wV4Venusw',
              gifAsset: 'assets/moves/wall_sit.mp4',
            ),
            WMove(
              id: 'bacakgerme5',
              name: 'Bacak Germe',
              reps: 'Son set',
              targetMuscles: 'Bacak Esnetme',
              description: 'Her bacak kasını ayrı ayrı ger, 20-30 sn tut.',
              videoUrl: 'https://youtube.com/watch?v=Sz8xXe1XFTU',
              gifAsset: 'assets/moves/leg_st.mp4',
            ),
          ],
        },
      ),
      WSubCategory(
        id: 'fh_core',
        title: 'Karın (Core)',
        emoji: 'assets/icons/ic_calories_fire.png',
        moves: const [],
        movesByLevel: {
          1: [
            WMove(
              id: 'yildiz1',
              name: 'Yıldız Sıçrayışı',
              reps: '30 sn',
              targetMuscles: 'Tüm Vücut, Karın',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat. Ritimli ve hızlı yap.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'mekik1',
              name: 'Mekik',
              reps: '8x',
              targetMuscles: 'Üst Karın',
              description:
                  'Sırt üstü yat, dizler kırık. Üst gövdeyi kaldır, beli yerden ayırma.',
              videoUrl: 'https://youtube.com/watch?v=Xyd_fa5zoEU',
              gifAsset: 'assets/moves/Mekik.mp4',
            ),
            WMove(
              id: 'rusbukum1',
              name: 'Rus Büküm',
              reps: '12x',
              targetMuscles: 'Yan Karın (Oblique)',
              description:
                  'Otur, üst gövdeyi hafif geriye eğ, elleri sağa-sola çevir.',
              videoUrl: 'https://youtube.com/watch?v=wkD8rjkodUI',
              gifAsset: 'assets/moves/rus.mp4',
            ),
            WMove(
              id: 'bacak1',
              name: 'Bacak Kaldırma',
              reps: '8x',
              targetMuscles: 'Alt Karın',
              description:
                  'Sırt üstü yat, bacakları düz tutarak 90°\'ye kaldır, kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=JB2oyawG9KI',
              gifAsset: 'assets/moves/leg_raise.mp4',
            ),
            WMove(
              id: 'kobra_c1',
              name: 'Kobra Gerinmesi',
              reps: '30 sn',
              targetMuscles: 'Karın Esnetme',
              description:
                  'Yüz üstü yat, ellerini göğsünün hizasında yere koy ve kollarından güç alarak üst gövdeni yukarı kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_c1',
              name: 'Çocuk Duruşu',
              reps: '30 sn',
              targetMuscles: 'Sırt ve Bel Esnetme',
              description:
                  'Diz çök, kalçanı topuklarına oturt ve kollarını öne doğru uzatarak gövdeni yere yaklaştır.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          2: [
            WMove(
              id: 'yildiz2',
              name: 'Yıldız Sıçrayışı',
              reps: '40 sn',
              targetMuscles: 'Tüm Vücut, Karın',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'mekik2',
              name: 'Mekik',
              reps: '12x',
              targetMuscles: 'Üst Karın',
              description:
                  'Sırt üstü yat, dizler kırık. Üst gövdeyi kaldır, beli yerden ayırma.',
              videoUrl: 'https://youtube.com/watch?v=Xyd_fa5zoEU',
              gifAsset: 'assets/moves/Mekik.mp4',
            ),
            WMove(
              id: 'dagtir2',
              name: 'Dağ Tırmanışı',
              reps: '24x',
              targetMuscles: 'Core, Omuz, Kalça',
              description:
                  'Şınav pozisyonunda dizleri sırayla göğse çek. Kalçaları sabit tut.',
              videoUrl: 'https://youtube.com/watch?v=nmwgirgXLYM',
              gifAsset: 'assets/moves/Climb.mp4',
            ),
            WMove(
              id: 'rusbukum2',
              name: 'Rus Büküm',
              reps: '16x',
              targetMuscles: 'Yan Karın (Oblique)',
              description:
                  'Otur, üst gövdeyi hafif geriye eğ, elleri sağa-sola çevir.',
              videoUrl: 'https://youtube.com/watch?v=wkD8rjkodUI',
              gifAsset: 'assets/moves/rus.mp4',
            ),
            WMove(
              id: 'bacak2',
              name: 'Bacak Kaldırma',
              reps: '12x',
              targetMuscles: 'Alt Karın',
              description:
                  'Sırt üstü yat, bacakları düz tutarak 90°\'ye kaldır, kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=JB2oyawG9KI',
              gifAsset: 'assets/moves/leg_raise.mp4',
            ),
            WMove(
              id: 'kobra_c2',
              name: 'Kobra Gerinmesi',
              reps: '30 sn',
              targetMuscles: 'Karın Esnetme',
              description: 'Yüz üstü yat, üst gövdeni yukarı kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_c2',
              name: 'Çocuk Duruşu',
              reps: '30 sn',
              targetMuscles: 'Sırt ve Bel Esnetme',
              description:
                  'Diz çök, kollarını öne doğru uzatarak gövdeni yere yaklaştır.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          3: [
            WMove(
              id: 'yildiz3',
              name: 'Yıldız Sıçrayışı',
              reps: '40 sn',
              targetMuscles: 'Tüm Vücut, Karın',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'mekik3',
              name: 'Mekik',
              reps: '18x',
              targetMuscles: 'Üst Karın',
              description:
                  'Sırt üstü yat, dizler kırık. Üst gövdeyi kaldır, beli yerden ayırma.',
              videoUrl: 'https://youtube.com/watch?v=Xyd_fa5zoEU',
              gifAsset: 'assets/moves/Mekik.mp4',
            ),
            WMove(
              id: 'vup3',
              name: 'Sıralı V-Up',
              reps: '12x',
              targetMuscles: 'Tüm Karın',
              description:
                  'Sırt üstü yat, aynı anda bacak ve üst gövdeyi kaldırarak V şekli oluştur.',
              videoUrl: 'https://youtube.com/watch?v=iP2fjvG0g3w',
              gifAsset: 'assets/moves/leg_raise2.mp4',
            ),
            WMove(
              id: 'dagtir3',
              name: 'Dağ Tırmanışı',
              reps: '30x',
              targetMuscles: 'Core, Omuz, Kalça',
              description: 'Şınav pozisyonunda dizleri sırayla göğse çek.',
              videoUrl: 'https://youtube.com/watch?v=nmwgirgXLYM',
              gifAsset: 'assets/moves/Climb.mp4',
            ),
            WMove(
              id: 'rusbukum3',
              name: 'Rus Büküm',
              reps: '20x',
              targetMuscles: 'Yan Karın (Oblique)',
              description:
                  'Otur, üst gövdeyi hafif geriye eğ, elleri sağa-sola çevir.',
              videoUrl: 'https://youtube.com/watch?v=wkD8rjkodUI',
              gifAsset: 'assets/moves/rus.mp4',
            ),
            WMove(
              id: 'bacak3',
              name: 'Bacak Kaldırma',
              reps: '12x',
              targetMuscles: 'Alt Karın',
              description:
                  'Sırt üstü yat, bacakları düz tutarak 90°\'ye kaldır, kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=JB2oyawG9KI',
              gifAsset: 'assets/moves/leg_raise.mp4',
            ),
            WMove(
              id: 'plank3',
              name: 'Plank Duruşu',
              reps: '30 sn',
              targetMuscles: 'Core, Omuz, Sırt',
              description:
                  'Ön kol ve ayak parmakları üzerinde vücudu düz tut. Nefes düzenli.',
              videoUrl: 'https://youtube.com/watch?v=ASdvN_XEl_c',
              gifAsset: 'assets/moves/Plank.mp4',
            ),
            WMove(
              id: 'kobra_c3',
              name: 'Kobra Gerinmesi',
              reps: '30 sn',
              targetMuscles: 'Karın Esnetme',
              description: 'Yüz üstü yat, üst gövdeni yukarı kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_c3',
              name: 'Çocuk Duruşu',
              reps: '30 sn',
              targetMuscles: 'Sırt ve Bel Esnetme',
              description:
                  'Diz çök, kollarını öne doğru uzatarak gövdeni yere yaklaştır.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          4: [
            WMove(
              id: 'yildiz4',
              name: 'Yıldız Sıçrayışı',
              reps: '45 sn',
              targetMuscles: 'Tüm Vücut, Karın',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'mekik4',
              name: 'Mekik',
              reps: '26x',
              targetMuscles: 'Üst Karın',
              description:
                  'Sırt üstü yat, dizler kırık. Üst gövdeyi kaldır, beli yerden ayırma.',
              videoUrl: 'https://youtube.com/watch?v=Xyd_fa5zoEU',
              gifAsset: 'assets/moves/Mekik.mp4',
            ),
            WMove(
              id: 'vup4',
              name: 'Sıralı V-Up',
              reps: '18x',
              targetMuscles: 'Tüm Karın',
              description:
                  'Sırt üstü yat, aynı anda bacak ve üst gövdeyi kaldırarak V şekli oluştur.',
              videoUrl: 'https://youtube.com/watch?v=iP2fjvG0g3w',
              gifAsset: 'assets/moves/leg_raise2.mp4',
            ),
            WMove(
              id: 'dagtir4',
              name: 'Dağ Tırmanışı',
              reps: '36x',
              targetMuscles: 'Core, Omuz, Kalça',
              description: 'Şınav pozisyonunda dizleri sırayla göğse çek.',
              videoUrl: 'https://youtube.com/watch?v=nmwgirgXLYM',
              gifAsset: 'assets/moves/Climb.mp4',
            ),
            WMove(
              id: 'yanplank4',
              name: 'Yan Plank',
              reps: '20 sn (2 taraf)',
              targetMuscles: 'Yan Karın, Kalça',
              description:
                  'Yan yat, ön kol ve ayak kenarıyla vücudu kaldır. Kalça düşmesin.',
              videoUrl: 'https://youtube.com/watch?v=K2mTTAqfLHc',
              gifAsset: 'assets/moves/yan_plank.mp4',
            ),
            WMove(
              id: 'rusbukum4',
              name: 'Rus Büküm',
              reps: '30x',
              targetMuscles: 'Yan Karın (Oblique)',
              description:
                  'Otur, üst gövdeyi hafif geriye eğ, elleri sağa-sola çevir.',
              videoUrl: 'https://youtube.com/watch?v=wkD8rjkodUI',
              gifAsset: 'assets/moves/rus.mp4',
            ),
            WMove(
              id: 'bacak4',
              name: 'Bacak Kaldırma',
              reps: '16x',
              targetMuscles: 'Alt Karın',
              description:
                  'Sırt üstü yat, bacakları düz tutarak 90°\'ye kaldır, kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=JB2oyawG9KI',
              gifAsset: 'assets/moves/leg_raise.mp4',
            ),
            WMove(
              id: 'plank4',
              name: 'Plank Duruşu',
              reps: '45 sn',
              targetMuscles: 'Core, Omuz, Sırt',
              description:
                  'Ön kol ve ayak parmakları üzerinde vücudu düz tut. Nefes düzenli.',
              videoUrl: 'https://youtube.com/watch?v=ASdvN_XEl_c',
              gifAsset: 'assets/moves/Plank.mp4',
            ),
            WMove(
              id: 'kobra_c4',
              name: 'Kobra Gerinmesi',
              reps: '30 sn',
              targetMuscles: 'Karın Esnetme',
              description: 'Yüz üstü yat, üst gövdeni yukarı kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_c4',
              name: 'Çocuk Duruşu',
              reps: '30 sn',
              targetMuscles: 'Sırt ve Bel Esnetme',
              description:
                  'Diz çök, kollarını öne doğru uzatarak gövdeni yere yaklaştır.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
          5: [
            WMove(
              id: 'yildiz5',
              name: 'Yıldız Sıçrayışı',
              reps: '45 sn',
              targetMuscles: 'Tüm Vücut, Karın',
              description:
                  'Ayakta dur, aynı anda kolları ve bacakları açıp kapat.',
              videoUrl: 'https://youtube.com/watch?v=iSSAk4XCsRA',
              gifAsset: 'assets/moves/Yildiz.mp4',
            ),
            WMove(
              id: 'mekik5',
              name: 'Mekik',
              reps: '36x',
              targetMuscles: 'Üst Karın',
              description:
                  'Sırt üstü yat, dizler kırık. Üst gövdeyi kaldır, beli yerden ayırma.',
              videoUrl: 'https://youtube.com/watch?v=Xyd_fa5zoEU',
              gifAsset: 'assets/moves/Mekik.mp4',
            ),
            WMove(
              id: 'vup5',
              name: 'Sıralı V-Up',
              reps: '22x',
              targetMuscles: 'Tüm Karın Kompleks',
              description:
                  'Sırt üstü yat, aynı anda bacak ve üst gövdeyi kaldırarak V şekli oluştur.',
              videoUrl: 'https://youtube.com/watch?v=iP2fjvG0g3w',
              gifAsset: 'assets/moves/leg_raise2.mp4',
            ),
            WMove(
              id: 'kelebek5',
              name: 'Kelebek Tekmeler',
              reps: '45 sn',
              targetMuscles: 'Alt Karın',
              description:
                  'Sırt üstü yat, elleri kalçanın altına al. Bacakları düz tutup sırayla hafifçe yukarı aşağı hareket ettir.',
              videoUrl: '',
              gifAsset: 'assets/moves/Kelebek.mp4',
            ),
            WMove(
              id: 'yanplank5',
              name: 'Yan Plank',
              reps: '30 sn (2 taraf)',
              targetMuscles: 'Yan Karın, Kalça',
              description: 'Yan yat, ön kol ve ayak kenarıyla vücudu kaldır.',
              videoUrl: 'https://youtube.com/watch?v=K2mTTAqfLHc',
              gifAsset: 'assets/moves/yan_plank.mp4',
            ),
            WMove(
              id: 'alkis5',
              name: 'Alkış Crunch',
              reps: '30x',
              targetMuscles: 'Üst Karın, Dinamik',
              description:
                  'Sırt üstü yat, dizleri kendine çekerken gövdeni kaldırıp dizlerinin arkasında ellerini çırp.',
              videoUrl: '',
              gifAsset: 'assets/moves/Mekik.mp4',
            ),
            WMove(
              id: 'bacak5',
              name: 'Bacak Kaldırma',
              reps: '16x',
              targetMuscles: 'Alt Karın',
              description:
                  'Sırt üstü yat, bacakları düz tutarak 90°\'ye kaldır, kontrollü indir.',
              videoUrl: 'https://youtube.com/watch?v=JB2oyawG9KI',
              gifAsset: 'assets/moves/leg_raise.mp4',
            ),
            WMove(
              id: 'asimi5',
              name: 'Bacak Aşımı',
              reps: '20x',
              targetMuscles: 'Alt Karın, Kalça Fleksörleri',
              description:
                  'Sırt üstü yat, bacaklarını hafifçe kaldırıp çapraz şekilde makas yapar gibi üst üste at.',
              videoUrl: '',
              gifAsset: 'assets/moves/leg_raise2.mp4',
            ),
            WMove(
              id: 'plank5',
              name: 'Plank Duruşu',
              reps: '60 sn',
              targetMuscles: 'Core, Omuz, Sırt',
              description: 'Ön kol ve ayak parmakları üzerinde vücudu düz tut.',
              videoUrl: 'https://youtube.com/watch?v=ASdvN_XEl_c',
              gifAsset: 'assets/moves/Plank.mp4',
            ),
            WMove(
              id: 'kobra_c5',
              name: 'Kobra Gerinmesi',
              reps: '30 sn',
              targetMuscles: 'Karın Esnetme',
              description: 'Yüz üstü yat, üst gövdeni yukarı kaldır.',
              videoUrl: 'https://youtube.com/watch?v=JDcdhTuycOI',
              gifAsset: 'assets/moves/cobraa.mp4',
            ),
            WMove(
              id: 'cocuk_c5',
              name: 'Çocuk Duruşu',
              reps: '30 sn',
              targetMuscles: 'Sırt ve Bel Esnetme',
              description:
                  'Diz çök, kollarını öne doğru uzatarak gövdeni yere yaklaştır.',
              videoUrl: 'https://youtube.com/watch?v=2MJGg-dUKh0',
              gifAsset: 'assets/moves/Child.mp4',
            ),
          ],
        },
      ),
    ],
  ),
  WCategory(
    id: 'fitness_gym',
    title: 'Fitness – Salon',
    emoji: 'assets/icons/ic_cat_gym.png',
    description: 'Ekipmanlı salon antrenmanları',
    subs: [
      WSubCategory(
        id: 'fg_push',
        title: 'İtiş (Göğüs · Omuz · Arka Kol)',
        emoji: 'assets/icons/ic_sub_push.png',
        moves: const [],
        movesByLevel: {
          1: [
            WMove(
              id: 'cp_p1',
              name: 'Chest Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Orta Göğüs',
              description:
                  'Makine veya dambılla göğüs presi yap. Omuzlar geride, göğsü tam hisset.',
              videoUrl: 'https://youtube.com/watch?v=xUm0BiZCX_I',
              gifAsset: 'assets/moves/chest_press.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'fly_p1',
              name: 'Fly',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'İç Göğüs, Göğüs Esnetme',
              description:
                  'Dambıl veya kablo ile geniş yay çizerek göğsü çalıştır. Dirsekler hafif kırık.',
              videoUrl: 'https://youtube.com/watch?v=eozdVDA78K0',
              gifAsset: 'assets/moves/Fly.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'sp_p1',
              name: 'Shoulder Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön ve Yan Omuz',
              description:
                  'Dambıl veya makineyle omuz üstüne bastır. Bel aşırı bükülmesin.',
              videoUrl: 'https://youtube.com/watch?v=qEwKCR5JCog',
              gifAsset: 'assets/moves/Shoulder.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'lr_p1',
              name: 'Lateral Raise',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Yan Omuz İzolasyonu',
              description:
                  'Dambılları yana kaldır, dirsekler hafif kırık. Omuz hizasında dur.',
              videoUrl: 'https://youtube.com/watch?v=3VcKaXpzqRo',
              gifAsset: 'assets/moves/Lateral.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'tpd_p1',
              name: 'Triceps Pushdown',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Arka Kol (Triceps)',
              description:
                  'Kablo makinesiyle dirsekleri sabit tutarak aşağı it. Tam açılım yap.',
              videoUrl: 'https://youtube.com/watch?v=2-LAMcpzODU',
              gifAsset: 'assets/moves/Triceps.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
          ],
          2: [
            WMove(
              id: 'cp_p2',
              name: 'Chest Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Orta Göğüs',
              description: 'Makine veya dambılla göğüs presi yap.',
              videoUrl: 'https://youtube.com/watch?v=xUm0BiZCX_I',
              gifAsset: 'assets/moves/chest_press.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'fly_p2',
              name: 'Fly',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'İç Göğüs',
              description:
                  'Dambıl veya kablo ile geniş yay çizerek göğsü çalıştır.',
              videoUrl: 'https://youtube.com/watch?v=eozdVDA78K0',
              gifAsset: 'assets/moves/Fly.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'sp_p2',
              name: 'Shoulder Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön ve Yan Omuz',
              description: 'Dambıl veya makineyle omuz üstüne bastır.',
              videoUrl: 'https://youtube.com/watch?v=qEwKCR5JCog',
              gifAsset: 'assets/moves/Shoulder.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'lr_p2',
              name: 'Lateral Raise',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Yan Omuz',
              description: 'Dambılları yana kaldır, omuz hizasında dur.',
              videoUrl: 'https://youtube.com/watch?v=3VcKaXpzqRo',
              gifAsset: 'assets/moves/Lateral.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'oht_p2',
              name: 'Overhead Triceps Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Arka Kol Uzun Baş',
              description:
                  'Dambıl veya kablo ile başın üstünden dirsek bükerek indir, kaldır.',
              videoUrl: 'https://youtube.com/watch?v=YbX7Wd8jQ-Q',
              gifAsset: 'assets/moves/overhead_t.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
            WMove(
              id: 'tpd_p2',
              name: 'Triceps Pushdown',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Arka Kol',
              description:
                  'Kablo makinesiyle dirsekleri sabit tutarak aşağı it.',
              videoUrl: 'https://youtube.com/watch?v=2-LAMcpzODU',
              gifAsset: 'assets/moves/Triceps.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
          ],
          3: [
            WMove(
              id: 'cp_p3',
              name: 'Chest Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Orta Göğüs',
              description: 'Makine veya dambılla göğüs presi yap.',
              videoUrl: 'https://youtube.com/watch?v=xUm0BiZCX_I',
              gifAsset: 'assets/moves/chest_press.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'icp_p3',
              name: 'Incline Chest Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Üst Göğüs',
              description:
                  'Eğimli bankta (30-45°) dambıl veya bar ile press yap.',
              videoUrl: 'https://youtube.com/watch?v=DbFgADa2PL8',
              gifAsset: 'assets/moves/incline_chest_press.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'fly_p3',
              name: 'Fly',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'İç Göğüs',
              description:
                  'Dambıl veya kablo ile geniş yay çizerek göğsü çalıştır.',
              videoUrl: 'https://youtube.com/watch?v=eozdVDA78K0',
              gifAsset: 'assets/moves/Fly.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'sp_p3',
              name: 'Shoulder Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön ve Yan Omuz',
              description: 'Dambıl veya makineyle omuz üstüne bastır.',
              videoUrl: 'https://youtube.com/watch?v=qEwKCR5JCog',
              gifAsset: 'assets/moves/Shoulder.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'lr_p3',
              name: 'Lateral Raise',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Yan Omuz',
              description: 'Dambılları yana kaldır, omuz hizasında dur.',
              videoUrl: 'https://youtube.com/watch?v=3VcKaXpzqRo',
              gifAsset: 'assets/moves/Lateral.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'oht_p3',
              name: 'Overhead Triceps Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Arka Kol Uzun Baş',
              description: 'Başın üstünden dirsek bükerek indir, kaldır.',
              videoUrl: 'https://youtube.com/watch?v=YbX7Wd8jQ-Q',
              gifAsset: 'assets/moves/overhead_t.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
            WMove(
              id: 'tpd_p3',
              name: 'Triceps Pushdown',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Arka Kol',
              description:
                  'Kablo makinesiyle dirsekleri sabit tutarak aşağı it.',
              videoUrl: 'https://youtube.com/watch?v=2-LAMcpzODU',
              gifAsset: 'assets/moves/Triceps.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
          ],
          4: [
            WMove(
              id: 'fly_w4',
              name: 'Fly (Isınma)',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Göğüs Isınma, Aktivasyon',
              description:
                  'Hafif ağırlıkla göğsü aktive et. Tam hareket açıklığında yavaş yap.',
              videoUrl: 'https://youtube.com/watch?v=eozdVDA78K0',
              gifAsset: 'assets/moves/Fly.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'bp_p4',
              name: 'Bench Press',
              reps: '4 Set · 6-8 tekrar',
              targetMuscles: 'Bileşik Göğüs, Güç',
              description:
                  'Düz bankta bar ile göğüs presi. Güç odaklı, ağır ağırlık.',
              videoUrl: 'https://youtube.com/watch?v=rT7DgCr-3pg',
              gifAsset: 'assets/moves/Bench.mp4',
              muscleAsset: 'assets/muscles/bench.png',
            ),
            WMove(
              id: 'icp_p4',
              name: 'Incline Chest Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Üst Göğüs',
              description: 'Eğimli bankta press yap. Üst göğsü hedefler.',
              videoUrl: 'https://youtube.com/watch?v=DbFgADa2PL8',
              gifAsset: 'assets/moves/incline_chest_press.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'fly_p4',
              name: 'Fly',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'İç Göğüs',
              description:
                  'Dambıl veya kablo ile geniş yay çizerek göğsü çalıştır.',
              videoUrl: 'https://youtube.com/watch?v=eozdVDA78K0',
              gifAsset: 'assets/moves/Fly.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'sp_p4',
              name: 'Shoulder Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön ve Yan Omuz',
              description: 'Dambıl veya makineyle omuz üstüne bastır.',
              videoUrl: 'https://youtube.com/watch?v=qEwKCR5JCog',
              gifAsset: 'assets/moves/Shoulder.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'lr_p4',
              name: 'Lateral Raise',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Yan Omuz',
              description: 'Dambılları yana kaldır, omuz hizasında dur.',
              videoUrl: 'https://youtube.com/watch?v=3VcKaXpzqRo',
              gifAsset: 'assets/moves/Lateral.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'oht_p4',
              name: 'Overhead Triceps Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Arka Kol Uzun Baş',
              description: 'Başın üstünden dirsek bükerek indir, kaldır.',
              videoUrl: 'https://youtube.com/watch?v=YbX7Wd8jQ-Q',
              gifAsset: 'assets/moves/overhead_t.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
            WMove(
              id: 'tpd_p4',
              name: 'Triceps Pushdown',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Arka Kol',
              description:
                  'Kablo makinesiyle dirsekleri sabit tutarak aşağı it.',
              videoUrl: 'https://youtube.com/watch?v=2-LAMcpzODU',
              gifAsset: 'assets/moves/Triceps.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
          ],
          5: [
            WMove(
              id: 'fly_w5',
              name: 'Fly (Isınma)',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Göğüs Isınma, Aktivasyon',
              description: 'Hafif ağırlıkla göğsü aktive et.',
              videoUrl: 'https://youtube.com/watch?v=eozdVDA78K0',
              gifAsset: 'assets/moves/Fly.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'bp_p5',
              name: 'Bench Press',
              reps: '4 Set · 6-8 tekrar',
              targetMuscles: 'Bileşik Göğüs, Güç',
              description: 'Düz bankta bar ile göğüs presi. Güç odaklı.',
              videoUrl: 'https://youtube.com/watch?v=rT7DgCr-3pg',
              gifAsset: 'assets/moves/Bench.mp4',
              muscleAsset: 'assets/muscles/bench.png',
            ),
            WMove(
              id: 'icp_p5',
              name: 'Incline Chest Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Üst Göğüs',
              description: 'Eğimli bankta press yap.',
              videoUrl: 'https://youtube.com/watch?v=DbFgADa2PL8',
              gifAsset: 'assets/moves/incline_chest_press.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'cfl_p5',
              name: 'Cable Chest Fly (Lower)',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Alt Göğüs İzolasyonu',
              description:
                  'Kablo yüksek tutamaktan aşağı doğru yay çiz. Alt göğsü izole eder.',
              videoUrl: 'https://youtube.com/watch?v=Ta2LCT5VFuI',
              gifAsset: 'assets/moves/lower_chest.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'fly_p5',
              name: 'Fly',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'İç Göğüs',
              description:
                  'Dambıl veya kablo ile geniş yay çizerek göğsü çalıştır.',
              videoUrl: 'https://youtube.com/watch?v=eozdVDA78K0',
              gifAsset: 'assets/moves/Fly.mp4',
              muscleAsset: 'assets/muscles/chestpres.png',
            ),
            WMove(
              id: 'sp_p5',
              name: 'Shoulder Press',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön ve Yan Omuz',
              description: 'Dambıl veya makineyle omuz üstüne bastır.',
              videoUrl: 'https://youtube.com/watch?v=qEwKCR5JCog',
              gifAsset: 'assets/moves/Shoulder.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'lr_p5',
              name: 'Lateral Raise',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Yan Omuz',
              description: 'Dambılları yana kaldır, omuz hizasında dur.',
              videoUrl: 'https://youtube.com/watch?v=3VcKaXpzqRo',
              gifAsset: 'assets/moves/Lateral.mp4',
              muscleAsset: 'assets/muscles/shoulder.png',
            ),
            WMove(
              id: 'oht_p5',
              name: 'Overhead Triceps Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Arka Kol Uzun Baş',
              description: 'Başın üstünden dirsek bükerek indir, kaldır.',
              videoUrl: 'https://youtube.com/watch?v=YbX7Wd8jQ-Q',
              gifAsset: 'assets/moves/overhead_t.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
            WMove(
              id: 'tpd_p5',
              name: 'Triceps Pushdown',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Arka Kol',
              description:
                  'Kablo makinesiyle dirsekleri sabit tutarak aşağı it.',
              videoUrl: 'https://youtube.com/watch?v=2-LAMcpzODU',
              gifAsset: 'assets/moves/Triceps.mp4',
              muscleAsset: 'assets/muscles/triceps.png',
            ),
          ],
        },
      ),
      WSubCategory(
        id: 'fg_pull',
        title: 'Çekiş (Sırt · Arka Omuz · Ön Kol)',
        emoji: 'assets/icons/ic_sub_pull.png',
        moves: const [],
        movesByLevel: {
          1: [
            WMove(
              id: 'dr_c1',
              name: 'Dumbbell Row',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Sırt, Latissimus Dorsi',
              description:
                  'Tek elle dambıl tutup karşı eliyle bankı destekle. Dirseği geriye doğru çek.',
              videoUrl: 'https://youtube.com/watch?v=roCP6wCXPqo',
              gifAsset: 'assets/moves/dumbbell_row.mp4',
              muscleAsset: 'assets/muscles/row.png',
            ),
            WMove(
              id: 'lpw_c1',
              name: 'Lat Pulldown Wide Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt Dış Kısım, Kanatlar',
              description:
                  'Geniş tutuş lat pulldown. Göğüse doğru çek, sırtını hafif geri eğ.',
              videoUrl: 'https://youtube.com/watch?v=CAwf7n6Luuc',
              gifAsset: 'assets/moves/Latpull_wide.mp4',
              muscleAsset: 'assets/muscles/row.png',
            ),
            WMove(
              id: 'lpc_c1',
              name: 'Lat Pulldown Close Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt İç Kısım',
              description:
                  'Dar veya nötr tutuşla lat pulldown. Sırt iç kısmını çalıştırır.',
              videoUrl: 'https://youtube.com/watch?v=IAe1cHCQQPo',
              gifAsset: 'assets/moves/latpull_close.mp4',
              muscleAsset: 'assets/muscles/row.png',
            ),
            WMove(
              id: 'shrug_c1',
              name: 'Shrug',
              reps: '3 Set · 12-15 tekrar',
              targetMuscles: 'Trapez Kasları',
              description:
                  'Dambıl veya barla omuzları kulağa doğru kaldır. Boyun geri gitmesin.',
              videoUrl: 'https://youtube.com/watch?v=g6qbq4Lf1FI',
              gifAsset: 'assets/moves/Shrug.mp4',
              muscleAsset: 'assets/muscles/shrug.png',
              
            ),
            WMove(
              id: 'dc_c1',
              name: 'Dumbbell Curl',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Ön Kol, Biceps',
              description:
                  'Dambıl ile biceps curl. Dirsekler sabit, tam açılım yap.',
              videoUrl: 'https://youtube.com/watch?v=ykJmrZ5v0Oo',
              gifAsset: 'assets/moves/Curl.mp4',
            ),
            WMove(
              id: 'hc_c1',
              name: 'Hammer Curl',
              reps: '3 Set · 13-15 tekrar',
              targetMuscles: 'Ön Kol, Brachialis',
              description:
                  'Dambılları nötr tutuşla (baş parmak yukarı) kaldır.',
              videoUrl: 'https://youtube.com/watch?v=zC3nLlEvin4',
              gifAsset: 'assets/moves/Hammer.mp4',
            ),
          ],
          2: [
            WMove(
              id: 'dr_c2',
              name: 'Dumbbell Row',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Sırt, Latissimus Dorsi',
              description: 'Tek elle dambıl row.',
              videoUrl: 'https://youtube.com/watch?v=roCP6wCXPqo',
              gifAsset: 'assets/moves/dumbbell_row.mp4',
            ),
            WMove(
              id: 'lpw_c2',
              name: 'Lat Pulldown Wide Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt Dış Kısım',
              description: 'Geniş tutuş lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=CAwf7n6Luuc',
              gifAsset: 'assets/moves/Latpull_wide.mp4',
            ),
            WMove(
              id: 'lpc_c2',
              name: 'Lat Pulldown Close Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt İç Kısım',
              description: 'Dar veya nötr tutuşla lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=IAe1cHCQQPo',
              gifAsset: 'assets/moves/latpull_close.mp4',
            ),
            WMove(
              id: 'shrug_c2',
              name: 'Shrug',
              reps: '3 Set · 12-15 tekrar',
              targetMuscles: 'Trapez Kasları',
              description: 'Omuzları kulağa doğru kaldır.',
              videoUrl: 'https://youtube.com/watch?v=g6qbq4Lf1FI',
              gifAsset: 'assets/moves/Shrug.mp4',
            ),
            WMove(
              id: 'dc_c2',
              name: 'Dumbbell Curl',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Ön Kol, Biceps',
              description: 'Dambıl ile biceps curl.',
              videoUrl: 'https://youtube.com/watch?v=ykJmrZ5v0Oo',
              gifAsset: 'assets/moves/Curl.mp4',
            ),
            WMove(
              id: 'hc_c2',
              name: 'Hammer Curl',
              reps: '3 Set · 13-15 tekrar',
              targetMuscles: 'Ön Kol, Brachialis',
              description: 'Nötr tutuşla dambıl curl.',
              videoUrl: 'https://youtube.com/watch?v=zC3nLlEvin4',
              gifAsset: 'assets/moves/Hammer.mp4',
            ),
          ],
          3: [
            WMove(
              id: 'dr_c3',
              name: 'Dumbbell Row',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Sırt, Latissimus Dorsi',
              description: 'Tek elle dambıl row.',
              videoUrl: 'https://youtube.com/watch?v=roCP6wCXPqo',
              gifAsset: 'assets/moves/dumbbell_row.mp4',
            ),
            WMove(
              id: 'lpw_c3',
              name: 'Lat Pulldown Wide Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt Dış Kısım',
              description: 'Geniş tutuş lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=CAwf7n6Luuc',
              gifAsset: 'assets/moves/Latpull_wide.mp4',
            ),
            WMove(
              id: 'lpc_c3',
              name: 'Lat Pulldown Close Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt İç Kısım',
              description: 'Dar veya nötr tutuşla lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=IAe1cHCQQPo',
              gifAsset: 'assets/moves/latpull_close.mp4',
            ),
            WMove(
              id: 'br_c3',
              name: 'Barbell Row',
              reps: '3 Set · 6-9 tekrar',
              targetMuscles: 'Genel Sırt Kalınlığı',
              description:
                  'Öne eğilerek bar ile göğse doğru çek. Sırt nötr, dizler hafif kırık.',
              videoUrl: 'https://youtube.com/watch?v=G8l_8chR5BE',
              gifAsset: 'assets/moves/barbell_row.mp4',
            ),
            WMove(
              id: 'shrug_c3',
              name: 'Shrug',
              reps: '3 Set · 12-15 tekrar',
              targetMuscles: 'Trapez Kasları',
              description: 'Omuzları kulağa doğru kaldır.',
              videoUrl: 'https://youtube.com/watch?v=g6qbq4Lf1FI',
              gifAsset: 'assets/moves/Shrug.mp4',
            ),
            WMove(
              id: 'dc_c3',
              name: 'Dumbbell Curl',
              reps: '3 Set · 8-12 tekrar',
              targetMuscles: 'Ön Kol, Biceps',
              description: 'Dambıl ile biceps curl.',
              videoUrl: 'https://youtube.com/watch?v=ykJmrZ5v0Oo',
              gifAsset: 'assets/moves/Curl.mp4',
            ),
            WMove(
              id: 'hc_c3',
              name: 'Hammer Curl',
              reps: '3 Set · 13-15 tekrar',
              targetMuscles: 'Ön Kol, Brachialis',
              description: 'Nötr tutuşla dambıl curl.',
              videoUrl: 'https://youtube.com/watch?v=zC3nLlEvin4',
              gifAsset: 'assets/moves/Hammer.mp4',
            ),
          ],
          4: [
            WMove(
              id: 'dr_c4',
              name: 'Dumbbell Row',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Sırt, Latissimus Dorsi',
              description: 'Tek elle dambıl row.',
              videoUrl: 'https://youtube.com/watch?v=roCP6wCXPqo',
              gifAsset: 'assets/moves/dumbbell_row.mp4',
            ),
            WMove(
              id: 'lpw_c4',
              name: 'Lat Pulldown Wide Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt Dış Kısım',
              description: 'Geniş tutuş lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=CAwf7n6Luuc',
              gifAsset: 'assets/moves/Latpull_wide.mp4',
            ),
            WMove(
              id: 'lpc_c4',
              name: 'Lat Pulldown Close Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt İç Kısım',
              description: 'Dar veya nötr tutuşla lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=IAe1cHCQQPo',
              gifAsset: 'assets/moves/latpull_close.mp4',
            ),
            WMove(
              id: 'br_c4',
              name: 'Barbell Row',
              reps: '3 Set · 6-9 tekrar',
              targetMuscles: 'Genel Sırt Kalınlığı',
              description: 'Öne eğilerek bar ile göğse çek.',
              videoUrl: 'https://youtube.com/watch?v=G8l_8chR5BE',
              gifAsset: 'assets/moves/barbell_row.mp4',
            ),
            WMove(
              id: 'shrug_c4',
              name: 'Shrug',
              reps: '3 Set · 12-15 tekrar',
              targetMuscles: 'Trapez Kasları',
              description: 'Omuzları kulağa doğru kaldır.',
              videoUrl: 'https://youtube.com/watch?v=g6qbq4Lf1FI',
              gifAsset: 'assets/moves/Shrug.mp4',
            ),
            WMove(
              id: 'dc_c4',
              name: 'Dumbbell Curl',
              reps: '2 Set · 8-12 tekrar',
              targetMuscles: 'Ön Kol, Biceps',
              description: 'Dambıl ile biceps curl.',
              videoUrl: 'https://youtube.com/watch?v=ykJmrZ5v0Oo',
              gifAsset: 'assets/moves/Curl.mp4',
            ),
            WMove(
              id: 'pc_c4',
              name: 'Preacher Curl',
              reps: '2 Set · 8-12 tekrar',
              targetMuscles: 'Ön Kol, Biceps İzolasyon',
              description:
                  'Preacher bankında dirsekler destekli biceps curl. Tam izolasyon sağlar.',
              videoUrl: 'https://youtube.com/watch?v=fIWP-FRFNU0',
              gifAsset: 'assets/moves/Preacher.mp4',
            ),
            WMove(
              id: 'hc_c4',
              name: 'Hammer Curl',
              reps: '3 Set · 13-15 tekrar',
              targetMuscles: 'Ön Kol, Brachialis',
              description: 'Nötr tutuşla dambıl curl.',
              videoUrl: 'https://youtube.com/watch?v=zC3nLlEvin4',
              gifAsset: 'assets/moves/Hammer.mp4',
            ),
          ],
          5: [
            WMove(
              id: 'dr_c5',
              name: 'Dumbbell Row',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Sırt, Latissimus Dorsi',
              description: 'Tek elle dambıl row.',
              videoUrl: 'https://youtube.com/watch?v=roCP6wCXPqo',
              gifAsset: 'assets/moves/dumbbell_row.mp4',
            ),
            WMove(
              id: 'dl_c5',
              name: 'Deadlift',
              reps: '4 Set · 5-7 tekrar',
              targetMuscles: 'Tüm Arka Zincir, Bel, Bacak, Sırt',
              description:
                  'Barı yerden kaldır, kalça menteşesi hareketi. Sırt nötr, topuklar yerde.',
              videoUrl: 'https://youtube.com/watch?v=op9kVnSso6Q',
              gifAsset: 'assets/moves/Deadlift.mp4',
            ),
            WMove(
              id: 'lpw_c5',
              name: 'Lat Pulldown Wide Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt Dış Kısım',
              description: 'Geniş tutuş lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=CAwf7n6Luuc',
              gifAsset: 'assets/moves/Latpull_wide.mp4',
            ),
            WMove(
              id: 'lpc_c5',
              name: 'Lat Pulldown Close Grip',
              reps: '2 Set · 10-12 tekrar',
              targetMuscles: 'Sırt İç Kısım',
              description: 'Dar veya nötr tutuşla lat pulldown.',
              videoUrl: 'https://youtube.com/watch?v=IAe1cHCQQPo',
              gifAsset: 'assets/moves/latpull_close.mp4',
            ),
            WMove(
              id: 'br_c5',
              name: 'Barbell Row',
              reps: '3 Set · 6-9 tekrar',
              targetMuscles: 'Genel Sırt Kalınlığı',
              description: 'Öne eğilerek bar ile göğse çek.',
              videoUrl: 'https://youtube.com/watch?v=G8l_8chR5BE',
              gifAsset: 'assets/moves/barbell_row.mp4',
            ),
            WMove(
              id: 'shrug_c5',
              name: 'Shrug',
              reps: '3 Set · 12-15 tekrar',
              targetMuscles: 'Trapez Kasları',
              description: 'Omuzları kulağa doğru kaldır.',
              videoUrl: 'https://youtube.com/watch?v=g6qbq4Lf1FI',
              gifAsset: 'assets/moves/Shrug.mp4',
            ),
            WMove(
              id: 'dc_c5',
              name: 'Dumbbell Curl',
              reps: '2 Set · 8-12 tekrar',
              targetMuscles: 'Ön Kol, Biceps',
              description: 'Dambıl ile biceps curl.',
              videoUrl: 'https://youtube.com/watch?v=ykJmrZ5v0Oo',
              gifAsset: 'assets/moves/Curl.mp4',
            ),
            WMove(
              id: 'pc_c5',
              name: 'Preacher Curl',
              reps: '2 Set · 8-12 tekrar',
              targetMuscles: 'Ön Kol, Biceps İzolasyon',
              description: 'Preacher bankında dirsekler destekli biceps curl.',
              videoUrl: 'https://youtube.com/watch?v=fIWP-FRFNU0',
              gifAsset: 'assets/moves/Preacher.mp4',
            ),
            WMove(
              id: 'hc_c5',
              name: 'Hammer Curl',
              reps: '3 Set · 13-15 tekrar',
              targetMuscles: 'Ön Kol, Brachialis',
              description: 'Nötr tutuşla dambıl curl.',
              videoUrl: 'https://youtube.com/watch?v=zC3nLlEvin4',
              gifAsset: 'assets/moves/Hammer.mp4',
            ),
          ],
        },
      ),
      WSubCategory(
        id: 'fg_legs',
        title: 'Bacak (Ön · Arka · Kalça · Kalf)',
        emoji:
            'assets/icons/ic_sub_lower.png', // ic_sub_legs.png eklenirse değiştirilebilir
        moves: const [],
        movesByLevel: {
          1: [
            WMove(
              id: 'sq_l1',
              name: 'Squat',
              reps: '3 Set · 6-8 tekrar',
              targetMuscles: 'Tüm Bacak ve Kalça',
              description:
                  'Smith makinesi veya serbest bar ile squat. Dizler ayak ucunu geçebilir.',
              videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
              gifAsset: 'assets/moves/Squat.mp4',
            ),
            WMove(
              id: 'le_l1',
              name: 'Leg Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön Bacak İzolasyon, Quadriceps',
              description:
                  'Leg extension makinesiyle dizleri düzelterek quadriceps kasını çalıştır.',
              videoUrl: 'https://youtube.com/watch?v=YyvSfVjQeL0',
              gifAsset: 'assets/moves/leg_ex.mp4',
            ),
            WMove(
              id: 'hab_l1',
              name: 'Hip Abduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'Dış Bacak, Kalça',
              description:
                  'Makinede bacakları dışarı doğru it. Kalça dış kaslarını izole eder.',
              videoUrl: 'https://youtube.com/watch?v=YhIhFHAXlMc',
              gifAsset: 'assets/moves/hip_ab.mp4',
            ),
            WMove(
              id: 'had_l1',
              name: 'Hip Adduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'İç Bacak',
              description:
                  'Makinede bacakları içe doğru sık. İç uyluk kaslarını izole eder.',
              videoUrl: 'https://youtube.com/watch?v=K0KgfAoRBKc',
              gifAsset: 'assets/moves/hip_add.mp4',
            ),
            WMove(
              id: 'cr_l1',
              name: 'Calf Raise',
              reps: '3 Set',
              targetMuscles: 'Baldır Kasları',
              description:
                  'Makine veya basamakta ayak parmak ucuna yüksel ve kontrollü in.',
              videoUrl: 'https://youtube.com/watch?v=-M4-G8p1fCI',
              gifAsset: 'assets/moves/Calf.mp4',
            ),
          ],
          2: [
            WMove(
              id: 'sq_l2',
              name: 'Squat',
              reps: '3 Set · 6-8 tekrar',
              targetMuscles: 'Tüm Bacak ve Kalça',
              description: 'Smith makinesi veya serbest bar ile squat.',
              videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
              gifAsset: 'assets/moves/Squat.mp4',
            ),
            WMove(
              id: 'le_l2',
              name: 'Leg Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön Bacak İzolasyon',
              description: 'Leg extension makinesiyle quadriceps.',
              videoUrl: 'https://youtube.com/watch?v=YyvSfVjQeL0',
              gifAsset: 'assets/moves/leg_ex.mp4',
            ),
            WMove(
              id: 'hab_l2',
              name: 'Hip Abduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'Dış Bacak, Kalça',
              description: 'Makinede bacakları dışarı doğru it.',
              videoUrl: 'https://youtube.com/watch?v=YhIhFHAXlMc',
              gifAsset: 'assets/moves/hip_ab.mp4',
            ),
            WMove(
              id: 'had_l2',
              name: 'Hip Adduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'İç Bacak',
              description: 'Makinede bacakları içe doğru sık.',
              videoUrl: 'https://youtube.com/watch?v=K0KgfAoRBKc',
              gifAsset: 'assets/moves/hip_add.mp4',
            ),
            WMove(
              id: 'cr_l2',
              name: 'Calf Raise',
              reps: '3 Set',
              targetMuscles: 'Baldır Kasları',
              description: 'Makine veya basamakta ayak parmak ucuna yüksel.',
              videoUrl: 'https://youtube.com/watch?v=-M4-G8p1fCI',
              gifAsset: 'assets/moves/Calf.mp4',
            ),
          ],
          3: [
            WMove(
              id: 'bsq_l3',
              name: 'Barbell Squat',
              reps: '3 Set · 6-8 tekrar',
              targetMuscles: 'Tüm Bacak ve Kalça, Serbest Ağırlık',
              description:
                  'Barı omuzda taşıyarak derin squat. Gövde dik, topuklar yerde.',
              videoUrl: 'https://youtube.com/watch?v=ultWZbUMPL8',
              gifAsset: 'assets/moves/barbell_Squat.mp4',
            ),
            WMove(
              id: 'le_l3',
              name: 'Leg Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön Bacak İzolasyon',
              description: 'Leg extension makinesiyle quadriceps.',
              videoUrl: 'https://youtube.com/watch?v=YyvSfVjQeL0',
              gifAsset: 'assets/moves/leg_ex.mp4',
            ),
            WMove(
              id: 'hab_l3',
              name: 'Hip Abduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'Dış Bacak, Kalça',
              description: 'Makinede bacakları dışarı it.',
              videoUrl: 'https://youtube.com/watch?v=YhIhFHAXlMc',
              gifAsset: 'assets/moves/hip_ab.mp4',
            ),
            WMove(
              id: 'had_l3',
              name: 'Hip Adduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'İç Bacak',
              description: 'Makinede bacakları içe doğru sık.',
              videoUrl: 'https://youtube.com/watch?v=K0KgfAoRBKc',
              gifAsset: 'assets/moves/hip_add.mp4',
            ),
            WMove(
              id: 'cr_l3',
              name: 'Calf Raise',
              reps: '3 Set',
              targetMuscles: 'Baldır Kasları',
              description: 'Makine veya basamakta ayak parmak ucuna yüksel.',
              videoUrl: 'https://youtube.com/watch?v=-M4-G8p1fCI',
              gifAsset: 'assets/moves/Calf.mp4',
            ),
            WMove(
              id: 'hkr_l3',
              name: 'Hanging Knee Raise',
              reps: 'Maks tekrar',
              targetMuscles: 'Alt Karın',
              description:
                  'Bardan sarkat, dizleri göğse doğru çek. Sallanmadan kontrollü yap.',
              videoUrl: 'https://youtube.com/watch?v=Pr1ieGZ5atk',
              gifAsset: 'assets/moves/knee_raise.mp4',
            ),
          ],
          4: [
            WMove(
              id: 'bsq_l4',
              name: 'Barbell Squat',
              reps: '3 Set · 6-8 tekrar',
              targetMuscles: 'Tüm Bacak ve Kalça',
              description: 'Barı omuzda taşıyarak derin squat.',
              videoUrl: 'https://youtube.com/watch?v=ultWZbUMPL8',
              gifAsset: 'assets/moves/barbell_Squat.mp4',
            ),
            WMove(
              id: 'le_l4',
              name: 'Leg Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön Bacak İzolasyon',
              description: 'Leg extension makinesiyle quadriceps.',
              videoUrl: 'https://youtube.com/watch?v=YyvSfVjQeL0',
              gifAsset: 'assets/moves/leg_ex.mp4',
            ),
            WMove(
              id: 'hab_l4',
              name: 'Hip Abduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'Dış Bacak, Kalça',
              description: 'Makinede bacakları dışarı it.',
              videoUrl: 'https://youtube.com/watch?v=YhIhFHAXlMc',
              gifAsset: 'assets/moves/hip_ab.mp4',
            ),
            WMove(
              id: 'had_l4',
              name: 'Hip Adduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'İç Bacak',
              description: 'Makinede bacakları içe doğru sık.',
              videoUrl: 'https://youtube.com/watch?v=K0KgfAoRBKc',
              gifAsset: 'assets/moves/hip_add.mp4',
            ),
            WMove(
              id: 'cr_l4',
              name: 'Calf Raise',
              reps: '3 Set',
              targetMuscles: 'Baldır Kasları',
              description: 'Makine veya basamakta ayak parmak ucuna yüksel.',
              videoUrl: 'https://youtube.com/watch?v=-M4-G8p1fCI',
              gifAsset: 'assets/moves/Calf.mp4',
            ),
            WMove(
              id: 'pbs_l4',
              name: 'Pause Back Squat',
              reps: 'Maks tekrar',
              targetMuscles: 'Ön Bacak, Kalça, Güç Odaklı',
              description:
                  'Barbell squat ama dip noktada 2-3 sn bekle. Güç ve kontrol geliştirir.',
              videoUrl: 'https://youtube.com/watch?v=R3MnLMtMQmM',
              gifAsset: 'assets/moves/pause_Squat.mp4',
            ),
          ],
          5: [
            WMove(
              id: 'bsq_l5',
              name: 'Barbell Squat',
              reps: '3 Set · 6-8 tekrar',
              targetMuscles: 'Tüm Bacak ve Kalça',
              description: 'Barı omuzda taşıyarak derin squat.',
              videoUrl: 'https://youtube.com/watch?v=ultWZbUMPL8',
              gifAsset: 'assets/moves/barbell_Squat.mp4',
            ),
            WMove(
              id: 'le_l5',
              name: 'Leg Extension',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Ön Bacak İzolasyon',
              description: 'Leg extension makinesiyle quadriceps.',
              videoUrl: 'https://youtube.com/watch?v=YyvSfVjQeL0',
              gifAsset: 'assets/moves/leg_ex.mp4',
            ),
            WMove(
              id: 'hab_l5',
              name: 'Hip Abduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'Dış Bacak, Kalça',
              description: 'Makinede bacakları dışarı it.',
              videoUrl: 'https://youtube.com/watch?v=YhIhFHAXlMc',
              gifAsset: 'assets/moves/hip_ab.mp4',
            ),
            WMove(
              id: 'had_l5',
              name: 'Hip Adduction Machine',
              reps: '3 Set · 10-12 tekrar',
              targetMuscles: 'İç Bacak',
              description: 'Makinede bacakları içe doğru sık.',
              videoUrl: 'https://youtube.com/watch?v=K0KgfAoRBKc',
              gifAsset: 'assets/moves/hip_add.mp4',
            ),
            WMove(
              id: 'cr_l5',
              name: 'Calf Raise',
              reps: '3 Set',
              targetMuscles: 'Baldır Kasları',
              description: 'Makine veya basamakta ayak parmak ucuna yüksel.',
              videoUrl: 'https://youtube.com/watch?v=-M4-G8p1fCI',
              gifAsset: 'assets/moves/Calf.mp4',
            ),
            WMove(
              id: 'ss_l5',
              name: 'Split Squat',
              reps: '3 Set · 8-10 tekrar',
              targetMuscles: 'Tek Bacak İzolasyon',
              description:
                  'Bir ayak arkada, öndeki bacakla tek taraflı squat yap. Her iki bacak için.',
              videoUrl: 'https://youtube.com/watch?v=2C-uNgKwPLE',
              gifAsset: 'assets/moves/split_Squat.mp4',
            ),
            WMove(
              id: 'pbs_l5',
              name: 'Pause Back Squat',
              reps: '3 Set · 6-8 tekrar',
              targetMuscles: 'Ön Bacak, Kalça, Güç Odaklı',
              description:
                  'Dip noktada 2-3 sn bekle. Güç ve kontrol geliştirir.',
              videoUrl: 'https://youtube.com/watch?v=R3MnLMtMQmM',
              gifAsset: 'assets/moves/pause_Squat.mp4',
            ),
          ],
        },
      ),
    ],
  ),
  WCategory(
    id: 'yoga',
    title: 'Yoga',
    emoji: 'assets/icons/ic_cat_yoga.png',
    description: 'Esneklik, denge ve güç için yoga akışları',
    subs: [
      WSubCategory(
        id: 'y_flex',
        title: 'Esneklik Akışı',
        emoji: 'assets/icons/ic_sub_flex.png',
        moves: [
          WMove(
            id: 'forwardfold',
            name: 'Forward Fold',
            targetMuscles: 'Hamstring, Alt Sırt',
            description:
                'Ayakta öne eğilerek elleri yere uzat. Dizleri hafif bükülebilir, boyun gevşek.',
            videoUrl: 'https://youtube.com/watch?v=g7Uhp5tpS9o',
            gifAsset: 'assets/moves/Forward.mp4',
          ),
          WMove(
            id: 'lizard',
            name: 'Happy Baby',
            targetMuscles: 'Kalça, İç Bacak',
            description:
                'Ön bacak 90°, arka diz yerde. Kalça açıcı derin streç. Her iki taraf için uygula.',
            videoUrl: 'https://youtube.com/watch?v=LFghqpYzAkU',
            gifAsset: 'assets/moves/Happybaby.mp4',
          ),
          WMove(
            id: 'butterfly',
            name: 'Butterfly Stretch',
            targetMuscles: 'İç Uyluk, Kasık',
            description:
                'Oturarak ayakları birleştir, dizleri yana aç, öne hafifçe eğil.',
            videoUrl: 'https://youtube.com/watch?v=bKuqbrHH-YE',
            gifAsset: 'assets/moves/Butterfly.mp4',
          ),
          WMove(
            id: 'pigeon',
            name: 'Pigeon Pose',
            targetMuscles: 'Piriformis, Kalça',
            description:
                'Ön bacak yatay, arka bacak uzanmış. Derin kalça streçi. Nefesle derinleş.',
            videoUrl: 'https://youtube.com/watch?v=4pKly2JojMw',
            gifAsset: 'assets/moves/Pigeon.mp4',
          ),
        ],
      ),
      WSubCategory(
        id: 'y_balance',
        title: 'Denge ve Güç',
        emoji: 'assets/icons/ic_sub_balance.png',
        moves: [
          WMove(
            id: 'warrior1',
            name: 'Warrior I',
            targetMuscles: 'Bacak, Core, Omuz',
            description:
                'Ön diz 90°, arka ayak 45°, kollar yukarı uzanmış. Kalçalar öne bakar.',
            videoUrl: 'https://youtube.com/watch?v=k-AlD0WLKPE',
            gifAsset: 'assets/moves/warrior_one.mp4',
          ),
          WMove(
            id: 'warrior2',
            name: 'Warrior II',
            targetMuscles: 'Bacak, Core',
            description:
                'Ön diz 90°, kollar yana açık, bakış ön ele. Kalçalar yana açık.',
            videoUrl: 'https://youtube.com/watch?v=4Ejz7IgODlU',
            gifAsset: 'assets/moves/warrior_two.mp4',
          ),
          WMove(
            id: 'treepose',
            name: 'Tree Pose',
            targetMuscles: 'Core, Denge',
            description:
                'Tek bacak üzerinde denge. Diğer ayak iç uylukta veya baldırda, asla diz üstünde olmaz.',
            videoUrl: 'https://youtube.com/watch?v=wdln9qWYloU',
            gifAsset: 'assets/moves/Tree.mp4',
          ),
          WMove(
            id: 'chairpose',
            name: 'Chair Pose',
            targetMuscles: 'Quadriceps, Core',
            description:
                'Sandalyede otururmuş gibi duruş. Kollar yukarı, omuzlar kulaktan uzak.',
            videoUrl: 'https://youtube.com/watch?v=cFEJe2nqkw0',
            gifAsset: 'assets/moves/Chair.mp4',
          ),
        ],
      ),
      WSubCategory(
        id: 'y_adv',
        title: 'İleri Akış',
        emoji: 'assets/icons/ic_sub_advanced.png',
        moves: [
          WMove(
            id: 'crowpose',
            name: 'Crow Pose',
            targetMuscles: 'Core, Omuz, Ön Kol',
            description:
                'Dizler üst kollarda, ayaklar yerden kaldırılmış denge pozu. Core sıkı tutulmalı.',
            videoUrl: 'https://youtube.com/watch?v=0J2gFlZFg3A',
            gifAsset: 'assets/moves/Crow.mp4',
          ),
          WMove(
            id: 'headstand',
            name: 'Headstand Prep',
            targetMuscles: 'Core, Omuz, Boyun',
            description:
                'Baş ve ön kollar üçgen oluşturur, bacaklar kademeli kaldırılır. Duvar destekli başla.',
            videoUrl: 'https://youtube.com/watch?v=Py55y1EjB_I',
            gifAsset: 'assets/moves/Headstand.mp4',
          ),
          WMove(
            id: 'wheelpose',
            name: 'Wheel Pose',
            targetMuscles: 'Sırt, Omuz, Core',
            description:
                'Köprü pozisyonunun tam versiyonu. Eller ve ayaklar yerde, vücut tam ark oluşturur.',
            videoUrl: 'https://youtube.com/watch?v=hFH7EbxMbdc',
            gifAsset: 'assets/moves/Wheel.mp4',
          ),
          WMove(
            id: 'split',
            name: 'Standing Split',
            targetMuscles: 'Hamstring, Kalça',
            description:
                'Öne eğilerek bir bacağı havaya kaldır. Dengeli ve kontrollü, her iki taraf için.',
            videoUrl: 'https://youtube.com/watch?v=W5gMxWFJ8_E',
            gifAsset: 'assets/moves/Standing.mp4',
          ),
        ],
      ),
    ],
  ),
  WCategory(
    id: 'meditation',
    title: 'Meditasyon',
    emoji: 'assets/icons/ic_cat_meditation.png',
    description: 'Zihin ve beden uyumu için farkındalık seansları',
    subs: [
      WSubCategory(
        id: 'med_breath',
        title: 'Nefes Farkındalığı',
        emoji: 'assets/icons/ic_sub_breath.png',
        moves: [
          WMove(
            id: 'box_breath',
            name: 'Box Nefes',
            targetMuscles: 'Diyafram, Sinir Sistemi',
            description:
                '4 say nefes al, 4 tut, 4 ver, 4 tut. Döngüyü 4-8 kez tekrarla. Sakinleştirici.',
            videoUrl: 'https://youtube.com/watch?v=tEmt1Znux58',
            gifAsset: 'assets/moves/box_breathing.gif',
          ),
          WMove(
            id: 'nefes478',
            name: '4-7-8 Nefes',
            targetMuscles: 'Parasempatik Sistem',
            description:
                '4 say al, 7 tut, 8 saniyede ver. Stresi ve kaygıyı hızla düşürür.',
            videoUrl: 'https://youtube.com/watch?v=gz4G31LGyog',
            gifAsset: 'assets/moves/478_breathing.gif',
          ),
          WMove(
            id: 'belly',
            name: 'Karın Nefesi',
            targetMuscles: 'Diyafram, Core',
            description:
                'Nefes alırken karnın şişmeli, göğüs hareketsiz kalmalı. Elin göbeğin üzerinde.',
            videoUrl: 'https://youtube.com/watch?v=Ua9yCGBJnV4',
            gifAsset: 'assets/moves/belly_breath.gif',
          ),
          WMove(
            id: 'alternate',
            name: 'Alternate Nostril',
            targetMuscles: 'Sinir Sistemi, Odak',
            description:
                'Bir burun deliğini kapat, diğerinden nefes al, değiştir. Dengeleyici etki.',
            videoUrl: 'https://youtube.com/watch?v=8VwufJrUhic',
            gifAsset: 'assets/moves/alternate_nostril.gif',
          ),
        ],
      ),
      WSubCategory(
        id: 'med_body',
        title: 'Vücut Tarama',
        emoji: 'assets/icons/ic_sub_body.png',
        moves: [
          WMove(
            id: 'bodyscan',
            name: 'Tam Vücut Tarama',
            targetMuscles: 'Zihinsel Farkındalık',
            description:
                'Baştan ayağa her bölgeye bilinçli odaklan, gerilimi hisset ve bırak.',
            videoUrl: 'https://youtube.com/watch?v=QS2yDmWk0vs',
            gifAsset: 'assets/moves/body_scan.gif',
          ),
          WMove(
            id: 'progrelax',
            name: 'Progresif Gevşeme',
            targetMuscles: 'Kas Gevşemesi',
            description:
                'Her kas grubunu sırayla kasıp bırak. Vücut tansiyonunu baştan ayağa dağıt.',
            videoUrl: 'https://youtube.com/watch?v=ihO02wUzgkc',
            gifAsset: 'assets/moves/progressive_relax.gif',
          ),
          WMove(
            id: 'vizscan',
            name: 'Görselleştirme',
            targetMuscles: 'Zihin-Beden Bağı',
            description:
                'Gözlerini kapat, sakin bir yer canlandır. Tüm duyularını dahil et, kokular, sesler.',
            videoUrl: 'https://youtube.com/watch?v=Jx9GL1OBVJA',
            gifAsset: 'assets/moves/visualization.gif',
          ),
          WMove(
            id: 'sirscan',
            name: 'Sırt Tarama',
            targetMuscles: 'Sırt, Omuz Gevşemesi',
            description:
                'Sırtının her bölümüne odaklan, nefesle gerilimi bırak. Özellikle üst sırt için.',
            videoUrl: 'https://youtube.com/watch?v=u4gZgnCy5ew',
            gifAsset: 'assets/moves/back_scan.gif',
          ),
        ],
      ),
      WSubCategory(
        id: 'med_visual',
        title: 'Zihinsel Canlandırma',
        emoji: 'assets/icons/ic_sub_visual.png',
        moves: [
          WMove(
            id: 'goalvis',
            name: 'Hedef Canlandırma',
            targetMuscles: 'Motivasyon, Odak',
            description:
                'Hedefine ulaştığını net olarak hayal et. Duygu ve görüntüleri mümkün olduğu kadar canlı tut.',
            videoUrl: 'https://youtube.com/watch?v=o0CHBN8Z9yY',
            gifAsset: 'assets/moves/goal_vis.gif',
          ),
          WMove(
            id: 'healingvis',
            name: 'Şifa Canlandırma',
            targetMuscles: 'İyileşme, Huzur',
            description:
                'Vücudunda altın bir ışık hayal et, her hücreyi iyileştirdiğini düşün.',
            videoUrl: 'https://youtube.com/watch?v=K0-GxoJ9Qis',
            gifAsset: 'assets/moves/healing_vis.gif',
          ),
          WMove(
            id: 'confvis',
            name: 'Güven Canlandırma',
            targetMuscles: 'Öz-güven, Mental Güç',
            description:
                'En güçlü halini hayal et. Duruşun, sesin ve enerjin nasıl? Hissini içselleştir.',
            videoUrl: 'https://youtube.com/watch?v=YQnqBkl3FWA',
            gifAsset: 'assets/moves/confidence_vis.gif',
          ),
          WMove(
            id: 'lovevis',
            name: 'Sevgi Meditasyonu',
            targetMuscles: 'Empati, Duygusal Denge',
            description:
                'Önce kendine, sonra sevdiklerine, sonra tüm canlılara sevgi gönder.',
            videoUrl: 'https://youtube.com/watch?v=sz7cpV7ERsM',
            gifAsset: 'assets/moves/loving_kindness.gif',
          ),
        ],
      ),
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  DURUM
// ─────────────────────────────────────────────────────────────────────────────
enum _WState { categories, subcategories, difficulty, active, complete }

// ─────────────────────────────────────────────────────────────────────────────
//  ANA WİDGET
// ─────────────────────────────────────────────────────────────────────────────
class WorkoutsTab extends StatefulWidget {
  const WorkoutsTab({super.key});
  @override
  State<WorkoutsTab> createState() => _WorkoutsTabState();
}

class _WorkoutsTabState extends State<WorkoutsTab>
    with TickerProviderStateMixin {
  _WState _state = _WState.categories;
  WCategory? _cat;
  WSubCategory? _sub;
  DifficultyInfo? _diff;

  int _activeIdx = 0;
  bool _isResting = false;
  int _restRemain = 0;
  Timer? _restTimer;

  final _stopwatch = Stopwatch();
  Timer? _chronoTimer;
  bool _chronoExpanded = false;
  late AnimationController _chronoCtrl;
  late Animation<double> _chronoAnim;
  late AnimationController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _chronoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _chronoAnim = CurvedAnimation(
      parent: _chronoCtrl,
      curve: Curves.easeInOutCubic,
    );
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _chronoCtrl.dispose();
    _confettiCtrl.dispose();
    _restTimer?.cancel();
    _chronoTimer?.cancel();
    super.dispose();
  }

  void _selectCat(WCategory c) => setState(() {
    _cat = c;
    _state = _WState.subcategories;
  });
  void _selectSub(WSubCategory s) => setState(() {
    _sub = s;
    _state = _WState.difficulty;
  });
  void _selectDiff(DifficultyInfo d) {
    setState(() {
      _diff = d;
      _activeIdx = 0;
      _isResting = false;
      _state = _WState.active;
    });
    _stopwatch
      ..reset()
      ..start();
    _chronoTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _goBack() {
    setState(() {
      switch (_state) {
        case _WState.subcategories:
          _state = _WState.categories;
          break;
        case _WState.difficulty:
          _state = _WState.subcategories;
          break;
        case _WState.active:
          _stopwatch.stop();
          _chronoTimer?.cancel();
          _restTimer?.cancel();
          _state = _WState.categories;
          break;
        case _WState.complete:
          _state = _WState.categories;
          break;
        case _WState.categories:
          break;
      }
    });
  }

  void _nextMove() {
    final moves = _sub!.movesForLevel(_diff!.level);
    if (_activeIdx >= moves.length - 1) {
      _stopwatch.stop();
      _chronoTimer?.cancel();
      _restTimer?.cancel();
      _chronoExpanded = true;
      _chronoCtrl.forward();
      setState(() => _state = _WState.complete);
      _confettiCtrl.forward(from: 0);
      return;
    }
    setState(() {
      _isResting = true;
      _restRemain = _diff!.restSeconds;
    });
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _restRemain--);
      if (_restRemain <= 0) {
        t.cancel();
        setState(() {
          _isResting = false;
          _activeIdx++;
        });
      }
    });
  }

  void _skipRest() {
    _restTimer?.cancel();
    setState(() {
      _isResting = false;
      _activeIdx++;
    });
  }

  void _toggleChrono() {
    setState(() => _chronoExpanded = !_chronoExpanded);
    _chronoExpanded ? _chronoCtrl.forward() : _chronoCtrl.reverse();
    if (_chronoExpanded) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _chronoExpanded && _state == _WState.active) {
          setState(() => _chronoExpanded = false);
          _chronoCtrl.reverse();
        }
      });
    }
  }

  String _chronoStr() {
    final e = _stopwatch.elapsed;
    return '${e.inMinutes.remainder(60).toString().padLeft(2, '0')}:${e.inSeconds.remainder(60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/workout_bg.png', fit: BoxFit.cover),
          Container(color: Colors.black.withValues(alpha: 0.58)),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0.04, 0),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(parent: anim, curve: Curves.easeOut),
                      ),
                  child: child,
                ),
              ),
              child: KeyedSubtree(key: ValueKey(_state), child: _buildScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreen() {
    switch (_state) {
      case _WState.categories:
        return _CategoriesScreen(cats: _kCategories, onSelect: _selectCat);
      case _WState.subcategories:
        return _SubCatScreen(cat: _cat!, onSelect: _selectSub, onBack: _goBack);
      case _WState.difficulty:
        return _DifficultyScreen(
          sub: _sub!,
          onSelect: _selectDiff,
          onBack: _goBack,
        );
      case _WState.active:
        return _ActiveScreen(
          sub: _sub!,
          diff: _diff!,
          activeIdx: _activeIdx,
          isResting: _isResting,
          restRemain: _restRemain,
          chronoStr: _chronoStr(),
          chronoExpanded: _chronoExpanded,
          chronoAnim: _chronoAnim,
          onNext: _nextMove,
          onSkipRest: _skipRest,
          onToggleChrono: _toggleChrono,
          onBack: _goBack,
        );
      case _WState.complete:
        return _CompleteScreen(
          sub: _sub!,
          diff: _diff!,
          elapsed: _chronoStr(),
          confetti: _confettiCtrl,
          onDone: _goBack,
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  EKRAN 1 — KATEGORİLER
// ─────────────────────────────────────────────────────────────────────────────
class _CategoriesScreen extends StatelessWidget {
  final List<WCategory> cats;
  final void Function(WCategory) onSelect;
  const _CategoriesScreen({required this.cats, required this.onSelect});

  static const _gradients = [
    [Color(0xFF1F4D3A), Color(0xFF0D2820)],
    [Color(0xFF2D1F4D), Color(0xFF160D28)],
    [Color(0xFF4D3A1F), Color(0xFF281E0D)],
    [Color(0xFF1F2D4D), Color(0xFF0D1628)],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _TopBar(title: 'Antrenman', subtitle: 'Ne yapmak istiyorsun?'),
        const SizedBox(height: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.86,
              ),
              itemCount: cats.length,
              itemBuilder: (_, i) => _CategoryCard(
                cat: cats[i],
                colors: _gradients[i % _gradients.length],
                onTap: () => onSelect(cats[i]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final WCategory cat;
  final List<Color> colors;
  final VoidCallback onTap;
  const _CategoryCard({
    required this.cat,
    required this.colors,
    required this.onTap,
  });
  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _p = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _p = true),
      onTapUp: (_) {
        setState(() => _p = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _p = false),
      child: AnimatedScale(
        scale: _p ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: _FrostCard(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.colors,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Image.asset(widget.cat.emoji, width: 40, height: 40),
                ),
              ),
              const Spacer(),
              Text(
                widget.cat.title,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _C.textLight,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 4),
              Text(
                widget.cat.description,
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  color: _C.muted,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${widget.cat.subs.length} program',
                    style: GoogleFonts.dmSans(
                      fontSize: 9.5,
                      color: _C.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: _C.accent,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  EKRAN 2 — ALT KATEGORİLER
// ─────────────────────────────────────────────────────────────────────────────
class _SubCatScreen extends StatelessWidget {
  final WCategory cat;
  final void Function(WSubCategory) onSelect;
  final VoidCallback onBack;
  const _SubCatScreen({
    required this.cat,
    required this.onSelect,
    required this.onBack,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TopBar(
          title: cat.title,
          subtitle: 'Program seç',
          onBack: onBack,
          emoji: cat.emoji,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
            itemCount: cat.subs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final sub = cat.subs[i];
              return _SubCatTile(sub: sub, onTap: () => onSelect(sub));
            },
          ),
        ),
      ],
    );
  }
}

class _SubCatTile extends StatefulWidget {
  final WSubCategory sub;
  final VoidCallback onTap;
  const _SubCatTile({required this.sub, required this.onTap});
  @override
  State<_SubCatTile> createState() => _SubCatTileState();
}

class _SubCatTileState extends State<_SubCatTile> {
  bool _p = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _p = true),
      onTapUp: (_) {
        setState(() => _p = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _p = false),
      child: AnimatedScale(
        scale: _p ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: _FrostCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Image.asset(widget.sub.emoji, width: 38, height: 38),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.sub.title,
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _C.textLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.sub.movesForLevel(1).length}+ hareket',
                      style: GoogleFonts.dmSans(fontSize: 11, color: _C.muted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _C.accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _C.accent.withValues(alpha: 0.40)),
                ),
                child: Text(
                  'Başla →',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: _C.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  EKRAN 3 — ZORLUK
// ─────────────────────────────────────────────────────────────────────────────
class _DifficultyScreen extends StatefulWidget {
  final WSubCategory sub;
  final void Function(DifficultyInfo) onSelect;
  final VoidCallback onBack;
  const _DifficultyScreen({
    required this.sub,
    required this.onSelect,
    required this.onBack,
  });
  @override
  State<_DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<_DifficultyScreen> {
  int _sel = 2;
  static const _cols = [
    _C.willow,
    Color(0xFF86E49D),
    _C.accent,
    Color(0xFFFFAA55),
    _C.accent2,
  ];

  @override
  Widget build(BuildContext context) {
    final diff = _difficulties[_sel];
    final isStandardHome = widget.sub.id.startsWith('fh_');
    return Column(
      children: [
        _TopBar(
          title: widget.sub.title,
          subtitle: 'Zorluk seviyesi',
          onBack: widget.onBack,
          emoji: widget.sub.emoji,
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: List.generate(5, (i) {
              final col = _cols[i];
              final active = i == _sel;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _sel = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: active ? 66 : 52,
                    decoration: BoxDecoration(
                      color: active
                          ? col.withValues(alpha: 0.28)
                          : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? col : _C.cardBorder,
                        width: active ? 2.0 : 1.0,
                      ),
                      boxShadow: active
                          ? [
                              BoxShadow(
                                color: col.withValues(alpha: 0.35),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: GoogleFonts.nunito(
                          fontSize: active ? 22 : 18,
                          fontWeight: FontWeight.w700,
                          color: active ? col : _C.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: _FrostCard(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _cols[_sel].withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _cols[_sel].withValues(alpha: 0.55),
                      ),
                    ),
                    child: Text(
                      diff.label,
                      style: GoogleFonts.nunito(
                        fontSize: 17,
                        color: _cols[_sel],
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _DiffStat(
                        'Set',
                        isStandardHome ? '${diff.sets}' : 'Değişken',
                        Icons.repeat_rounded,
                      ),
                      _DiffStat(
                        'Dinlenme',
                        isStandardHome ? '${diff.restSeconds} sn' : 'Kişisel',
                        Icons.timer_outlined,
                      ),
                      _DiffStat('Tür', diff.movesType, Icons.bolt_rounded),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(color: _C.cardBorder, height: 1),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Hareketler',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: _C.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...widget.sub
                      .movesForLevel(_sel + 1)
                      .map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Text(
                                '•',
                                style: TextStyle(
                                  color: _cols[_sel],
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  m.name,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: _C.textLight,
                                  ),
                                ),
                              ),
                              Text(
                                m.targetMuscles,
                                style: GoogleFonts.dmSans(
                                  fontSize: 9.5,
                                  color: _C.muted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
          child: _PrimaryBtn(
            label: 'Antrenmana Başla',
            icon: Icons.play_arrow_rounded,
            onTap: () => widget.onSelect(_difficulties[_sel]),
          ),
        ),
      ],
    );
  }
}

Widget _DiffStat(String label, String value, IconData icon) {
  return Expanded(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: _C.accent),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: _C.textLight,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 9.5, color: _C.muted),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  EKRAN 4 — AKTİF ANTRENMAN
// ─────────────────────────────────────────────────────────────────────────────
class _ActiveScreen extends StatelessWidget {
  final WSubCategory sub;
  final DifficultyInfo diff;
  final int activeIdx;
  final bool isResting;
  final int restRemain;
  final String chronoStr;
  final bool chronoExpanded;
  final Animation<double> chronoAnim;
  final VoidCallback onNext, onSkipRest, onToggleChrono, onBack;
  const _ActiveScreen({
    required this.sub,
    required this.diff,
    required this.activeIdx,
    required this.isResting,
    required this.restRemain,
    required this.chronoStr,
    required this.chronoExpanded,
    required this.chronoAnim,
    required this.onNext,
    required this.onSkipRest,
    required this.onToggleChrono,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final moves = sub.movesForLevel(diff.level);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(
            children: [
              _GlassBtn(
                onTap: onBack,
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: _C.textLight,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aktif Antrenman',
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: _C.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      sub.title,
                      style: GoogleFonts.nunito(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _C.textLight,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onToggleChrono,
                child: AnimatedBuilder(
                  animation: chronoAnim,
                  builder: (_, __) {
                    final w = 36 + (120.0 * chronoAnim.value);
                    return Container(
                      width: w,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _C.cardBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: _C.accent,
                          ),
                          if (chronoAnim.value > 0.3) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                chronoStr,
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: _C.accent,
                                ),
                                overflow: TextOverflow.clip,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (activeIdx + 1) / moves.length,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation<Color>(_C.willow),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            itemCount: moves.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) {
              final move = moves[i];
              return _MoveTile(
                move: move,
                active: i == activeIdx && !isResting,
                done: i < activeIdx,
                sets: diff.sets,
                onTap: () => _showModal(ctx, move),
              );
            },
          ),
        ),
        _BottomBar(
          isResting: isResting,
          restRemain: restRemain,
          restTotal: diff.restSeconds,
          isLast: activeIdx >= moves.length - 1,
          onNext: onNext,
          onSkip: onSkipRest,
        ),
      ],
    );
  }

  void _showModal(BuildContext ctx, WMove move) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MoveModal(move: move),
    );
  }
}

// ── Hareket kartı ─────────────────────────────────────────────────────────────
class _MoveTile extends StatelessWidget {
  final WMove move;
  final bool active, done;
  final int sets;
  final VoidCallback onTap;
  const _MoveTile({
    required this.move,
    required this.active,
    required this.done,
    required this.sets,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: active
              ? _C.activeBg
              : done
              ? Colors.white.withValues(alpha: 0.05)
              : _C.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active
                ? _C.activeBrd.withValues(alpha: 0.80)
                : done
                ? Colors.white.withValues(alpha: 0.10)
                : _C.cardBorder,
            width: active ? 2.0 : 1.0,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: _C.activeBrd.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _C.cardBorder),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: done
                    ? const Center(
                        child: Icon(Icons.check_circle_rounded,
                            color: _C.willow, size: 28))
                    : move.muscleAsset.isNotEmpty
                        ? Image.asset(
                            move.muscleAsset,
                            fit: BoxFit.contain,
                            width: 60,
                            height: 60,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.fitness_center_rounded,
                                  color: _C.muted, size: 28)),
                          )
                        : const Center(
                            child: Icon(Icons.fitness_center_rounded,
                                color: _C.muted, size: 28)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    move.name,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: done ? _C.muted : _C.textLight,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    move.targetMuscles,
                    style: GoogleFonts.dmSans(fontSize: 10, color: _C.muted),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _MiniTag(
                        move.reps.toLowerCase().contains('set')
                            ? move.reps
                            : '${sets} Set · ${move.reps}',
                      ),
                      const SizedBox(width: 6),
                      _MiniTag('Detay', accent: true),
                    ],
                  ),
                ],
              ),
            ),
            if (active)
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.activeBrd,
                  boxShadow: [
                    BoxShadow(
                      color: _C.activeBrd.withValues(alpha: 0.70),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            if (done)
              const Icon(
                Icons.check_circle_rounded,
                color: _C.willow,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

// ── Alt aksiyon barı ──────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final bool isResting, isLast;
  final int restRemain, restTotal;
  final VoidCallback onNext, onSkip;
  const _BottomBar({
    required this.isResting,
    required this.isLast,
    required this.restRemain,
    required this.restTotal,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
      margin: const EdgeInsets.fromLTRB(18, 4, 18, 16),
      height: isResting ? 80 : 60,
      decoration: BoxDecoration(
        color: _C.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _C.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: isResting
            ? _RestBar(remain: restRemain, total: restTotal, onSkip: onSkip)
            : _NextBar(isLast: isLast, onNext: onNext),
      ),
    );
  }
}

class _RestBar extends StatelessWidget {
  final int remain, total;
  final VoidCallback onSkip;
  const _RestBar({
    required this.remain,
    required this.total,
    required this.onSkip,
  });
  @override
  Widget build(BuildContext context) {
    final p = (remain / total).clamp(0.0, 1.0);
    return Stack(
      children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: p,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _C.willow.withValues(alpha: 0.28),
                      _C.willow.withValues(alpha: 0.08),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(Icons.timer_outlined, color: _C.willow, size: 18),
              const SizedBox(width: 8),
              Text(
                'Dinlenme  $remain sn',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _C.willow,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onSkip,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _C.willow.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _C.willow.withValues(alpha: 0.50),
                    ),
                  ),
                  child: Text(
                    'Geç →',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _C.willow,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NextBar extends StatelessWidget {
  final bool isLast;
  final VoidCallback onNext;
  const _NextBar({required this.isLast, required this.onNext});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isLast
                  ? 'Son hareketi tamamladın mı?'
                  : 'Hareketi tamamladın mı?',
              style: GoogleFonts.dmSans(fontSize: 13, color: _C.textLight),
            ),
          ),
          GestureDetector(
            onTap: onNext,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isLast
                      ? [_C.accent, _C.accent2]
                      : [
                          _C.accent.withValues(alpha: 0.90),
                          _C.accent.withValues(alpha: 0.60),
                        ],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _C.accent.withValues(alpha: 0.30),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                isLast ? 'Bitir 🏆' : 'İleri →',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A2E),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  MODAL — HAREKET DETAYI
// ─────────────────────────────────────────────────────────────────────────────
class _MoveModal extends StatelessWidget {
  final WMove move;
  const _MoveModal({required this.move});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1535), Color(0xFF0D1A30)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _C.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: _C.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity, height: 180,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _C.cardBorder),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: move.gifAsset.isNotEmpty
                    ? _LoopingVideo(assetPath: move.gifAsset)
                    : const Center(
                        child: Icon(Icons.fitness_center_rounded,
                            size: 48, color: _C.muted)),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        move.name,
                        style: GoogleFonts.nunito(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _C.textLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 13,
                            color: _C.accent2,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              move.targetMuscles,
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: _C.accent2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (move.reps.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _MiniTag(move.reps, accent: true),
                      ],
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    if (move.videoUrl.isEmpty) return;
                    final uri = Uri.parse(move.videoUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    } else if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: const Color(0xFF1E1535),
                          content: Text(
                            'Video açılamadı',
                            style: GoogleFonts.dmSans(color: _C.textLight),
                          ),
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF0000), Color(0xFFCC0000)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withValues(alpha: 0.40),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(color: _C.cardBorder, height: 1),
            const SizedBox(height: 12),
            Text(
              move.description,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: _C.textLight.withValues(alpha: 0.85),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            _PrimaryBtn(
              label: 'Kapat',
              icon: Icons.close_rounded,
              onTap: () => Navigator.pop(context),
              color: _C.cardBg,
              textColor: _C.textLight,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  EKRAN 5 — TAMAMLANDI + KONFETİ
// ─────────────────────────────────────────────────────────────────────────────
class _CompleteScreen extends StatelessWidget {
  final WSubCategory sub;
  final DifficultyInfo diff;
  final String elapsed;
  final AnimationController confetti;
  final VoidCallback onDone;
  const _CompleteScreen({
    required this.sub,
    required this.diff,
    required this.elapsed,
    required this.confetti,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: confetti,
              builder: (_, __) => CustomPaint(
                painter: _ConfettiPainter(progress: confetti.value),
              ),
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [_C.accent, _C.accent2],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _C.accent.withValues(alpha: 0.45),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/icons/ic_trophy.png',
                    width: 56,
                    height: 56,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Harika iş!',
                  style: GoogleFonts.nunito(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: _C.accent,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${sub.title} antrenmanını\nbaşarıyla tamamladın!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    color: _C.textLight,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                _FrostCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _CStat('Süre', elapsed, Icons.timer_outlined),
                      Container(width: 1, height: 36, color: _C.cardBorder),
                      _CStat('Set', '${diff.sets}', Icons.repeat_rounded),
                      Container(width: 1, height: 36, color: _C.cardBorder),
                      _CStat('Zorluk', diff.label, Icons.bolt_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _PrimaryBtn(
                  label: 'Ana Sayfaya Dön',
                  icon: Icons.home_rounded,
                  onTap: onDone,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Widget _CStat(String label, String val, IconData icon) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: _C.accent),
      const SizedBox(height: 4),
      Text(
        val,
        style: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: _C.textLight,
        ),
        textAlign: TextAlign.center,
      ),
      Text(
        label,
        style: GoogleFonts.dmSans(fontSize: 9.5, color: _C.muted),
        textAlign: TextAlign.center,
      ),
    ],
  );
}

// ─── Konfeti painter ─────────────────────────────────────────────────────────
class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter({required this.progress});
  static const _cols = [
    _C.accent,
    _C.accent2,
    _C.willow,
    Color(0xFF88CCFF),
    Color(0xFFFFAACC),
  ];
  @override
  void paint(Canvas canvas, Size s) {
    if (progress <= 0 || progress >= 0.95) return;
    for (int i = 0; i < 60; i++) {
      final seed = i * 1237;
      final startX = (seed * 0.0131 % 1.0) * s.width;
      final xOff = math.sin(progress * math.pi * 2 + i) * 40;
      final y = s.height * progress * (0.4 + (seed * 0.0091 % 0.6));
      final sz = 4 + (seed * 0.007 % 6);
      final col = _cols[i % _cols.length].withValues(alpha: 1.0 - progress);
      canvas.save();
      canvas.translate(startX + xOff, y);
      canvas.rotate(progress * math.pi * 4 + i.toDouble());
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: sz, height: sz * 0.5),
        Paint()..color = col,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter o) => o.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
//  ORTAK WİDGET'LAR
// ─────────────────────────────────────────────────────────────────────────────

class _FrostCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Gradient? gradient;
  const _FrostCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      gradient: gradient,
      color: gradient == null
          ? Colors.white.withValues(alpha: 0.22)
          : null, // ← senin tasarım değişikliğin
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _C.cardBorder),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 18,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

class _TopBar extends StatelessWidget {
  final String title, subtitle;
  final String? emoji;
  final VoidCallback? onBack;
  const _TopBar({
    required this.title,
    required this.subtitle,
    this.emoji,
    this.onBack,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (onBack != null) ...[
          _GlassBtn(
            onTap: onBack!,
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: _C.textLight,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: GoogleFonts.dmSans(
                  fontSize: 10.5,
                  color: _C.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (emoji != null) ...[
                    emoji!.startsWith('assets/')
                        ? Image.asset(emoji!, width: 30, height: 30)
                        : Text(emoji!, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      title,
                      style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _C.textLight,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PrimaryBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color, textColor;
  const _PrimaryBtn({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
    this.textColor,
  });
  @override
  State<_PrimaryBtn> createState() => _PrimaryBtnState();
}

class _PrimaryBtnState extends State<_PrimaryBtn> {
  bool _p = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _p = true),
      onTapUp: (_) {
        setState(() => _p = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _p = false),
      child: AnimatedScale(
        scale: _p ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: widget.color == null
                ? const LinearGradient(colors: [_C.accent, _C.accent2])
                : null,
            color: widget.color,
            borderRadius: BorderRadius.circular(18),
            border: widget.color != null
                ? Border.all(color: _C.cardBorder)
                : null,
            boxShadow: widget.color == null
                ? [
                    BoxShadow(
                      color: _C.accent.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: 18,
                color: widget.textColor ?? const Color(0xFF1A1A2E),
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: widget.textColor ?? const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String text;
  final bool accent;
  const _MiniTag(this.text, {this.accent = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: accent
          ? _C.accent.withValues(alpha: 0.18)
          : Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(
        color: accent ? _C.accent.withValues(alpha: 0.40) : _C.cardBorder,
      ),
    ),
    child: Text(
      text,
      style: GoogleFonts.dmSans(
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: accent ? _C.accent : _C.muted,
      ),
    ),
  );
}

class _GlassBtn extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _GlassBtn({required this.child, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _C.cardBg,
        border: Border.all(color: _C.cardBorder),
      ),
      child: Center(child: child),
    ),
  );
}

class _LoopingVideo extends StatefulWidget {
  final String assetPath;
  const _LoopingVideo({required this.assetPath});
  @override
  State<_LoopingVideo> createState() => _LoopingVideoState();
}

class _LoopingVideoState extends State<_LoopingVideo> {
  late VideoPlayerController _ctrl;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.asset(widget.assetPath)
      ..setLooping(true)
      ..setVolume(0)           // sessiz
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _ready = true);
          _ctrl.play();
        }
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Center(
        child: CircularProgressIndicator(color: _C.accent, strokeWidth: 2));
    }
    return AspectRatio(
      aspectRatio: _ctrl.value.aspectRatio,
      child: VideoPlayer(_ctrl),
    );
  }
}