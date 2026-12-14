import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart' as flutter;
import '../../../generated/l10n/l10n.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../utils/widgets/tiles/custom_radio_list_tile.dart';
import '../widgets/dialogs/light_dialog.dart';

class SeasonsController extends GetxController {
  static SeasonsController get instance => Get.find();
  var selectedSeason = 'default'.obs;
  var showSnow = false.obs;
  var showLeaf = false.obs;
  var showRaindrop = false.obs;
  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    selectedSeason.value = box.read('selectedSeason') ?? 'default';
    _updateSeasonEffects(selectedSeason.value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<SeasonsController>()) {
        applySeason(selectedSeason.value);
      }
    });
  }

  String getSeasonDescription() {
    switch (selectedSeason.value) {
      case 'spring':
        return 'Весна';
      case 'summer':
        return 'Лето';
      case 'autumn':
        return 'Осень';
      case 'winter':
        return 'Зима';
      default:
        return 'По умолчанию';
    }
  }

  String getSeasonalIcon() {
    switch (selectedSeason.value) {
      case 'winter':
        return ChatifyVectors.winter;
      case 'spring':
        return ChatifyVectors.spring;
      case 'summer':
        return ChatifyVectors.summer;
      case 'autumn':
        return ChatifyVectors.autumn;
      default:
        return '';
    }
  }

  void setSeason(String season) {
    selectedSeason.value = season;
    box.write('selectedSeason', season);
    applySeason(season);
  }

  void applySeason(String season) {
    late flutter.ThemeData themeData;

    switch (season) {
      case 'winter':
        themeData = flutter.ThemeData(colorScheme: flutter.ColorScheme.fromSwatch(primarySwatch: flutter.Colors.blue,).copyWith(surface: flutter.Colors.blueGrey.shade50));
        break;
      case 'spring':
        themeData = flutter.ThemeData(colorScheme: flutter.ColorScheme.fromSwatch(primarySwatch: flutter.Colors.green,).copyWith(surface: flutter.Colors.green.shade50));
        break;
      case 'summer':
        themeData = flutter.ThemeData(colorScheme: flutter.ColorScheme.fromSwatch(primarySwatch: flutter.Colors.yellow,).copyWith(surface: flutter.Colors.yellow.shade50));
        break;
      case 'autumn':
        themeData = flutter.ThemeData(colorScheme: flutter.ColorScheme.fromSwatch(primarySwatch: flutter.Colors.orange).copyWith(surface: flutter.Colors.orange.shade50));
        break;
      default:
        themeData = flutter.ThemeData(colorScheme: flutter.ColorScheme.fromSwatch(primarySwatch: flutter.Colors.grey,).copyWith(surface: flutter.Colors.white));
        break;
    }

    _updateSeasonEffects(season);

    Get.changeTheme(themeData);
  }

  void showEffect(bool show) {
    showSnow.value = show;
    showLeaf.value = show;
    showRaindrop.value = show;
  }

  void _updateSeasonEffects(String season) {
    switch (season) {
      case 'winter':
        showSnow.value = true;
        showLeaf.value = false;
        showRaindrop.value = false;
        break;
      case 'spring':
        showSnow.value = false;
        showLeaf.value = false;
        showRaindrop.value = true;
        break;
      case 'summer':
        showSnow.value = false;
        showLeaf.value = false;
        showRaindrop.value = false;
        break;
      case 'autumn':
        showSnow.value = false;
        showLeaf.value = true;
        showRaindrop.value = false;
        break;
      default:
        showSnow.value = false;
        showLeaf.value = false;
        showRaindrop.value = false;
        break;
    }
  }

  Future<void> showSeasonSelectionDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            contentPadding: EdgeInsets.zero,
            titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            actionsPadding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 16),
            title: const Text('Выбрать сезон'),
            content: SizedBox(
              width: 300,
              child: RadioGroup<String>(
                groupValue: selectedSeason.value,
                onChanged: (value) {
                  setState(() {
                    selectedSeason.value = value as String;
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomRadioListTile(
                      icon: Icons.settings,
                      title: const Text('По умолчанию'),
                      value: 'default',
                      iconColor: Theme.of(context).brightness == Brightness.dark ? ChatifyColors.white : ChatifyColors.black,
                    ),
                    CustomRadioListTile(
                      icon: Icons.ac_unit,
                      title: const Text('Зима'),
                      value: 'winter',
                      iconColor: Theme.of(context).brightness == Brightness.dark ? ChatifyColors.white : ChatifyColors.black,
                    ),
                    CustomRadioListTile(
                      icon: Icons.grain,
                      title: const Text('Весна'),
                      value: 'spring',
                      iconColor: Theme.of(context).brightness == Brightness.dark ? ChatifyColors.white : ChatifyColors.black,
                    ),
                    CustomRadioListTile(
                      icon: Icons.wb_sunny,
                      title: const Text('Лето'),
                      value: 'summer',
                      iconColor: Theme.of(context).brightness == Brightness.dark ? ChatifyColors.white : ChatifyColors.black,
                    ),
                    CustomRadioListTile(
                      icon: ChatifyVectors.leaf,
                      title: const Text('Осень'),
                      value: 'autumn',
                      iconColor: Theme.of(context).brightness == Brightness.dark ? ChatifyColors.white : ChatifyColors.black,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(
                  foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                  backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  S.of(context).cancel,
                  style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                ),
              ),
              TextButton(
                onPressed: () {
                  setSeason(selectedSeason.value);
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(
                  foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                  backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  S.of(context).ok,
                  style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
