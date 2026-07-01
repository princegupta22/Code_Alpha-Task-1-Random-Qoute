import 'dart:convert';

class Quote {
  final int id;
  final String text;
  final String author;
  final String category;

  const Quote({
    required this.id,
    required this.text,
    required this.author,
    required this.category,
  });

  factory Quote.fromMap(Map<String, dynamic> map) {
    return Quote(
      id: map['id'] as int,
      text: map['text'] as String,
      author: map['author'] as String,
      category: map['category'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'text': text,
        'author': author,
        'category': category,
      };

  String toJson() => jsonEncode(toMap());

  factory Quote.fromJson(String source) =>
      Quote.fromMap(jsonDecode(source) as Map<String, dynamic>);

  Quote copyWith({int? id, String? text, String? author, String? category}) {
    return Quote(
      id: id ?? this.id,
      text: text ?? this.text,
      author: author ?? this.author,
      category: category ?? this.category,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Quote && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Quote(id: $id, author: $author, category: $category)';
}
