import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class LocalImageStorage {
  static const _productImageFolder = 'product_images';

  static Future<String> saveProductImage(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw Exception('Image file not found at $sourcePath');
    }

    final targetDirectory = await _getProductImageDirectory();
    final normalizedSourcePath = path.normalize(sourceFile.path);
    final normalizedTargetDirectory = path.normalize(targetDirectory.path);

    if (path.isWithin(normalizedTargetDirectory, normalizedSourcePath)) {
      return sourceFile.path;
    }

    final extension = path.extension(sourceFile.path);
    final fileName =
        'product_${DateTime.now().millisecondsSinceEpoch}$extension';
    final savedFile = await sourceFile.copy(
      path.join(targetDirectory.path, fileName),
    );

    return savedFile.path;
  }

  static Future<void> deleteProductImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return;

    final file = File(imagePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<Directory> _getProductImageDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final directory = Directory(
      path.join(appDirectory.path, _productImageFolder),
    );

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }
}
