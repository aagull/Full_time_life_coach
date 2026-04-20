// ─────────────────────────────────────────────────────────────────────────────
//  workouts_tab.dart   –  lib/workouts_tab.dart
//
//  KURULUM  (pubspec.yaml):
//    dependencies:
//      google_fonts: ^6.2.1
//      url_launcher: ^6.2.5        ← video linkleri için
//
//    flutter:
//      assets:
//        - assets/workouts_bg.png        ← arka plan görseliniz
//        - assets/moves/                 ← hareket GIF klasörü
//        - assets/lottie/confetti.json   ← konfeti (lottie_flutter ile)
//
//  home_screen.dart'ta:
//    import 'workouts_tab.dart';
//    screen: const WorkoutsTab(),   ← _WorkoutsPlaceholder yerine
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  const WSubCategory({
    required this.id,
    required this.title,
    required this.emoji,
    required this.moves,
  });
}

class WMove {
  final String id, name, targetMuscles, description, videoUrl, gifAsset;
  const WMove({
    required this.id,
    required this.name,
    required this.targetMuscles,
    required this.description,
    required this.videoUrl,
    required this.gifAsset,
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
    sets: 5,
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
        title: 'Üst Vücut (İtiş)',
        emoji: 'assets/icons/ic_sub_upper.png',
        moves: [
          WMove(
            id: 'pushup',
            name: 'Şınav',
            targetMuscles: 'Göğüs, Triceps, Omuz',
            description:
                'Yere paralel pozisyonda, elleri omuz genişliğinde açarak göğsü yere indirip kaldır. Sırt düz, core sıkı olmalı.',
            videoUrl: 'https://youtube.com/watch?v=IODxDxX7oi4',
            gifAsset: 'assets/moves/pushup.gif',
          ),
          WMove(
            id: 'diamond',
            name: 'Elmas Şınav',
            targetMuscles: 'Triceps, İç Göğüs',
            description:
                'Elleri birbirine yakın, parmaklar elmas şekli oluşturacak şekilde yerleştir. Triceps ağırlıklı çalışır.',
            videoUrl: 'https://youtube.com/watch?v=J0DXZ_RJmQo',
            gifAsset: 'assets/moves/diamond_pushup.gif',
          ),
          WMove(
            id: 'pikepush',
            name: 'Pike Şınav',
            targetMuscles: 'Omuz, Üst Sırt',
            description:
                'Kalçalar havada ters V şeklinde. Baş yere bakarak omuzları çalıştırır.',
            videoUrl: 'https://youtube.com/watch?v=sposDXWEB0A',
            gifAsset: 'assets/moves/pike_pushup.gif',
          ),
          WMove(
            id: 'dip_chair',
            name: 'Sandalye Dip',
            targetMuscles: 'Triceps, Ön Omuz',
            description:
                'Sırtı sandalyeye dönük, ellerle desteklenerek vücut aşağı-yukarı hareket ettirilir.',
            videoUrl: 'https://youtube.com/watch?v=0326dy_-CzM',
            gifAsset: 'assets/moves/chair_dip.gif',
          ),
        ],
      ),
      WSubCategory(
        id: 'fh_lower',
        title: 'Alt Vücut',
        emoji: 'assets/icons/ic_sub_lower.png',
        moves: [
          WMove(
            id: 'squat',
            name: 'Squat',
            targetMuscles: 'Quadriceps, Glutes',
            description:
                'Ayaklar omuz genişliğinde, diz 90° bükülerek çömel ve kalk. Topuklar yerden kalkmaz.',
            videoUrl: 'https://youtube.com/watch?v=aclHkVaku9U',
            gifAsset: 'assets/moves/squat.gif',
          ),
          WMove(
            id: 'lunge',
            name: 'Lunge',
            targetMuscles: 'Quadriceps, Glutes',
            description:
                'Bir adım ileri at, arka diz yere yaklaşacak şekilde çömel, geri dön. Her iki bacak için tekrarla.',
            videoUrl: 'https://youtube.com/watch?v=D7KaRcUTQeE',
            gifAsset: 'assets/moves/lunge.gif',
          ),
          WMove(
            id: 'glute_br',
            name: 'Glute Bridge',
            targetMuscles: 'Glutes, Hamstring',
            description:
                'Sırt üstü yatarak kalçaları yukarı kaldır ve sık. Üst sırt ve omuzlar yerde kalır.',
            videoUrl: 'https://youtube.com/watch?v=OUgsJ8-Vi0E',
            gifAsset: 'assets/moves/glute_bridge.gif',
          ),
          WMove(
            id: 'calf_r',
            name: 'Calf Raise',
            targetMuscles: 'Baldır Kasları',
            description:
                'Ayak parmaklarının üzerine yüksel ve kontrollü indir. Denge için duvara tutunabilirsin.',
            videoUrl: 'https://youtube.com/watch?v=-M4-G8p1fCI',
            gifAsset: 'assets/moves/calf_raise.gif',
          ),
        ],
      ),
      WSubCategory(
        id: 'fh_core',
        title: 'Karın (Core)',
        emoji: 'assets/icons/ic_calories_fire.png',
        moves: [
          WMove(
            id: 'plank',
            name: 'Plank',
            targetMuscles: 'Core, Omuz, Sırt',
            description:
                'Ön kol ve ayak parmakları üzerinde vücudu düz tut. Kalça ne yukarıda ne aşağıda, nefes düzenli.',
            videoUrl: 'https://youtube.com/watch?v=ASdvN_XEl_c',
            gifAsset: 'assets/moves/plank.gif',
          ),
          WMove(
            id: 'crunch',
            name: 'Crunch',
            targetMuscles: 'Rectus Abdominis',
            description:
                'Sırt üstü yatarak omuzları yerden kaldır. Beli zeminden ayırma, sadece üst karın kasıl.',
            videoUrl: 'https://youtube.com/watch?v=Xyd_fa5zoEU',
            gifAsset: 'assets/moves/crunch.gif',
          ),
          WMove(
            id: 'mountcl',
            name: 'Mountain Climber',
            targetMuscles: 'Core, Omuz, Kalça',
            description:
                'Şınav pozisyonunda dizleri sırayla göğse çek. Hızlı ve kontrollü ritimde yap.',
            videoUrl: 'https://youtube.com/watch?v=nmwgirgXLYM',
            gifAsset: 'assets/moves/mountain_climber.gif',
          ),
          WMove(
            id: 'legraise',
            name: 'Leg Raise',
            targetMuscles: 'Alt Karın',
            description:
                'Sırt üstü yatarak bacakları düz tutarak 90°\'ye kaldır, kontrollü indir. Bel zeminden kalkmasın.',
            videoUrl: 'https://youtube.com/watch?v=JB2oyawG9KI',
            gifAsset: 'assets/moves/leg_raise.gif',
          ),
        ],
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
        title: 'Push (İtiş)',
        emoji: 'assets/icons/ic_sub_push.png',
        moves: [
          WMove(
            id: 'bench',
            name: 'Bench Press',
            targetMuscles: 'Göğüs, Triceps',
            description:
                'Düz bankta bar ile göğüse indirip kaldır. Omuzlar bankta sabit, köprü yapma.',
            videoUrl: 'https://youtube.com/watch?v=rT7DgCr-3pg',
            gifAsset: 'assets/moves/bench_press.gif',
          ),
          WMove(
            id: 'ohpress',
            name: 'Overhead Press',
            targetMuscles: 'Omuz, Triceps',
            description:
                'Ayakta veya oturarak bar/dambıl ile başın üstüne kaldır. Bel aşırı bükülmemeli.',
            videoUrl: 'https://youtube.com/watch?v=2yjwXTZQDDI',
            gifAsset: 'assets/moves/overhead_press.gif',
          ),
          WMove(
            id: 'inclbp',
            name: 'İnkline Bench',
            targetMuscles: 'Üst Göğüs, Omuz',
            description:
                '45° eğik bankta bench press. Üst göğüs ve ön omzu hedefler.',
            videoUrl: 'https://youtube.com/watch?v=DbFgADa2PL8',
            gifAsset: 'assets/moves/incline_bench.gif',
          ),
          WMove(
            id: 'tricep_d',
            name: 'Tricep Dips',
            targetMuscles: 'Triceps, Alt Göğüs',
            description:
                'Paralel barlarda vücudu aşağı-yukarı hareket ettir. Dirsekler geriye baksın.',
            videoUrl: 'https://youtube.com/watch?v=2z8JmcrW-As',
            gifAsset: 'assets/moves/tricep_dips.gif',
          ),
        ],
      ),
      WSubCategory(
        id: 'fg_pull',
        title: 'Pull (Çekiş)',
        emoji: 'assets/icons/ic_sub_pull.png',
        moves: [
          WMove(
            id: 'pullup',
            name: 'Pull-Up',
            targetMuscles: 'Latissimus, Biceps',
            description:
                'Bardan tutunarak vücudu çene bar hizasına çek. Omuz bıçakları birbirine yaklaşmalı.',
            videoUrl: 'https://youtube.com/watch?v=eGo4IYlbE5g',
            gifAsset: 'assets/moves/pullup.gif',
          ),
          WMove(
            id: 'barrow',
            name: 'Barbell Row',
            targetMuscles: 'Sırt, Biceps',
            description:
                'Öne eğilerek bar ile göğse doğru çek. Sırt nötr, dirsekler vücuda yakın.',
            videoUrl: 'https://youtube.com/watch?v=G8l_8chR5BE',
            gifAsset: 'assets/moves/barbell_row.gif',
          ),
          WMove(
            id: 'latpd',
            name: 'Lat Pulldown',
            targetMuscles: 'Latissimus, Trap',
            description:
                'Kablolu makinede geniş bar ile göğse doğru çek. Gövde hafif geriye eğik.',
            videoUrl: 'https://youtube.com/watch?v=CAwf7n6Luuc',
            gifAsset: 'assets/moves/lat_pulldown.gif',
          ),
          WMove(
            id: 'facepl',
            name: 'Face Pull',
            targetMuscles: 'Arka Omuz, Rhomboid',
            description:
                'Kablo ile yüze doğru çek, dirsekler omuz hizasında veya üstünde. Postür için mükemmel.',
            videoUrl: 'https://youtube.com/watch?v=rep-qVOkqgk',
            gifAsset: 'assets/moves/face_pull.gif',
          ),
        ],
      ),
      WSubCategory(
        id: 'fg_legs',
        title: 'Legs (Bacak)',
        emoji: 'assets/icons/ic_sub_lower.png',
        moves: [
          WMove(
            id: 'bsquat',
            name: 'Barbell Squat',
            targetMuscles: 'Quadriceps, Glutes',
            description:
                'Bar omuzlarda, derin squat yap. Göğüs dik, diz ayak ucunu geçebilir.',
            videoUrl: 'https://youtube.com/watch?v=ultWZbUMPL8',
            gifAsset: 'assets/moves/barbell_squat.gif',
          ),
          WMove(
            id: 'rdl',
            name: 'Romanian DL',
            targetMuscles: 'Hamstring, Glutes',
            description:
                'Bacaklar hafif büküklükte bar ile kalça menteşesi yap. Hamstringi hissederek iner.',
            videoUrl: 'https://youtube.com/watch?v=7j-2GxBjTOk',
            gifAsset: 'assets/moves/rdl.gif',
          ),
          WMove(
            id: 'legpress',
            name: 'Leg Press',
            targetMuscles: 'Quadriceps, Glutes',
            description:
                'Makinede bacakları itiş hareketi. Diz tam kilitlenmemeli, nefes kontrolüne dikkat.',
            videoUrl: 'https://youtube.com/watch?v=IZxyjW7MPJQ',
            gifAsset: 'assets/moves/leg_press.gif',
          ),
          WMove(
            id: 'legeext',
            name: 'Leg Extension',
            targetMuscles: 'Quadriceps (izole)',
            description:
                'Makinede dizleri düzelterek quadriceps kasını çalıştır. Kontrollü indir.',
            videoUrl: 'https://youtube.com/watch?v=YyvSfVjQeL0',
            gifAsset: 'assets/moves/leg_extension.gif',
          ),
        ],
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
            gifAsset: 'assets/moves/forward_fold.gif',
          ),
          WMove(
            id: 'lizard',
            name: 'Lizard Pose',
            targetMuscles: 'Kalça, İç Bacak',
            description:
                'Ön bacak 90°, arka diz yerde. Kalça açıcı derin streç. Her iki taraf için uygula.',
            videoUrl: 'https://youtube.com/watch?v=LFghqpYzAkU',
            gifAsset: 'assets/moves/lizard_pose.gif',
          ),
          WMove(
            id: 'butterfly',
            name: 'Butterfly Stretch',
            targetMuscles: 'İç Uyluk, Kasık',
            description:
                'Oturarak ayakları birleştir, dizleri yana aç, öne hafifçe eğil.',
            videoUrl: 'https://youtube.com/watch?v=bKuqbrHH-YE',
            gifAsset: 'assets/moves/butterfly.gif',
          ),
          WMove(
            id: 'pigeon',
            name: 'Pigeon Pose',
            targetMuscles: 'Piriformis, Kalça',
            description:
                'Ön bacak yatay, arka bacak uzanmış. Derin kalça streçi. Nefesle derinleş.',
            videoUrl: 'https://youtube.com/watch?v=4pKly2JojMw',
            gifAsset: 'assets/moves/pigeon_pose.gif',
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
            gifAsset: 'assets/moves/warrior1.gif',
          ),
          WMove(
            id: 'warrior2',
            name: 'Warrior II',
            targetMuscles: 'Bacak, Core',
            description:
                'Ön diz 90°, kollar yana açık, bakış ön ele. Kalçalar yana açık.',
            videoUrl: 'https://youtube.com/watch?v=4Ejz7IgODlU',
            gifAsset: 'assets/moves/warrior2.gif',
          ),
          WMove(
            id: 'treepose',
            name: 'Tree Pose',
            targetMuscles: 'Core, Denge',
            description:
                'Tek bacak üzerinde denge. Diğer ayak iç uylukta veya baldırda, asla diz üstünde olmaz.',
            videoUrl: 'https://youtube.com/watch?v=wdln9qWYloU',
            gifAsset: 'assets/moves/tree_pose.gif',
          ),
          WMove(
            id: 'chairpose',
            name: 'Chair Pose',
            targetMuscles: 'Quadriceps, Core',
            description:
                'Sandalyede otururmuş gibi duruş. Kollar yukarı, omuzlar kulaktan uzak.',
            videoUrl: 'https://youtube.com/watch?v=cFEJe2nqkw0',
            gifAsset: 'assets/moves/chair_pose.gif',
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
            gifAsset: 'assets/moves/crow_pose.gif',
          ),
          WMove(
            id: 'headstand',
            name: 'Headstand Prep',
            targetMuscles: 'Core, Omuz, Boyun',
            description:
                'Baş ve ön kollar üçgen oluşturur, bacaklar kademeli kaldırılır. Duvar destekli başla.',
            videoUrl: 'https://youtube.com/watch?v=Py55y1EjB_I',
            gifAsset: 'assets/moves/headstand.gif',
          ),
          WMove(
            id: 'wheelpose',
            name: 'Wheel Pose',
            targetMuscles: 'Sırt, Omuz, Core',
            description:
                'Köprü pozisyonunun tam versiyonu. Eller ve ayaklar yerde, vücut tam ark oluşturur.',
            videoUrl: 'https://youtube.com/watch?v=hFH7EbxMbdc',
            gifAsset: 'assets/moves/wheel_pose.gif',
          ),
          WMove(
            id: 'split',
            name: 'Standing Split',
            targetMuscles: 'Hamstring, Kalça',
            description:
                'Öne eğilerek bir bacağı havaya kaldır. Dengeli ve kontrollü, her iki taraf için.',
            videoUrl: 'https://youtube.com/watch?v=W5gMxWFJ8_E',
            gifAsset: 'assets/moves/standing_split.gif',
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
    final moves = _sub!.moves;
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
    return '${e.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
        '${e.inSeconds.remainder(60).toString().padLeft(2, '0')}';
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
                      '${widget.sub.moves.length} hareket',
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
    return Column(
      children: [
        _TopBar(
          title: widget.sub.title,
          subtitle: 'Zorluk seviyesi',
          onBack: widget.onBack,
          emoji: widget.sub.emoji,
        ),
        const SizedBox(height: 20),

        // Seviye balonları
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
                  // Rozet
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
                      _DiffStat('Set', '${diff.sets}', Icons.repeat_rounded),
                      _DiffStat(
                        'Dinlenme',
                        '${diff.restSeconds} sn',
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
                  ...widget.sub.moves.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Text(
                            '•',
                            style: TextStyle(color: _cols[_sel], fontSize: 14),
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
    return Column(
      children: [
        // Üst bar + kronometre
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
              // Kronometre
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

        // İlerleme çubuğu
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (activeIdx + 1) / sub.moves.length,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation<Color>(_C.willow),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Hareket listesi
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            itemCount: sub.moves.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) {
              final move = sub.moves[i];
              final active = i == activeIdx && !isResting;
              final done = i < activeIdx;
              return _MoveTile(
                move: move,
                active: active,
                done: done,
                sets: diff.sets,
                onTap: () => _showModal(ctx, move),
              );
            },
          ),
        ),

        // Alt bar
        _BottomBar(
          isResting: isResting,
          restRemain: restRemain,
          restTotal: diff.restSeconds,
          isLast: activeIdx >= sub.moves.length - 1,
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
            // Görsel / GIF alanı
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _C.cardBorder),
              ),
              // TODO: Image.asset(move.gifAsset, fit:BoxFit.cover)
              child: Center(
                child: Icon(
                  done
                      ? Icons.check_circle_rounded
                      : Icons.fitness_center_rounded,
                  color: done ? _C.willow : _C.muted,
                  size: 28,
                ),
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
                      _MiniTag('${sets} set'),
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

            // Büyük animasyon alanı
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _C.cardBorder),
              ),
              // TODO: Image.asset(move.gifAsset, fit:BoxFit.contain)
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.fitness_center_rounded,
                    size: 48,
                    color: _C.muted,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Animasyon / GIF buraya',
                    style: GoogleFonts.dmSans(fontSize: 11, color: _C.muted),
                  ),
                  Text(
                    move.gifAsset,
                    style: GoogleFonts.dmSans(
                      fontSize: 9,
                      color: _C.muted.withValues(alpha: 0.60),
                    ),
                  ),
                ],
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
                    ],
                  ),
                ),
                // YouTube video butonu
                GestureDetector(
                  onTap: () {
                    // TODO: launchUrl(Uri.parse(move.videoUrl));
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF1E1535),
                        content: Text(
                          'Video açılıyor…',
                          style: GoogleFonts.dmSans(color: _C.textLight),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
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
        // TODO: Lottie.asset('assets/lottie/confetti.json', controller:confetti)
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

// ─── Konfeti painter (Lottie yokken) ─────────────────────────────────────────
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
      color: gradient == null ? Colors.white.withValues(alpha: 0.22) : null,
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
