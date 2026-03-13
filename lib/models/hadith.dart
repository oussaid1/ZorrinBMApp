class Hadith {
  final int number;
  final String hadith;
  final String rawi;
  final String mohaddith;
  final String source;
  final String pageOrNumber;
  final String hukm;

  Hadith({
    required this.number,
    required this.hadith,
    required this.rawi,
    required this.mohaddith,
    required this.source,
    required this.pageOrNumber,
    required this.hukm,
  });

  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'hadith': hadith,
      'rawi': rawi,
      'mohaddith': mohaddith,
      'source': source,
      'pageOrNumber': pageOrNumber,
      'hukm': hukm,
    };
  }

  factory Hadith.fromMap(Map<String, dynamic> map) {
    return Hadith(
      number: map['number'] ?? 0,
      hadith: map['hadith'] ?? '',
      rawi: map['rawi'] ?? '',
      mohaddith: map['mohaddith'] ?? '',
      source: map['source'] ?? '',
      pageOrNumber: map['pageOrNumber'] ?? '',
      hukm: map['hukm'] ?? '',
    );
  }
}
