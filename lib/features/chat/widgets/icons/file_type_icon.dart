import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_vectors.dart';

class FileTypeIcon extends StatefulWidget {
  final String extension;
  final double size;

  const FileTypeIcon({
    super.key,
    required this.extension,
    this.size = 28,
  });

  @override
  State<FileTypeIcon> createState() => _FileTypeIconState();
}

class _FileTypeIconState extends State<FileTypeIcon> {
  @override
  Widget build(BuildContext context) {
    final ext = widget.extension.toLowerCase().replaceFirst('.', '');
    String? asset;
    bool showExtension = false;

    switch (ext) {
      case 'pdf':
        return SvgPicture.asset(ChatifyVectors.pdf, width: 28, height: 28);
      case 'doc':
      case 'docx':
      case 'odt':
      case 'rtf':
        return SvgPicture.asset(ChatifyVectors.doc, width: 28, height: 28);
      case 'xls':
      case 'xlsx':
      case 'csv':
      case 'ods':
        return SvgPicture.asset(ChatifyVectors.xls, width: 28, height: 28);
      case 'ppt':
      case 'pptx':
      case 'pps':
      case 'ppsx':
      case 'odp':
        return SvgPicture.asset(ChatifyVectors.pptx, width: 28, height: 28);
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'webp':
      case 'svg':
      case 'bmp':
        asset = ChatifyVectors.fileImage;
        showExtension = true;
        break;
      case 'txt':
        asset = ChatifyVectors.fileText;
        showExtension = true;
        break;
      case 'md':
      case 'log':
        asset = ChatifyVectors.fileText;
        showExtension = true;
        break;
      case 'zip':
      case 'rar':
      case '7z':
      case 'tar':
      case 'gz':
        asset = ChatifyVectors.fileImage;
        showExtension = true;
        break;
      case 'apk':
      case 'aab':
        return SvgPicture.asset(ChatifyVectors.fileImage, width: 28, height: 28);
      case 'mp4':
      case 'mov':
      case 'avi':
      case 'mkv':
      case 'webm':
        return Icon(Icons.video_file_outlined, color: ChatifyColors.red, size: 28);
      case 'mp3':
      case 'wav':
      case 'aac':
      case 'flac':
      case 'ogg':
      case 'm4a':
        return Icon(Icons.audio_file_outlined, color: ChatifyColors.purple, size: 28);
      case 'dart':
      case 'js':
      case 'ts':
      case 'html':
      case 'css':
      case 'json':
      case 'xml':
      case 'yaml':
      case 'yml':
      case 'py':
      case 'java':
      case 'cpp':
      case 'c':
        return Icon(Icons.code, color: ChatifyColors.blue, size: 28);
      default:
        return Icon(Icons.insert_drive_file_outlined, color: ChatifyColors.grey, size: 28);
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SvgPicture.asset(asset, width: 28, height: 28),
        if (showExtension)
          Positioned(
            bottom: 4,
            child: Text(widget.extension.toUpperCase(), style: TextStyle(fontSize: widget.extension.length > 3 ? 5 : 7, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}
