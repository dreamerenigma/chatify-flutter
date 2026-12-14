import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class ReplyLocationPreviewWidget extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String apiKey;

  const ReplyLocationPreviewWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.apiKey,
  });

  String get _mapUrl {
    final coordinates = '$longitude,$latitude';

    return Uri.https(
      'static-maps.yandex.ru',
      '/v1',
      {
        'll': coordinates,
        'z': '15',
        'size': '200,200',
        'pt': '$coordinates,pm2rdm',
        'lang': 'ru_RU',
        'apikey': apiKey,
      },
    ).toString();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12)),
      child: SizedBox(
        width: 52,
        height: 52,
        child: Image.network(
          _mapUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: ChatifyColors.transparent,
              alignment: Alignment.center,
              child: SvgPicture.asset(ChatifyVectors.locationOutline, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.textSecondary, BlendMode.srcIn)),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;

            return Container(
              color: ChatifyColors.transparent,
              alignment: Alignment.center,
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 1.5, valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value))),
              ),
            );
          },
        ),
      ),
    );
  }
}
