// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

void unduhBrowser(String nama, List<int> bytes) {
  final url = html.Url.createObjectUrlFromBlob(html.Blob([bytes]));
  html.AnchorElement(href: url)
    ..download = nama
    ..click();
  html.Url.revokeObjectUrl(url);
}