import 'package:chatify/common/widgets/switches/custom_switch.dart';
import 'package:chatify/features/calls/widgets/popups/items/app_popup_menu_item.dart';
import 'package:chatify/features/personalization/widgets/dialogs/chatify_account_dialog.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/generated/l10n/l10n.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_keys.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:get_storage/get_storage.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class BackupSettingsScreen extends StatefulWidget {
  const BackupSettingsScreen({super.key});

  @override
  State<BackupSettingsScreen> createState() => _BackupSettingsScreenState();
}

class _BackupSettingsScreenState extends State<BackupSettingsScreen> {
  final GetStorage _storage = GetStorage();
  bool _saveVideos = false;
  bool _backupOverMobileData = false;

  @override
  void initState() {
    super.initState();
    _saveVideos = _storage.read<bool>(AppKeys.saveVideosKey) ?? false;
    _backupOverMobileData = _storage.read<bool>(AppKeys.backupOverMobileDataKey) ?? false;
  }

  Future<void> _updateSaveVideos(bool value) async {
    setState(() => _saveVideos = value);
    await _storage.write(AppKeys.saveVideosKey, value);
  }

  Future<void> _updateBackupOverMobileData(bool value) async {
    setState(() => _backupOverMobileData = value);
    await _storage.write(AppKeys.backupOverMobileDataKey, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text('Настройки резервного копирования', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
        actions: [
          PopupMenuButton<int>(
            tooltip: S.of(context).more,
            position: PopupMenuPosition.under,
            offset: const Offset(-8, 0),
            menuPadding: EdgeInsets.symmetric(vertical: 4),
            constraints: const BoxConstraints(minWidth: 0, maxWidth: 215),
            icon: const Icon(Icons.more_vert_rounded, size: 25),
            color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.pressed)) {
                  return context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.lightGrey;
                }
                return ChatifyColors.transparent;
              }),
              shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              overlayColor: WidgetStateProperty.all(ChatifyColors.softNight.withAlpha((0.1 * 255).toInt())),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 1,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Помощь',
                  icon: Icon(Icons.help_outline_rounded, size: 25, color: ChatifyColors.darkGrey),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTapTile(
                title: 'Аккаунт Input Studios',
                description: 'jarekismail@gmail.com',
                onTap: () {
                  showChatifyAccountDialog(context);
                },
              ),
              CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10),
              _buildTapTile(
                title: 'Автоматическое резервное копирование',
                description: 'Выкл.',
                onTap: () {},
              ),
              _buildSwitchTile(
                title: 'Создавать резервные копии через мобильный трафик',
                value: _saveVideos,
                onChanged: _updateSaveVideos,
              ),
              _buildSwitchTile(
                title: 'Добавлять видео в чаты',
                description: '3,4 МБ',
                value: _backupOverMobileData,
                onChanged: _updateBackupOverMobileData,
              ),
              CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10),
              _buildEncryptionTile(),
              CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10),
              _buildStorageInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTapTile({required String title, String? description, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: ChatifyColors.transparent,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          hoverColor:context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(description, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({required String title, String? description, required bool value, required ValueChanged<bool> onChanged}) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    if (description != null) ...[
                      const SizedBox(height: 4),
                      Text(description, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              CustomSwitch(
                value: value,
                onChanged: onChanged,
                switchWidth: 55,
                switchHeight: 33,
                thumbSize: 25,
                thumbPadding: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEncryptionTile() {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 25, color: ChatifyColors.darkGrey),
              const SizedBox(width: 25),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Резервное копирование со сквозным шифрованием', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 4),
                    Text('Выкл.', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStorageInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ваша резервная копия в Input Studios', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          const SizedBox(height: 4),
          Text(
            'Вы можете удалить старые и дублирующиеся резервные копии, чтобы сэкономить место в хранилище.',
            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: ChatifyColors.transparent,
              child: InkWell(
                splashFactory: NoSplash.splashFactory,
                splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                hoverColor:context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Text(
                        'Резервные копии в хранилище Input Studios',
                        style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.call_made_rounded, size: 16, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
