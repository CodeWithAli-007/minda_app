import 'package:hive/hive.dart';

part 'pdf_document.g.dart';

@HiveType(typeId: 0)
class PdfDocument extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String imageUrl;

  @HiveField(3)
  double progress;

  @HiveField(4)
  DateTime? lastReadAt;

  @HiveField(5)
  String? filePath;

  @HiveField(6)
  int? pageCount;

  @HiveField(7)
  int? lastPage;

  PdfDocument({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.progress = 0.0,
    this.lastReadAt,
    this.filePath,
    this.pageCount,
    this.lastPage,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'progress': progress,
      'lastReadAt': lastReadAt?.toIso8601String(),
      'filePath': filePath,
      'pageCount': pageCount,
    };
  }

  factory PdfDocument.fromJson(Map<String, dynamic> json) {
    return PdfDocument(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      lastReadAt: json['lastReadAt'] != null
          ? DateTime.parse(json['lastReadAt'] as String)
          : null,
      filePath: json['filePath'] as String?,
      pageCount: json['pageCount'] as int?,
    );
  }
}
