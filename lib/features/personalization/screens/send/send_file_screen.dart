import 'dart:developer';
import 'dart:io';
import 'package:chatify/features/group/screens/new_group_screen.dart';
import 'package:chatify/features/personalization/screens/send/share_only_contacts_screen.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../../../../api/apis.dart';
import '../../../../api/chat_api.dart';
import '../../../../core/enums/snack_bar_position_type.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/popups/dialogs.dart';
import '../../../chat/models/user_model.dart';
import '../../../chat/screens/chat_screen.dart';
import '../../../home/screens/home_screen.dart';
import '../../../home/widgets/lists/user_list.dart';
import '../../controllers/user_controller.dart';
import '../../widgets/dialogs/light_dialog.dart';
import '../../widgets/dialogs/select_audience_bottom_sheet_dialog.dart';
import 'except_do_not_status_screen.dart';

class SendFileScreen extends StatefulWidget {
  final String fileToSend;
  final String linkToSend;
  final bool allowPop;

  const SendFileScreen({
    super.key,
    required this.fileToSend,
    required this.linkToSend,
    this.allowPop = false,
  });

  @override
  State<SendFileScreen> createState() => SendFileScreenState();
}

class SendFileScreenState extends State<SendFileScreen> {
  final currentUser = Get.find<UserController>().currentUser;
  final TextEditingController searchController = TextEditingController();
  final TextEditingController captionController = TextEditingController();
  final FocusNode captionFocusNode = FocusNode();
  late File file;
  bool isSearching = false;
  bool isNumericMode = false;
  bool isSending = false;
  List<UserModel> list = [];
  List<UserModel> searchList = [];
  List<UserModel> selectedUsers = [];
  UserModel? selectedUser;
  FocusNode searchFocusNode = FocusNode();
  Key textFieldKey = UniqueKey();

  bool get hasText => captionController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    file = File(widget.fileToSend);
    searchList = List.from(list);
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    captionController.dispose();
    captionFocusNode.dispose();
    super.dispose();
  }

  void _onUserSelected(UserModel user) {
    setState(() {
      final index = selectedUsers.indexWhere((item) => item.email == user.email);

      if (index >= 0) {
        selectedUsers.removeAt(index);
      } else {
        selectedUsers.add(user);
      }

      selectedUser = selectedUsers.isEmpty ? null : selectedUsers.last;
    });
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();

    setState(() {
      searchList = list.where((user) => user.name.toLowerCase().contains(query) || user.email.toLowerCase().contains(query)).toList();
    });
  }

  void _toggleSearch() {
    setState(() {
      if (isSearching) {
        searchController.clear();
        searchFocusNode.unfocus();
        searchList = List.from(list);
      } else {
        searchFocusNode.requestFocus();
      }
      isSearching = !isSearching;
    });
  }

  void _toggleInputMode() {
    setState(() {
      isNumericMode = !isNumericMode;
      textFieldKey = UniqueKey();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      searchFocusNode.requestFocus();
    });
  }

  Future<void> _sendSelectedFile() async {
    if (selectedUsers.isEmpty || isSending) return;

    final recipients = List<UserModel>.from(selectedUsers);
    final caption = captionController.text.trim();

    setState(() {
      isSending = true;
    });

    try {
      for (final user in recipients) {
        await ChatApi.sendChatImage(user, file, caption: caption.isEmpty ? null : caption);
      }

      if (!mounted) return;

      final userToOpen = recipients.last;
      await APIs.getSelfInfo();

      if (!mounted) return;

      Get.offAll(() => HomeScreen(user: APIs.me));

      Get.to(() => ChatScreen(user: userToOpen));
    } catch (e, stackTrace) {
      log('SEND SELECTED FILE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        CustomIconSnackBar.showAnimatedSnackBar(
          context,
          'Не удалось отправить изображение',
          icon: SvgPicture.asset(ChatifyVectors.closeCircle, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn)),
          iconColor: ChatifyColors.danger,
          position: SnackBarPositionType.bottom,
          offset: 20,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersToShow = isSearching ? searchList : list;

    return PopScope(
      canPop: widget.allowPop,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;

        SystemNavigator.pop();
      },
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Container(
            decoration: BoxDecoration(
              color: ChatifyColors.white,
              boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
            ),
            child: AppBar(
              backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
              elevation: 0,
              titleSpacing: 0,
              title: isSearching
                ? TextSelectionTheme(
                    data: TextSelectionThemeData(
                      cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                      selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                      selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                    ),
                    child: TextField(
                    key: textFieldKey,
                    focusNode: searchFocusNode,
                    controller: searchController,
                    keyboardType: isNumericMode ? TextInputType.number : TextInputType.text,
                    style: TextStyle(
                      fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, letterSpacing: 0.5),
                      decoration: InputDecoration(
                        hintText: S.of(context).searchByNameOrPhoneNumber,
                        hintStyle: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                      onChanged: (value) {
                        _onSearchChanged();
                      },
                    ),
                  )
                  : Text(
                    selectedUsers.isEmpty ? '${S.of(context).send}...' : 'Выбран: ${selectedUsers.length}',
                    style: TextStyle(fontSize: ChatifySizes.fontSizeBg, fontWeight: FontWeight.w400),
                  ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, size: 25),
                onPressed: () {
                  if (isSearching) {
                    _toggleSearch();
                  } else {
                    SystemNavigator.pop();
                  }
                },
              ),
              actions: isSearching
                ? [
                    IconButton(icon: Icon(isNumericMode ? Icons.keyboard : Icons.dialpad, size: 25), onPressed: _toggleInputMode),
                  ]
                : [
                    IconButton(
                      icon: const Icon(Icons.group_add_outlined, size: 25),
                      onPressed: () {
                        Navigator.push(context, createPageRoute(NewGroupScreen(selectedUsers: selectedUsers)));
                      },
                    ),
                    IconButton(icon: Icon(isSearching ? CupertinoIcons.clear_circled : Icons.search, size: 25), onPressed: _toggleSearch),
                  ],
            ),
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                _buildStatusInfo(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (usersToShow.isNotEmpty) ...[
                          _buildSectionTitle('Часто общаетесь'),
                          UserList(
                            isSearching: isSearching,
                            searchList: searchList,
                            list: list,
                            isSharing: true,
                            onUserSelected: _onUserSelected,
                            selectedUserIds: selectedUsers.map((user) => user.email).toSet(),
                            pinnedChats: const {},
                            mutedChats: const {},
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (currentUser.email.isNotEmpty) ...[
                          _buildSectionTitle('Недавние чаты'),
                          _buildRecentChatTile(
                            name: '${currentUser.name} ${currentUser.surname}'.trim(),
                            status: currentUser.status,
                            avatar: CircleAvatar(backgroundColor: ChatifyColors.grey, child: SvgPicture.asset(ChatifyVectors.profile, width: 48, height: 48)),
                            isSelected: selectedUsers.any((selected) => selected.email == currentUser.email),
                            onTap: () => _onUserSelected(currentUser),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (selectedUsers.isNotEmpty)
              Align(alignment: Alignment.bottomCenter, child: _buildBottomSendPanel(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(title, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
    );
  }

  Widget _buildSelectableAvatar({required Widget avatar, required bool isSelected}) {
    final accentColor = colorsController.getColor(colorsController.selectedColorScheme.value);

    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: ClipOval(child: avatar)),
          if (isSelected)
            Positioned(
              right: -7,
              bottom: -2,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor,
                  border: Border.all(color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.white, width: 2),
                ),
                child: const Icon(Icons.check_rounded, size: 17, color: ChatifyColors.black),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusInfo(BuildContext context) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.only(left: 16, top: 12, bottom: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(shape: BoxShape.circle, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                alignment: Alignment.center,
                child: SvgPicture.asset(ChatifyVectors.statusAdd, width: 30, height: 30, colorFilter: ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Статус', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 1),
                    Text('Мои контакты', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  showSelectAudienceBottomSheetDialog(
                    context,
                    onEditExcept: () {
                      Get.to(() => ExceptDoNotStatusScreen());
                    },
                    onEditOnly: () {
                      Get.to(() => ShareOnlyContactsScreen());
                    },
                  );
                },
                icon: Icon(Icons.more_horiz_rounded, size: 28, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentChatTile({required String name, required String? status, required Widget avatar, required VoidCallback onTap, bool isSelected = false}) {
    final visibleStatus = status?.trim();
    final hasStatus = visibleStatus != null && visibleStatus.isNotEmpty;

    return Material(
      color: isSelected ? colorsController.getColor(colorsController.selectedColorScheme.value).withValues(alpha: 0.2) : ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _buildSelectableAvatar(avatar: avatar, isSelected: isSelected),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    if (hasStatus) ...[
                      const SizedBox(height: 2),
                      Text(
                        visibleStatus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSendPanel(BuildContext context) {
    final accentColor = colorsController.getColor(colorsController.selectedColorScheme.value);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 12),
      decoration: BoxDecoration(
        color: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.white,
        border: Border(top: BorderSide(color: ChatifyColors.darkGrey.withAlpha(35), width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: Image.file(
                      file,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: ChatifyColors.grey, alignment: Alignment.center, child: const Icon(Icons.insert_drive_file, size: 25));
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48, maxHeight: 120),
                    decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.white, borderRadius: BorderRadius.circular(22)),
                    child: TextSelectionTheme(
                      data: TextSelectionThemeData(cursorColor: accentColor, selectionColor: accentColor.withAlpha(76), selectionHandleColor: accentColor),
                      child: TextField(
                        controller: captionController,
                        focusNode: captionFocusNode,
                        minLines: 1,
                        maxLines: 5,
                        textInputAction: TextInputAction.newline,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                        decoration: InputDecoration(
                          hintText: 'Добавьте подпись',
                          hintStyle: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        selectedUsers.isEmpty ? 'Получатель не выбран' : selectedUsers.length == 1 ? '${selectedUsers.first.name} ${selectedUsers.first.surname}' : 'Получателей: ${selectedUsers.length}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: selectedUsers.isNotEmpty && !isSending ? _sendSelectedFile : null,
                  child: CircleAvatar(
                    backgroundColor: selectedUsers.isNotEmpty ? accentColor : ChatifyColors.grey,
                    radius: 24,
                    child: isSending
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: ChatifyColors.black, strokeWidth: 3))
                      : Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Icon(Icons.send, size: 21, color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white),
                      ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
