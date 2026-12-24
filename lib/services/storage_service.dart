import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../models/file_entry.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  Future<bool> requestAccess() async {
    if (!Platform.isAndroid) return true;
    final status = await Permission.manageExternalStorage.status;
    if (status.isGranted) return true;
    final result = await Permission.manageExternalStorage.request();
    return result.isGranted;
  }

  Directory get rootDirectory => Directory('/storage/emulated/0');

  Future<List<FileEntry>> listDirectory(
    String path, {
    bool showHidden = false,
  }) async {
    final directory = Directory(path);
    if (!await directory.exists()) {
      throw FileSystemException('Folder does not exist', path);
    }

    final entities = await directory.list(followLinks: false).toList();
    final entries = <FileEntry>[];
    for (final entity in entities) {
      final name = entity.path.split(Platform.pathSeparator).last;
      if (!showHidden && name.startsWith('.')) continue;
      try {
        entries.add(await FileEntry.fromEntity(entity));
      } on FileSystemException {
        // Skip entries that disappear or become inaccessible during scanning.
      }
    }
    return entries;
  }

  Future<void> createFolder(String parent, String name) async {
    _validateName(name);
    await Directory(_join(parent, name)).create();
  }

  Future<void> createTextFile(String parent, String name) async {
    _validateName(name);
    final fileName = name.contains('.') ? name : '$name.txt';
    await File(_join(parent, fileName)).create(exclusive: true);
  }

  Future<void> rename(String path, String newName) async {
    _validateName(newName);
    final entity = FileSystemEntity.typeSync(path) == FileSystemEntityType.directory
        ? Directory(path)
        : File(path);
    final parent = entity.parent.path;
    await entity.rename(_join(parent, newName));
  }

  Future<void> delete(String path) async {
    final type = await FileSystemEntity.type(path, followLinks: false);
    if (type == FileSystemEntityType.directory) {
      await Directory(path).delete(recursive: true);
    } else if (type != FileSystemEntityType.notFound) {
      await File(path).delete();
    }
  }

  Future<void> copy(String source, String destinationDirectory) async {
    final type = await FileSystemEntity.type(source, followLinks: false);
    final name = source.split(Platform.pathSeparator).last;
    final destination = _join(destinationDirectory, name);
    if (type == FileSystemEntityType.directory) {
      await _copyDirectory(Directory(source), Directory(destination));
    } else if (type == FileSystemEntityType.file) {
      await File(source).copy(destination);
    }
  }

  Future<void> move(String source, String destinationDirectory) async {
    final name = source.split(Platform.pathSeparator).last;
    final destination = _join(destinationDirectory, name);
    final type = await FileSystemEntity.type(source, followLinks: false);
    if (type == FileSystemEntityType.directory) {
      await Directory(source).rename(destination);
    } else if (type == FileSystemEntityType.file) {
      await File(source).rename(destination);
    }
  }

  Future<int> calculateDirectorySize(String path) async {
    var total = 0;
    await for (final entity in Directory(path).list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } on FileSystemException {
          // Ignore inaccessible entries.
        }
      }
    }
    return total;
  }

  Future<void> _copyDirectory(Directory source, Directory destination) async {
    await destination.create(recursive: true);
    await for (final entity in source.list(followLinks: false)) {
      final name = entity.path.split(Platform.pathSeparator).last;
      final target = _join(destination.path, name);
      if (entity is Directory) {
        await _copyDirectory(entity, Directory(target));
      } else if (entity is File) {
        await entity.copy(target);
      }
    }
  }

  String _join(String parent, String child) =>
      '$parent${Platform.pathSeparator}$child';

  void _validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == '.' || trimmed == '..' ||
        trimmed.contains('/') || trimmed.contains(r'\')) {
      throw ArgumentError('Enter a valid file or folder name.');
    }
  }
}
