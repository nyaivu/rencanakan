import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../errors/app_exception.dart';

/// Helper terpusat untuk mengambil foto dari kamera atau memilih dari galeri
/// menggunakan `image_picker` dengan penanganan error izin/perangkat yang aman.
class MediaPickerHelper {
  MediaPickerHelper._();

  static final ImagePicker _picker = ImagePicker();

  /// Membuka kamera atau galeri sesuai [source] dan mengembalikan path file lokal,
  /// atau `null` jika pengguna membatalkan.
  static Future<String?> pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      return picked?.path;
    } on PlatformException catch (e) {
      final target = source == ImageSource.camera ? 'kamera' : 'galeri';
      throw AppException(
        'Gagal mengakses $target (${e.message ?? e.code}). Pastikan izin sudah diberikan.',
      );
    } catch (e) {
      final target = source == ImageSource.camera ? 'kamera' : 'galeri';
      throw AppException('Gagal membuka $target: $e');
    }
  }
}
