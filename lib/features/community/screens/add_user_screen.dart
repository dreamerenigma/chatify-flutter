import 'dart:developer';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../api/apis.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../../../../../utils/popups/dialogs.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../routes/custom_page_route.dart';
import '../../../utils/constants/app_colors.dart';
import '../../calls/screens/new_contact_screen.dart';
import '../../calls/widgets/dialog/save_contact_dialog.dart';
import '../../chat/models/user_model.dart';
import '../../group/screens/add_new_group_screen.dart';
import '../../home/widgets/items/app_action_menu_item.dart';
import '../../personalization/widgets/cards/invite_user_card.dart';
import '../../personalization/widgets/cards/use_app_user_card.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  AddUserScreenState createState() => AddUserScreenState();
}

class AddUserScreenState extends State<AddUserScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Key textFieldKey = UniqueKey();
  bool isFetchingContacts = true;
  bool isFetchingChatUsers = true;
  bool isSearching = false;
  bool isNumericMode = false;
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  List<UserModel> _chatUsers = [];
  Set<UserModel> selectedUsers = {};
  Set<Contact> selectedContacts = {};

  String _getContactInitials(Contact contact) {
    final name = contact.displayName ?? '';
    final nameParts = name.trim().split(RegExp(r'\s+'));

    String initials = '';

    if (name.trim().isEmpty) return '';

    initials += nameParts[0][0];

    if (nameParts.length > 1) {
      initials += nameParts[1][0];
    }

    return initials.toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _fetchContacts();
    _fetchChatUsers();
    _searchController.addListener(() {
      _filterContacts();
    });
  }

  Future<void> _fetchContacts() async {
    try {
      final permissionStatus = await FlutterContacts.permissions.request(PermissionType.read);

      if (permissionStatus != PermissionStatus.granted) {
        if (!mounted) return;

        setState(() {
          isFetchingContacts = false;
        });
        return;
      }

      final result = await FlutterContacts.getAll(
        properties: {
          ContactProperty.name,
          ContactProperty.phone,
        },
      );

      if (!mounted) return;

      setState(() {
        _contacts = result;
        _filteredContacts = List.from(result);
        isFetchingContacts = false;
      });
    } catch (e) {
      log('Error fetching contacts: $e');

      if (!mounted) return;

      setState(() {
        isFetchingContacts = false;
      });
    }
  }

  Future<void> _fetchChatUsers() async {
    final userIds = (await APIs.getMyUsersId().first).docs.map((e) => e.id).toList();

    if (userIds.isNotEmpty) {
      final chatUserDocs = (await APIs.getAllUsers(userIds).first).docs;

      setState(() {
        _chatUsers = chatUserDocs.map((e) => UserModel.fromJson(e.data())).toList();
        isFetchingChatUsers = false;
      });
    } else {
      setState(() {
        isFetchingChatUsers = false;
      });
    }
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredContacts = _contacts.where((contact) {
        final contactName = (contact.displayName ?? '').toLowerCase();

        return contactName.contains(query);
      }).toList();
    });
  }

  void _toggleSearch() {
    setState(() {
      if (isSearching) {
        _searchController.clear();
        _searchFocusNode.unfocus();
      } else {
        _searchFocusNode.requestFocus();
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
      _searchFocusNode.requestFocus();
    });
  }

  void _toggleUserSelection(UserModel user) {
    setState(() {
      if (selectedUsers.contains(user)) {
        selectedUsers.remove(user);
      } else {
        selectedUsers.add(user);
      }
    });
  }

  void _toggleContactSelection(Contact contact) {
    setState(() {
      if (selectedContacts.contains(contact)) {
        selectedContacts.remove(contact);
      } else {
        selectedContacts.add(contact);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = isFetchingContacts || isFetchingChatUsers;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 25),
          onPressed: () {
            if (isSearching) {
              _toggleSearch();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: isSearching
          ? TextSelectionTheme(
              data: TextSelectionThemeData(
                cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
              ),
              child: TextField(
                key: textFieldKey,
                focusNode: _searchFocusNode,
                cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                controller: _searchController,
                keyboardType:
                isNumericMode ? TextInputType.number : TextInputType.text,
                style: TextStyle(fontSize: ChatifySizes.fontSizeMd, letterSpacing: 0.5),
                decoration: InputDecoration(
                  hintText: S.of(context).searchContacts,
                  hintStyle: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.of(context).addParticipants, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
              ],
            ),
        actions: isSearching
          ? [
              IconButton(icon: Icon(isNumericMode ? Icons.keyboard : Icons.dialpad), onPressed: _toggleInputMode),
            ]
          : [
              IconButton(
                icon: Icon(isSearching ? CupertinoIcons.clear_circled_solid : Icons.search),
                onPressed: _toggleSearch,
              ),
            ],
      ),
      body: isLoading
        ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value))))
        : ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
              child: ListView(
                children: [
                  Column(
                    children: [
                      SizedBox(height: 8),
                      AppActionMenuItem(
                        icon: _buildIconContainer(Icons.person_add_alt_1_rounded, iconSize: 24, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                        title: S.of(context).newContact,
                        onTap: () {
                          final saveContactController = SaveContactController.instance;
                          final selectedOption = saveContactController.getOption();

                          Navigator.push(context, createPageRoute(NewContactScreen(user: APIs.me, selectedOption: selectedOption)));
                        },
                      ),
                      AppActionMenuItem(
                        icon: _buildIconContainer(Icons.group_add, iconSize: 24, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                        title: 'Пригласить по ссылке или QR-коду',
                        onTap: () {},
                      ),
                    ],
                  ),
                  if (selectedUsers.isNotEmpty || selectedContacts.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          ...selectedUsers.map((user) {
                            return _buildSelectedUserTile(user);
                          }),
                          ...selectedContacts.map((contact) {
                            return _buildSelectedContactTile(contact);
                          }),
                        ],
                      ),
                    ),
                  if (selectedUsers.isNotEmpty || selectedContacts.isNotEmpty)
                    const Divider(),
                  if (_chatUsers.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 6),
                      child: Text(S.of(context).contactsOnApp, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                    ),
                  ..._chatUsers.map((chatUser) => UseAppUserCard(
                    user: chatUser,
                    onUserSelected: (UserModel selectedUser) {
                      _toggleUserSelection(selectedUser);
                    },
                  )),
                  if (_filteredContacts.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 6),
                      child: Text(S.of(context).inviteOnApp, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                    ),
                  ..._filteredContacts.map((contact) => InviteUserCard(
                    contact: contact,
                    onInvite: () {},
                    onContactSelected: (Contact selectedContact) {
                      _toggleContactSelection(selectedContact);
                    },
                  )),
                  ListTile(contentPadding: const EdgeInsets.only(left: 30, right: 30, top: 8, bottom: 8),
                    leading: const CircleAvatar(
                      radius: 23,
                      backgroundColor: ChatifyColors.darkSlate,
                      child: Icon(Icons.share_outlined, color: ChatifyColors.white),
                    ),
                    title: Text(S.of(context).inviteViaLink, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    onTap: () {},
                  ),
            ],
          ),
        ),
      floatingActionButton: (selectedUsers.isNotEmpty || selectedContacts.isNotEmpty) ? Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: FloatingActionButton(
          heroTag: 'group',
          onPressed: () async {
            if (selectedUsers.isEmpty && selectedContacts.isEmpty) {
              Dialogs.showCustomDialog(context: context, message: S.of(context).atLeastOneContactSelected, duration: const Duration(seconds: 1));
            } else {
              Navigator.push(context, createPageRoute(
                AddNewGroupScreen(selectedUsers: selectedUsers.toList(), selectedContacts: selectedContacts.toList())),
              );
            }
          },
          backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
          foregroundColor: ChatifyColors.white,
          child: const Icon(Icons.check_rounded, size: 25),
        ),
      )
      : null,
    );
  }

  Widget _buildSelectedUserTile(UserModel user) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Column(
              children: [
                CircleAvatar(
                  backgroundImage: user.image.isNotEmpty ? NetworkImage(user.image) : null,
                  radius: 30,
                  child: user.image.isEmpty ? SvgPicture.asset(ChatifyVectors.profile, width: 60, height: 60) : null,
                ),
                const SizedBox(height: 4),
                Text(
                  user.name.length > 7 ? '${user.name.substring(0, 7)}...' : user.name,
                  style: TextStyle(fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            Positioned(
              bottom: 17,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  _toggleUserSelection(user);
                },
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ChatifyColors.black, width: 2)),
                  child: const CircleAvatar(backgroundColor: ChatifyColors.grey, radius: 12, child: Icon(Icons.close_rounded, size: 16, color: ChatifyColors.black)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectedContactTile(Contact contact) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  child: Text(_getContactInitials(contact), style: TextStyle(fontSize: ChatifySizes.fontSizeBg, fontWeight: FontWeight.w400)),
                ),
                const SizedBox(height: 4),
                Text(
                  (contact.displayName ?? '').length > 7 ? '${(contact.displayName ?? '').substring(0, 7)}...' : (contact.displayName ?? ''),
                  style: TextStyle(fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            Positioned(
              bottom: 17,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  _toggleContactSelection(contact);
                },
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ChatifyColors.black, width: 2)),
                  child: const CircleAvatar(backgroundColor: ChatifyColors.grey, radius: 12, child: Icon(Icons.close_rounded, size: 16, color: ChatifyColors.black)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIconContainer(IconData icon, {double iconSize = 24, required Color color}) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Icon(icon, size: iconSize, color: ChatifyColors.black),
    );
  }
}
