import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<void> downloadFile(dynamic content, String filename) async {
  final tempDir = await getTemporaryDirectory();
  final file = File('${tempDir.path}/$filename');
  
  if (content is String) {
    await file.writeAsString(content);
  } else if (content is List<int>) {
    await file.writeAsBytes(content);
  } else {
    throw Exception('Unsupported content type');
  }
  
  await Share.shareXFiles([XFile(file.path)], text: 'Exported $filename');
}
