import 'dart:convert';
import 'package:html/parser.dart' as html_parser;
import '../models/hadith.dart';

class DorarParser {
  static List<Hadith> parse(String jsonBody) {
    final decoded = jsonDecode(jsonBody);
    if (decoded == null || decoded["ahadith"] == null || decoded["ahadith"]["result"] == null) {
      return [];
    }
    
    final html = decoded["ahadith"]["result"];
    final document = html_parser.parse(html);

    final hadithDivs = document.querySelectorAll(".hadith");
    final infoDivs = document.querySelectorAll(".hadith-info");

    List<Hadith> hadiths = [];
    int length = hadithDivs.length < infoDivs.length ? hadithDivs.length : infoDivs.length;

    for (int i = 0; i < length; i++) {
      final hadithText = clean(hadithDivs[i].text);
      final infoText = clean(infoDivs[i].text);

      hadiths.add(
        Hadith(
          number: i + 1,
          hadith: hadithText,
          rawi: extract(infoText, "الراوي:"),
          mohaddith: extract(infoText, "المحدث:"),
          source: extract(infoText, "المصدر:"),
          pageOrNumber: extract(infoText, "الصفحة أو الرقم:"),
          hukm: extract(infoText, "خلاصة حكم المحدث:"),
        ),
      );
    }

    return hadiths;
  }

  static String clean(String text) {
    return text.replaceAll("\n", " ").replaceAll(RegExp(r'\s+'), " ").trim();
  }

  static String extract(String text, String key) {
    if (!text.contains(key)) return "";
    
    final start = text.indexOf(key) + key.length;
    // We look for the next known label to determine the end of the current field value
    final labels = ["الراوي:", "المحدث:", "المصدر:", "الصفحة أو الرقم:", "خلاصة حكم المحدث:"];
    
    int end = text.length;
    for (var label in labels) {
      int pos = text.indexOf(label, start);
      if (pos != -1 && pos < end) {
        end = pos;
      }
    }
    
    return text.substring(start, end).trim();
  }
}
