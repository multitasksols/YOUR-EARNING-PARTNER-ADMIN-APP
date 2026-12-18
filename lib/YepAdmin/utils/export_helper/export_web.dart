import 'dart:html' as html;
import 'dart:convert';
import 'dart:typed_data';

Future<void> downloadFile(dynamic content, String filename) async {
  List<int> bytes;
  if (content is String) {
    bytes = utf8.encode(content);
  } else if (content is List<int>) {
    bytes = content;
  } else {
    throw Exception('Unsupported content type');
  }
  
  final blob = html.Blob([Uint8List.fromList(bytes)]);
  final url = html.Url.createObjectUrlFromBlob(blob);
  
  final anchor = html.document.createElement('a') as html.AnchorElement
    ..href = url
    ..style.display = 'none'
    ..download = filename;
    
  html.document.body!.children.add(anchor);
  anchor.click();
  html.document.body!.children.remove(anchor);
  html.Url.revokeObjectUrl(url);
}
