import 'dart:io';

class FileEntry {
  const FileEntry({
    required this.entity,
    required this.name,
    required this.path,
    required this.isDirectory,
    required this.modified,
    required this.size,
  });

  final FileSystemEntity entity;
  final String name;
  final String path;
  final bool isDirectory;
  final DateTime modified;
  final int size;

  String get extension {
    if (isDirectory || !name.contains('.')) return '';
    return name.split('.').last.toLowerCase();
  }

  static Future<FileEntry> fromEntity(FileSystemEntity entity) async {
    final stat = await entity.stat();
    final isDirectory = entity is Directory;
    return FileEntry(
      entity: entity,
      name: entity.path.split(Platform.pathSeparator).where((e) => e.isNotEmpty).last,
      path: entity.path,
      isDirectory: isDirectory,
      modified: stat.modified,
      size: isDirectory ? 0 : stat.size,
    );
  }
}
