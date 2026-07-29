import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class _C {
  static const accent = Color(0xFFF9D892);
  static const accent2 = Color(0xFFE3738C);
  static const textLight = Color(0xFFF5EDD8);
  static const bgDark = Color(0xFF1C1C1E);
}

class CropScreen extends StatefulWidget {
  final Uint8List imageBytes;
  
  const CropScreen({super.key, required this.imageBytes});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  ui.Image? _image;
  final TransformationController _transformCtrl = TransformationController();
  final GlobalKey _cropperKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final codec = await ui.instantiateImageCodec(widget.imageBytes);
    final frame = await codec.getNextFrame();
    setState(() {
      _image = frame.image;
    });
  }

  Future<void> _cropAndReturn() async {
    if (_image == null) return;
    
    // Yüksek kaliteli kırpma için ui.PictureRecorder kullanacağız
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Crop alanı: Ekranda görünen çember alanı (örn 300x300)
    const double cropSize = 300.0;
    
    // Transform matrix'ini alıp tersine çeviriyoruz (resmin hangi kısmı çember içinde?)
    final matrix = _transformCtrl.value.clone();
    
    // Ekran ortası (crop alanının merkezi)
    final screenSize = MediaQuery.of(context).size;
    final topOffset = (screenSize.height - cropSize) / 2;
    final leftOffset = (screenSize.width - cropSize) / 2;
    
    // Çizim işlemi: sadece çemberi kes
    canvas.clipPath(Path()..addOval(Rect.fromLTWH(0, 0, cropSize, cropSize)));
    
    // Çizimi matrix'e göre geri al
    canvas.translate(-leftOffset, -topOffset);
    canvas.transform(matrix.storage);
    
    // Resmi çiz
    canvas.drawImage(_image!, Offset.zero, Paint());
    
    final picture = recorder.endRecording();
    final img = await picture.toImage(cropSize.toInt(), cropSize.toInt());
    
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    if (byteData != null) {
      if (mounted) Navigator.pop(context, byteData.buffer.asUint8List());
    } else {
      if (mounted) Navigator.pop(context, null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_image == null) {
      return const Scaffold(
        backgroundColor: _C.bgDark,
        body: Center(child: CircularProgressIndicator(color: _C.accent)),
      );
    }

    final screenSize = MediaQuery.of(context).size;
    const double cropSize = 300.0;
    final topOffset = (screenSize.height - cropSize) / 2;

    return Scaffold(
      backgroundColor: _C.bgDark,
      body: Stack(
        children: [
          // Arka plan resmini hareket ettirilebilir alan
          InteractiveViewer(
            transformationController: _transformCtrl,
            minScale: 0.5,
            maxScale: 4.0,
            constrained: false,
            child: SizedBox(
              width: _image!.width.toDouble(),
              height: _image!.height.toDouble(),
              child: CustomPaint(
                painter: _ImagePainter(_image!),
              ),
            ),
          ),
          
          // Crop Maskesi (Karanlık alan ve ortadaki saydam çember)
          IgnorePointer(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.transparent,
              child: CustomPaint(
                painter: _CropMaskPainter(cropSize: cropSize, topOffset: topOffset),
              ),
            ),
          ),
          
          // Üst Barlar / Butonlar
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'İptal',
                    style: GoogleFonts.nunito(color: Colors.white70, fontSize: 16),
                  ),
                ),
                GestureDetector(
                  onTap: _cropAndReturn,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: _C.accent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'Kaydet',
                      style: GoogleFonts.nunito(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Helper metin
          Positioned(
            top: topOffset - 40,
            left: 0,
            right: 0,
            child: Text(
              'Fotoğrafı Sürükle ve Yakınlaştır',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(color: Colors.white54, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePainter extends CustomPainter {
  final ui.Image image;
  _ImagePainter(this.image);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImage(image, Offset.zero, Paint());
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CropMaskPainter extends CustomPainter {
  final double cropSize;
  final double topOffset;

  _CropMaskPainter({required this.cropSize, required this.topOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
      
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromLTWH(
        (size.width - cropSize) / 2, 
        topOffset, 
        cropSize, 
        cropSize
      ))
      ..fillType = PathFillType.evenOdd;
      
    canvas.drawPath(path, paint);
    
    // Çemberin etrafına bir sınır çiz
    final borderPaint = Paint()
      ..color = const Color(0xFFF9D892) // _C.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
      
    canvas.drawOval(
      Rect.fromLTWH((size.width - cropSize) / 2, topOffset, cropSize, cropSize),
      borderPaint
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
