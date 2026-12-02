import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// ينسخ الصورة المختارة إلى مجلد التطبيق الدائم.
///
/// مسار الصورة الذي يعيده منتقي الصور يقع في مجلد مؤقت قد يُفرَّغ،
/// لذلك ننسخه حتى تبقى الصور مرتبطة بالتقارير.
class PhotoStore {
  const PhotoStore();

  static const String _folder = 'report_photos';

  Future<String> persist(String sourcePath) async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(documents.path, _folder));
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }

    final extension = p.extension(sourcePath);
    final fileName = '${const Uuid().v4()}${extension.isEmpty ? '.jpg' : extension}';
    final target = p.join(directory.path, fileName);

    await File(sourcePath).copy(target);
    return target;
  }
}
