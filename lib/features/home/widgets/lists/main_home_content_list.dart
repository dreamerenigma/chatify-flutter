import 'package:chatify/features/home/widgets/lists/infos_app_list.dart';
import 'package:chatify/features/home/widgets/lists/support_list.dart';
import 'package:chatify/features/home/widgets/lists/user_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../api/apis.dart';
import '../../../../core/enums/selection_type.dart';
import '../../../ai/models/system_ai_model.dart';
import '../../../ai/widgets/lists/ai_assistant_list.dart';
import '../../../bot/models/bot_model.dart';
import '../../../bot/models/info_app_model.dart';
import '../../../bot/models/support_model.dart';
import '../../../bot/widgets/lists/bot_list.dart';
import '../../../chat/models/user_model.dart';
import '../../../community/models/community_model.dart';
import '../../../community/widgets/lists/community_list.dart';
import '../../../group/models/group_model.dart';
import '../../../newsletter/models/newsletter_model.dart';
import '../../../personalization/controllers/user_controller.dart';
import '../../../personalization/widgets/lists/group_list.dart';
import 'newsletter_list.dart';

class MainHomeContentList extends StatelessWidget {
  final List<GroupModel> groups;
  final List<NewsletterModel> newsletters;
  final List<CommunityModel> communities;
  final List<UserModel> users;
  final Set<String> pinnedChats;
  final Set<String> mutedChats;
  final List<SupportAppModel> supports;
  final List<InfoAppModel> infosApp;
  final List<BotModel> bots;
  final List<SystemAIModel> aiAssistants;
  final bool isSearching;
  final bool isTabsVisible;
  final bool isAccessKeyVisible;
  final bool isSelectionMode;
  final List<UserModel> searchList;
  final Set<String> selectedUserIds;
  final Set<String> selectedNewsletterIds;
  final Set<String> selectedCommunityIds;
  final Set<String> selectedGroupIds;
  final Set<String> selectedSupportIds;
  final Set<String> selectedInfoAppIds;
  final Set<String> selectedBotIds;
  final Map<String, DateTime> lastMessageTimes;
  final Function(UserModel) onUserSelected;
  final ValueChanged<NewsletterModel>? onNewsletterSelected;
  final ValueChanged<CommunityModel> onCommunitySelected;
  final ValueChanged<GroupModel> onGroupSelected;
  final ValueChanged<BotModel> onBotSelected;
  final ValueChanged<SystemAIModel> onAiAssistantSelected;
  final ValueChanged<SupportAppModel> onSupportSelected;
  final ValueChanged<InfoAppModel> onInfoAppSelected;
  final ValueChanged<int>? onNavigateToTab;
  final SelectionType selectionType;

  const MainHomeContentList({
    super.key,
    required this.groups,
    required this.newsletters,
    required this.communities,
    required this.users,
    required this.pinnedChats,
    required this.mutedChats,
    required this.supports,
    required this.infosApp,
    required this.bots,
    required this.aiAssistants,
    required this.isSearching,
    required this.isTabsVisible,
    required this.isAccessKeyVisible,
    required this.searchList,
    required this.selectedUserIds,
    required this.onUserSelected,
    required this.selectedNewsletterIds,
    required this.selectedCommunityIds,
    required this.selectedGroupIds,
    required this.selectedSupportIds,
    required this.selectedInfoAppIds,
    required this.selectedBotIds,
    required this.lastMessageTimes,
    required this.selectionType,
    required this.onCommunitySelected,
    required this.onGroupSelected,
    required this.onBotSelected,
    required this.onAiAssistantSelected,
    required this.onSupportSelected,
    required this.onInfoAppSelected,
    this.onNavigateToTab,
    this.isSelectionMode = false,
    this.onNewsletterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserName = Get.find<UserController>().currentUser.name;
    final isNewsletterSelection = selectionType == SelectionType.newsletters;
    final isCommunitySelection = selectionType == SelectionType.communities;
    final isChatSelection = selectionType == SelectionType.chats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isTabsVisible && !isAccessKeyVisible)
          const SizedBox(height: 6),
        if (users.isNotEmpty) ...[
          IgnorePointer(
            ignoring: selectionType != SelectionType.none && !isChatSelection,
            child: UserList(
              isSearching: isSearching,
              searchList: searchList,
              list: users,
              isSharing: false,
              onUserSelected: onUserSelected,
              selectedUserIds: selectedUserIds,
              pinnedChats: pinnedChats,
              mutedChats: mutedChats,
            ),
          ),
        ],
        if (aiAssistants.isNotEmpty)
          IgnorePointer(
            ignoring: isSelectionMode,
            child: AiAssistantList(assistants: aiAssistants, onAssistantSelected: onAiAssistantSelected, lastMessageTimes: lastMessageTimes),
          ),
        if (bots.isNotEmpty)
          IgnorePointer(
            ignoring: selectionType != SelectionType.none && selectionType != SelectionType.bots,
            child: BotList(
              bots: bots,
              onBotSelected: onBotSelected,
              user: APIs.me,
              isSelectionMode: selectionType == SelectionType.bots,
              selectedBotIds: selectedBotIds,
            ),
          ),
        if (groups.isNotEmpty)
          IgnorePointer(
            ignoring: isSelectionMode,
            child: GroupList(groups: groups, users: {}, currentUser: currentUserName, selectedGroupIds: selectedGroupIds, onGroupSelected: onGroupSelected),
          ),
        if (newsletters.isNotEmpty)
          IgnorePointer(
            ignoring: selectionType != SelectionType.none && !isNewsletterSelection,
            child: NewsletterList(
              newsletters: newsletters,
              isSelectionMode: selectionType == SelectionType.newsletters,
              selectedNewsletterIds: selectedNewsletterIds,
              onNewsletterSelected: onNewsletterSelected,
            ),
          ),
        if (communities.isNotEmpty)
          IgnorePointer(
            ignoring: selectionType != SelectionType.none && !isCommunitySelection,
            child: CommunityList(
              communities: communities,
              isHomeScreen: true,
              isSelectionMode: selectionType == SelectionType.communities,
              selectedCommunityIds: selectedCommunityIds,
              onCommunitySelected: onCommunitySelected,
            ),
          ),
        if (supports.isNotEmpty) ...[
          const SizedBox(height: 6),
          if (users.isEmpty)
            const SizedBox(height: 8),
          IgnorePointer(
            ignoring: selectionType != SelectionType.none && selectionType != SelectionType.supports,
            child: SupportList(
              supports: supports,
              onSupportSelected: onSupportSelected,
              isSelectionMode: selectionType == SelectionType.supports,
              selectedSupportIds: selectedSupportIds,
            ),
          ),
        ],
        if (infosApp.isNotEmpty && supports.isNotEmpty) ...[
          const SizedBox(height: 6),
          IgnorePointer(
            ignoring: selectionType != SelectionType.none && selectionType != SelectionType.infosApp,
            child: InfosAppList(
              infosApp: infosApp,
              isSelectionMode: selectionType == SelectionType.infosApp,
              onInfoAppSelected: onInfoAppSelected,
              selectedInfoAppIds: selectedInfoAppIds,
              support: supports.first,
              onNavigateToTab: onNavigateToTab,
            ),
          ),
        ],
      ],
    );
  }
}
