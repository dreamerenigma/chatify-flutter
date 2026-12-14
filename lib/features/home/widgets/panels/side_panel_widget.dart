import 'package:chatify/features/bot/models/support_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../bot/models/info_app_model.dart';
import '../../../bot/widgets/widget/support_chat_widget.dart';
import '../../../chat/models/user_model.dart';
import '../../../chat/widgets/widget/chat_widget.dart';
import '../../../community/models/community_model.dart';
import '../../../community/widgets/widget/community_widget.dart';
import '../../../group/models/group_model.dart';
import '../../../personalization/controllers/user_controller.dart';
import '../../../group/widgets/widget/group_chat_widget.dart';
import '../../../newsletter/widgets/widget/newsletter_widget.dart';
import '../../../newsletter/models/newsletter_model.dart';
import '../widgets/archive_widget.dart';
import '../widgets/calls_widget.dart';
import '../widgets/chats_widget.dart';
import '../widgets/communities_screen_widget.dart';
import '../widgets/communities_widget.dart';
import '../widgets/favorite_widget.dart';
import '../widgets/status_widget.dart';
import '../widgets/calls_screen_widget.dart';
import '../widgets/main_screen_widget.dart';
import '../widgets/status_screen_widget.dart';

class SidePanelWidget extends StatefulWidget {
  final double sidePanelWidth;
  final double minSidePanelWidth;
  final double maxSidePanelWidth;
  final ValueChanged<double> onWidthChanged;
  final bool isClicked;
  final bool isHovered ;
  final List<GroupModel> groups;
  final List<NewsletterModel> newsletters;
  final List<CommunityModel> communities;
  final List<UserModel> users;
  final List<SupportAppModel> supports;
  final List<InfoAppModel> infosApp;
  final Set<String> selectedUserIds;
  final Set<String> pinnedChats;
  final Set<String> mutedChats;
  final bool isSearching;
  final List<UserModel> searchList;
  final int selectedIndex;
  final UserModel user;

  const SidePanelWidget({
    super.key,
    required this.sidePanelWidth,
    required this.minSidePanelWidth,
    required this.maxSidePanelWidth,
    required this.onWidthChanged,
    required this.isClicked,
    required this.isHovered,
    required this.groups,
    required this.newsletters,
    required this.communities,
    required this.users,
    required this.supports,
    required this.infosApp,
    required this.selectedUserIds,
    required this.pinnedChats,
    required this.mutedChats,
    required this.isSearching,
    required this.searchList,
    required this.selectedIndex,
    required this.user,
  });

  @override
  State<SidePanelWidget> createState() => _SidePanelWidgetState();
}

class _SidePanelWidgetState extends State<SidePanelWidget> {
  final GetStorage box = GetStorage();
  final userController = Get.find<UserController>();
  GroupModel? selectedGroup;
  NewsletterModel? selectedNewsletter;
  CommunityModel? selectedCommunity;
  UserModel? selectedUser;
  SupportAppModel? selectedSupport;
  InfoAppModel? selectedInfoApp;
  double newSidePanelWidth = 0;
  bool isHovered = false;
  bool isClicked = false;
  bool showCurrentCall = false;
  bool isCalling = false;

  @override
  void initState() {
    super.initState();
    newSidePanelWidth = widget.sidePanelWidth;
    _loadWidth();
  }

  void _loadWidth() {
    double savedWidth = box.read('sidePanelWidth') ?? widget.sidePanelWidth;
    setState(() {
      newSidePanelWidth = savedWidth;
    });
  }

  void _saveWidth() {
    box.write('sidePanelWidth', newSidePanelWidth);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWideScreen = constraints.maxWidth >= 600;
        bool hideSidePanel = (selectedUser != null && constraints.maxWidth < 600);

        return Stack(
          children: [
            Row(
              children: [
                if (!hideSidePanel)
                  Flexible(
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.lightGrey,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(12)),
                        border: Border(
                          top: BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey),
                          left: BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey),
                          right: BorderSide.none,
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: switch (widget.selectedIndex) {
                              0 => ChatsWidget(
                                user: widget.user,
                                groups: widget.groups,
                                newsletters: widget.newsletters,
                                communities: widget.communities,
                                users: widget.users,
                                supports: widget.supports,
                                infosApp:  widget.infosApp,
                                isSearching: widget.isSearching,
                                searchList: widget.searchList,
                                selectedUser: selectedUser,
                                pinnedChats: widget.pinnedChats,
                                mutedChats: widget.mutedChats,
                                onGroupSelected: (group) {
                                  setState(() {
                                    selectedGroup = group;
                                    selectedNewsletter = null;
                                    selectedCommunity = null;
                                    selectedUser = null;
                                    selectedSupport = null;
                                    selectedInfoApp = null;
                                  });
                                },
                                onNewsletterSelected: (newsletter) {
                                  setState(() {
                                    selectedNewsletter = newsletter;
                                    selectedGroup = null;
                                    selectedCommunity = null;
                                    selectedUser = null;
                                    selectedSupport = null;
                                    selectedInfoApp = null;
                                  });
                                },
                                onCommunitySelected: (community) {
                                  setState(() {
                                    selectedCommunity = community;
                                    selectedUser = null;
                                    selectedGroup = null;
                                    selectedNewsletter = null;
                                    selectedSupport = null;
                                    selectedInfoApp = null;
                                  });
                                },
                                onUserSelected: (chatUser) {
                                  setState(() {
                                    selectedUser = chatUser;
                                    selectedGroup = null;
                                    selectedNewsletter = null;
                                    selectedCommunity = null;
                                    selectedSupport = null;
                                    selectedInfoApp = null;
                                  });
                                },
                                onSupportSelected: (support) {
                                  setState(() {
                                    selectedSupport = support;
                                    selectedGroup = null;
                                    selectedNewsletter = null;
                                    selectedUser = null;
                                    selectedCommunity = null;
                                    selectedInfoApp = null;
                                  });
                                },
                                onInfoAppSelected: (infoApp) {
                                  setState(() {
                                    selectedInfoApp = infoApp;
                                    selectedGroup = null;
                                    selectedNewsletter = null;
                                    selectedCommunity = null;
                                    selectedUser = null;
                                    selectedSupport = null;
                                  });
                                },
                                selectedUserIds: widget.selectedUserIds,
                                ),
                              1 => CallsWidget(
                                groupName: '',
                                groupImage: '',
                                showCurrentCall: showCurrentCall,
                                onStartCall: () {
                                  setState(() => showCurrentCall = true);
                                }),
                              2 => StatusWidget(user: widget.user),
                              3 => CommunitiesWidget(user: widget.user),
                              4 => FavoriteWidget(),
                              5 => ArchiveWidget(isSearching: widget.isSearching, searchList: widget.searchList, users: widget.users, archivedUsers: [], user: widget.user),
                              _ => const SizedBox.shrink(),
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isWideScreen) ...[
                    Container(
                      width: constraints.maxWidth - newSidePanelWidth,
                      decoration: BoxDecoration(
                        color: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.lightGrey,
                        border: Border(top: BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey, width: 1)),
                      ),
                      child: _buildCenteredContent(),
                    ),
                  ] else if (selectedUser != null) ...[
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.lightGrey,
                          border: Border(top: BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey, width: 1)),
                        ),
                        child: _buildCenteredContent(),
                      ),
                    ),
                  ],
                ],
              ),
            if (isWideScreen)
              Positioned(
                left: newSidePanelWidth,
                top: 0,
                bottom: 0,
                width: 10,
                child: MouseRegion(
                  cursor: isHovered || isClicked ? SystemMouseCursors.resizeLeftRight : SystemMouseCursors.basic,
                  onEnter: (_) {
                    if (!isClicked) setState(() => isHovered = true);
                  },
                  onExit: (_) {
                    if (!isClicked) setState(() => isHovered = false);
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onPanStart: (_) => setState(() => isClicked = true),
                    onPanEnd: (_) {
                      setState(() => isClicked = false);
                      _saveWidth();
                    },
                    onPanCancel: () => setState(() => isClicked = false),
                    onPanUpdate: (details) {
                      if (isClicked) {
                        setState(() {
                          newSidePanelWidth += details.delta.dx;
                          newSidePanelWidth = newSidePanelWidth.clamp(widget.minSidePanelWidth, widget.maxSidePanelWidth);
                          widget.onWidthChanged(newSidePanelWidth);
                        });
                      }
                    },
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: isHovered || isClicked ? 7 : 1,
                        height: double.infinity,
                        color: isClicked ? ChatifyColors.darkerGrey.withAlpha((0.5 * 255).toInt()) : isHovered
                          ? ChatifyColors.darkerGrey.withAlpha((0.5 * 255).toInt())
                          : (context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCenteredContent() {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isSmallScreen = screenWidth < 600;
    Widget content;

    switch (widget.selectedIndex) {
      case 0:
        if (selectedGroup != null) {
          content = GroupChatWidget(sidePanelWidth: newSidePanelWidth, group: selectedGroup!, user: widget.user, users: {});
        } else if (selectedNewsletter != null) {
          content = NewsletterWidget(sidePanelWidth: newSidePanelWidth, newsletter: selectedNewsletter!, newsletters: widget.newsletters.map((n) => n.creatorName).toSet().toList(), user: widget.user);
        } else if (selectedCommunity != null) {
          content = CommunityWidget(sidePanelWidth: newSidePanelWidth, community: selectedCommunity!, user: widget.user);
        } else if (selectedUser != null) {
          content = ChatWidget(sidePanelWidth: isSmallScreen ? screenWidth : newSidePanelWidth, user: selectedUser!);
        } else if (selectedSupport != null) {
          content = SupportChatWidget(sidePanelWidth: isSmallScreen ? screenWidth : newSidePanelWidth, support: selectedSupport!, user: widget.user);
        } else {
          content = MainScreenWidget(sidePanelWidth: newSidePanelWidth);
        }
        break;
      case 1:
        content = CallsScreenWidget(
          sidePanelWidth: newSidePanelWidth,
          isCalling: isCalling,
          onStartCall: () {
            setState(() => showCurrentCall = true);
          },
          onCallingChanged: (value) {
            setState(() => isCalling = value);
          },
        );
        break;
      case 2:
        content = StatusScreenWidget(sidePanelWidth: newSidePanelWidth);
        break;
      case 3:
        content = CommunitiesScreenWidget(sidePanelWidth: newSidePanelWidth);
        break;
      case 4:
        content = MainScreenWidget(sidePanelWidth: newSidePanelWidth);
        break;
      case 5:
        content = MainScreenWidget(sidePanelWidth: newSidePanelWidth);
        break;
      default:
        content = SizedBox.shrink();
    }

    return isSmallScreen ? Expanded(child: content) : content;
  }
}

