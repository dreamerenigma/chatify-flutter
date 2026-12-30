import 'dart:developer';
import 'package:chatify/common/widgets/switches/custom_switch.dart';
import 'package:chatify/features/authentication/widgets/buttons/custom_radio_button.dart';
import 'package:chatify/features/channel/enums/channel_reaction_permission_type.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class ChannelSettingsScreen extends StatefulWidget {
  final ChannelModel channel;

  const ChannelSettingsScreen({
    super.key,
    required this.channel,
  });

  @override
  State<ChannelSettingsScreen> createState() => _ChannelSettingsScreenState();
}

class _ChannelSettingsScreenState extends State<ChannelSettingsScreen> {
  ChannelReactionPermissionType _reactionPermission = ChannelReactionPermissionType.any;
  bool _showAdminProfile = false;
  bool _isLoadingSettings = true;

  @override
  void initState() {
    super.initState();
    _loadAdminSettings();
  }

  Future<void> _loadAdminSettings() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) return;

      final doc = await FirebaseFirestore.instance.collection('Channels').doc(widget.channel.id).collection('Admins').doc(uid).get();

      if (!mounted) return;

      setState(() {
        _showAdminProfile = doc.data()?['showAdminProfile'] as bool? ?? false;
      });
    } catch (e) {
      log('Error loading admin settings: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingSettings = false;
        });
      }
    }
  }

  Future<void> _updateAdminProfile(bool value) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    final previousValue = _showAdminProfile;

    setState(() {
      _showAdminProfile = value;
    });

    try {
      await FirebaseFirestore.instance.collection('Channels').doc(widget.channel.id).collection('admins').doc(uid).set({'showAdminProfile': value}, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving admin profile setting: $e');

      if (!mounted) return;

      setState(() {
        _showAdminProfile = previousValue;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось сохранить настройку'),
        ),
      );
    }
  }

  void _createAdminProfile() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: Column(
            children: [
              AppBar(
                title: Text('Настройки канала', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
                titleSpacing: 0,
                backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 25),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 12),
              child: Text('Какие реакции могут отправить подписчики', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
            ),
            _buildReactionOption(title: 'Любой смайлик', value: ChannelReactionPermissionType.any),
            _buildReactionOption(title: 'Только по умолчанию (👍 ❤️ 😂 😯 😥 🙏)', value: ChannelReactionPermissionType.defaultOnly),
            _buildReactionOption(title: 'Никто', value: ChannelReactionPermissionType.none),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 10),
              child: Text('Показать профиль администратора', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Администраторы могут выбрать имя и фотографию. Это будет отображаться в обновлениях, которыми они делятся в этом канале.',
                      style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                    ),
                  ),
                  SizedBox(width: 10),
                  if (_isLoadingSettings)
                    SizedBox(
                      width: 55,
                      height: 33,
                      child: Center(
                        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 2),
                      ),
                    )
                  else
                    CustomSwitch(
                      value: _showAdminProfile,
                      onChanged: _updateAdminProfile,
                      switchWidth: 55,
                      switchHeight: 33,
                      thumbSize: 25,
                      thumbPadding: 3,
                    ),
                ],
              ),
            ),
            SizedBox(height: 20),
            if (_showAdminProfile) ...[
              if (_showAdminProfile) ...[
                Material(
                  color: ChatifyColors.transparent,
                  child: InkWell(
                    splashFactory: NoSplash.splashFactory,
                    splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    onTap: _createAdminProfile,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 14),
                      child: Row(
                        children: [
                          Icon(Icons.add_rounded, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                          const SizedBox(width: 16),
                          Text(
                            'Создать профиль администратора',
                            style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReactionOption({required String title, required ChannelReactionPermissionType value}) {
    return CustomRadioButton(
      title: title,
      value: value.name,
      groupValue: _reactionPermission.name,
      imagePath: '',
      padding: const EdgeInsets.only(left: 35, right: 20, top: 12, bottom: 12),
      showVerticalMargin: false,
      onChanged: (selectedValue) {
        if (selectedValue == null) return;

        setState(() {
          _reactionPermission = ChannelReactionPermissionType.values.firstWhere((permission) => permission.name == selectedValue);
        });
      },
    );
  }
}
