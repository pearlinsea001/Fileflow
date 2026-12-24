import 'package:flutter/material.dart';
import '../models/file_entry.dart';
import '../utils/formatters.dart';

class FileTile extends StatelessWidget {
  const FileTile({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onLongPress,
  });

  final FileEntry entry;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  IconData get icon {
    if (entry.isDirectory) return Icons.folder_rounded;
    switch (entry.extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
      case 'gif':
        return Icons.image_outlined;
      case 'mp4':
      case 'mkv':
      case 'mov':
        return Icons.video_file_outlined;
      case 'mp3':
      case 'wav':
      case 'm4a':
        return Icons.audio_file_outlined;
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'zip':
      case '7z':
      case 'rar':
      case 'tar':
        return Icons.folder_zip_outlined;
      case 'apk':
        return Icons.android_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 30, color: entry.isDirectory
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.onSurfaceVariant),
      title: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(entry.isDirectory
          ? 'Folder • ${formatDate(entry.modified)}'
          : '${formatBytes(entry.size)} • ${formatDate(entry.modified)}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
