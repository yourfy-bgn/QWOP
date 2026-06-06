import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageStorage {
  static Future<String> saveImage(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(directory.path, 'item_images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final fileName = '${DateTime.now().microsecondsSinceEpoch}$ext';
    final destination = p.join(imagesDir.path, fileName);
    final file = await File(sourcePath).copy(destination);
    return file.path;
  }
}
