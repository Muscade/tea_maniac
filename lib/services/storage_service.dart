import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'connectivity_service.dart';

class StorageService {
  StorageService({
    FirebaseStorage? storage,
    ConnectivityService? connectivity,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _connectivity = connectivity ?? ConnectivityService();

  final FirebaseStorage _storage;
  final ConnectivityService _connectivity;

  // Returns download URL or null when offline.
  Future<String?> uploadPhoto(File localFile, String teaBagId) async {
    final online = await _connectivity.isOnlineNow;
    if (!online) return null;

    final compressed = await _compress(localFile);
    final ref = _storage.ref('tea_bags/$teaBagId/main.jpg');
    await ref.putFile(compressed);
    return ref.getDownloadURL();
  }

  Future<File> _compress(File file) async {
    final dir = await getTemporaryDirectory();
    final target = p.join(dir.path, 'compressed_${p.basename(file.path)}');

    // Try quality 85 first; if still > 500 KB, reduce to 60, then 40
    for (final quality in [85, 60, 40]) {
      final result = await FlutterImageCompress.compressAndGetFile(
        file.path,
        target,
        quality: quality,
        format: CompressFormat.jpeg,
      );
      if (result == null) break;
      final bytes = await result.length();
      if (bytes <= 500 * 1024) return File(result.path);
    }
    return file; // fallback: upload original
  }
}
