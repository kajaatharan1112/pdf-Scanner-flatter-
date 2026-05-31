import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'document_model.g.dart';

@HiveType(typeId: 0)
class DocumentModel extends Equatable {
  const DocumentModel({
    required this.id,
    required this.title,
    required this.pages,
    required this.imagePaths,
    required this.pdfPath,
    required this.createdAt,
    required this.updatedAt,
    this.pageCount = 1,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final List<String> pages;

  @HiveField(3)
  final List<String> imagePaths;

  @HiveField(4)
  final String pdfPath;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime updatedAt;

  @HiveField(7)
  final int pageCount;

  String get previewText =>
      pages.isNotEmpty ? pages.first : '';

  String get thumbnailPath =>
      imagePaths.isNotEmpty ? imagePaths.first : '';

  DocumentModel copyWith({
    String? id,
    String? title,
    List<String>? pages,
    List<String>? imagePaths,
    String? pdfPath,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? pageCount,
  }) =>
      DocumentModel(
        id: id ?? this.id,
        title: title ?? this.title,
        pages: pages ?? this.pages,
        imagePaths: imagePaths ?? this.imagePaths,
        pdfPath: pdfPath ?? this.pdfPath,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        pageCount: pageCount ?? this.pageCount,
      );

  @override
  List<Object?> get props =>
      [id, title, pages, imagePaths, pdfPath, createdAt, updatedAt, pageCount];
}
