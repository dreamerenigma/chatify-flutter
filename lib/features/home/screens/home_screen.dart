import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:chatify/core/services/firebase/firebase_token_service.dart';
import 'package:chatify/core/services/mini_app/mini_app_api_service.dart';
import 'package:chatify/features/bot/models/support_model.dart';
import 'package:chatify/features/newsletter/models/newsletter_model.dart';
import 'package:chatify/features/updates/widgets/images/camera_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../api/ai_api.dart';
import '../../../api/apis.dart';
import '../../../api/bot_api.dart';
import '../../../api/community_api.dart';
import '../../../api/group_api.dart';
import '../../../api/newsletter_api.dart';
import '../../../api/search_api.dart';
import '../../../api/support_api.dart';
import '../../../core/enums/chat_list_type.dart';
import '../../../core/enums/global_search_result_type.dart';
import '../../../core/enums/global_search_tab_type.dart';
import '../../../core/enums/selection_type.dart';
import '../../../core/enums/snack_bar_position_type.dart';
import '../../../core/settings/chatify_settings.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../routes/custom_page_route.dart';
import '../../../test/test.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/platforms/platform_utils.dart';
import '../../../utils/popups/dialogs.dart';
import '../../ai/models/ai_conversation_model.dart';
import '../../ai/models/system_ai_model.dart';
import '../../ai/screens/assistant_ai_chat_screen.dart';
import '../../ai/widgets/dialogs/ai_assistant_intro_bottom_sheet_dialog.dart';
import '../../bot/models/bot_model.dart';
import '../../bot/models/info_app_model.dart';
import '../../bot/screens/bot_chat_screen.dart';
import '../../calls/models/recent_call_model.dart';
import '../../calls/widgets/buttons/calls_fab.dart';
import '../../chat/models/my_user_model.dart';
import '../../chat/models/user_model.dart';
import '../../chat/screens/chat_screen.dart';
import '../../community/models/community_model.dart';
import '../../group/models/group_model.dart';
import '../../personalization/controllers/user_controller.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../updates/widgets/buttons/status_fab.dart';
import '../widgets/bars/app_bars/global_search_bar.dart';
import '../widgets/bars/nav_bars/bottom_nav.dart';
import '../widgets/bars/app_bars/home_app_bar_widget.dart';
import '../widgets/bars/app_bars/selection_app_bar.dart';
import '../widgets/buttons/home_floating_action_button.dart';
import '../widgets/dialogs/delete_chat_dialog.dart';
import '../widgets/dialogs/no_sound_dialog.dart';
import '../widgets/items/home_item.dart';
import '../models/global_search_result_model.dart';
import '../widgets/search/global_search_results.dart';
import '../widgets/tabs/global_search_tabs.dart';
import '../widgets/widgets/home_screen_widget.dart';
import 'home_select_user_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;

  const HomeScreen({
    super.key,
    required this.user,
  });

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final List<UserModel> searchList = [];
  final List<RecentCallModel> recentCalls = [];
  final Set<String> selectedChats = <String>{};
  final Set<String> pinnedChats = <String>{};
  final Set<String> mutedChats = <String>{};
  final UserController userController = Get.find<UserController>();
  final PageController _pageController = PageController();
  final TextEditingController globalSearchController = TextEditingController();
  final FocusNode globalSearchFocusNode = FocusNode();
  final Set<String> selectedNewsletterIds = {};
  final Set<String> selectedCommunityIds = {};
  final Set<String> selectedGroupIds = {};
  final Set<String> selectedSupportIds = {};
  final Set<String> selectedInfoAppIds = {};
  final Set<String> selectedBotIds = {};
  final Map<String, int> userLastMessageTimes = {};
  final tokenService = FirebaseTokenService();
  late bool isHomeScreen;
  bool isSearching = false;
  bool isToolbarVisible = true;
  bool isLoading = true;
  bool isRequestingPermissions = true;
  bool isGlobalSearchActive = false;
  bool isGlobalSearchLoading = false;
  int selectedIndex = 0;
  int selectedChatsCount = 0;
  int searchRequestId = 0;
  String globalSearchQuery = '';
  String? globalSearchError;
  Timer? searchDebounce;
  List<GroupModel> groups = [];
  List<CommunityModel> communities = [];
  List<NewsletterModel> newsletters = [];
  List<UserModel> users = [];
  List<SupportAppModel> supports = [];
  List<InfoAppModel> infosApp = [];
  List<BotModel> bots = [];
  List<SystemAIModel> aiAssistants = [];
  List<MyUserModel> myUsers = [];
  List<HomeItem> homeItems = [];
  List<GlobalSearchResultModel> globalSearchResults = [];
  Map<String, DateTime> lastMessageTimes = {};
  ChatListType chatListType = ChatListType.all;
  SelectionType selectionType = SelectionType.none;
  GlobalSearchTabType? selectedGlobalSearchTab;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _myUsersSubscription;

  bool get isSelecting => selectionType != SelectionType.none;
  bool get isEmpty => users.isEmpty && groups.isEmpty && communities.isEmpty;

  int get unreadChatsCount {
    final total = myUsers.fold<int>(0, (total, chat) => total + chat.unreadCount);

    return total;
  }

  SystemAIModel _createDefaultAssistant() {
    return const SystemAIModel(
      id: 'chatify-ai-default',
      name: 'Chatify AI',
      description: 'Ваш персональный AI-помощник',
      shortDescription: 'Умный помощник',
      avatar: '',
      type: 'assistant',
      category: 'general',
      welcomeMessage: 'Привет! Чем могу помочь?',
      isEnabled: true,
      isFeatured: true,
      isPremium: false,
      modelId: 'qwen3:8b',
      capabilities: [],
      sortOrder: 0,
    );
  }

  @override
  void initState() {
    super.initState();
    isHomeScreen = selectedIndex == 0;
    WidgetsBinding.instance.addObserver(this);
    APIs.getSelfInfo();
    ChatifySettings.showChatifyAIButton.addListener(_onChatifyAIButtonChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_pageController.hasClients) {
        _pageController.animateToPage(selectedIndex, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
      }

      await _initializePermissions();

      if (!mounted) return;

      setState(() {
        isRequestingPermissions = false;
      });
    });
    _loadUserInfo();
    _fetchGroups();
    _fetchCommunities();
    _fetchNewsletters();
    _fetchSupportChat();
    _fetchInfoChats();
    _fetchBotChats();
    _listenToMyUsers();
    _loadAiConversationTimes();
    _loadAiAssistants();
    testFirebaseToken();
    testMiniAppsApi();
  }

  @override
  void dispose() {
    _myUsersSubscription?.cancel();
    searchDebounce?.cancel();
    _pageController.dispose();
    globalSearchController.dispose();
    globalSearchFocusNode.dispose();
    WidgetsBinding.instance.removeObserver(this);
    ChatifySettings.showChatifyAIButton.removeListener(_onChatifyAIButtonChanged);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arguments = ModalRoute.of(context)?.settings.arguments;
    final newGroupCreated = arguments is bool ? arguments : false;

    if (newGroupCreated) {
      _fetchGroups();
    }
    _fetchCommunities();
    _fetchNewsletters();
    _fetchSupportChat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (APIs.auth.currentUser == null) return;

    switch (state) {
      case AppLifecycleState.resumed:
        APIs.updateActiveStatus(true);
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        APIs.updateActiveStatus(false);
        break;
      case AppLifecycleState.hidden:
        APIs.updateActiveStatus(false);
        break;
    }
  }

  Future<void> testMiniAppsApi() async {
    log('========== MINI APPS API TEST ==========');

    try {
      log('[1] Starting API service...');

      final service = MiniAppApiService();

      log('[2] Calling getMiniApps()...');

      final result = await service.getMiniApps().timeout(const Duration(seconds: 20));

      log('[3] API response received');
      log('Success: ${result['success']}');
      log('Count: ${result['count']}');
      log('Apps: ${result['apps']}');
    } catch (e, stackTrace) {
      log('[ERROR] $e');
      log('$stackTrace');
    }

    log('========== MINI APPS API TEST END ==========');
  }

  Future<void> testFirebaseToken() async {
    try {
      final token = await FirebaseTokenService().getIdToken();

      log('Firebase ID Token received: ${token.isNotEmpty}');
      log('Token length: ${token.length}');
    } catch (e) {
      log('Token error: $e');
    }
  }

  Future<void> _initializePermissions() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return;
    }

    await Permission.microphone.request();
    await Permission.contacts.request();
    await Permission.notification.request();
    await Permission.camera.request();
    await Permission.photos.request();
  }

  Future<void> _loadUserInfo() async {
    await APIs.getSelfInfo();
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _handleArchiveSelectedChats() async {
    if (selectedChats.isEmpty) return;

    try {
      for (final userId in selectedChats) {
        await APIs.setChatArchived(userId: userId, archived: true);
      }

      clearSelection();
    } catch (e) {
      log('Error archiving chats: $e');
    }
  }

  Future<void> _handleUnarchiveSelectedChats() async {
    if (selectedChats.isEmpty) return;

    try {
      for (final userId in selectedChats) {
        await APIs.setChatArchived(userId: userId, archived: false);
      }

      clearSelection();
    } catch (e) {
      log('Error unarchiving chats: $e');
    }
  }

  Future<void> _handlePinSelectedChats() async {
    if (selectedChats.isEmpty) return;

    final bool allPinned = selectedChats.every((userId) => pinnedChats.contains(userId));

    try {
      for (final userId in selectedChats) {
        await APIs.setChatPinned(userId: userId, pinned: !allPinned);
      }

      clearSelection();
    } catch (e) {
      log('Error pinning chats: $e');
    }
  }

  void _fetchGroups() async {
    List<GroupModel> fetchedGroups = await GroupApi.getGroups();
    setState(() {
      groups = fetchedGroups;
      _rebuildHomeItems();
    });
  }

  void _fetchCommunities() async {
    List<CommunityModel> fetchedCommunities = await CommunityApi.getCommunity();
    setState(() {
      communities = fetchedCommunities;
      _rebuildHomeItems();
    });
  }

  void _fetchNewsletters() async {
    List<NewsletterModel> fetchedNewsletters = await NewsletterApi.getNewsletter();
    setState(() {
      newsletters = fetchedNewsletters;
      _rebuildHomeItems();
    });
  }

  void _fetchSupportChat() async {
    List<SupportAppModel> fetchedSupports = await SupportApi.getSupportChat();
    setState(() {
      supports = fetchedSupports;
      _rebuildHomeItems();
    });
  }

  Future<void> _fetchInfoChats() async {
    List<InfoAppModel> fetchInfoChats = await APIs.getInfoChat();
    setState(() {
      infosApp = fetchInfoChats;
      _rebuildHomeItems();
    });
  }

  Future<void> _fetchBotChats() async {
    try {
      final fetchedBots = await BotApi.getBotChat(APIs.me.id);

      if (!mounted) return;

      setState(() {
        bots = fetchedBots;
        _rebuildHomeItems();
      });
    } catch (e, stackTrace) {
      log('Ошибка загрузки чатов с ботами: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _openBotFromSearch(GlobalSearchResultModel result) async {
    FocusScope.of(context).unfocus();

    try {
      final bot = await BotApi.getBot(result.id);

      if (!mounted) return;

      if (bot == null) {
        CustomIconSnackBar.showAnimatedSnackBar(
          context,
          'Бот не найден',
          icon: const Icon(Icons.warning_amber_rounded, size: 26),
          iconColor: ChatifyColors.yellow,
          position: SnackBarPositionType.bottom,
          offset: 20,
        );
        return;
      }

      Navigator.of(context).push(MaterialPageRoute(builder: (_) => BotChatScreen(bot: bot, user: widget.user)));
    } catch (e, stackTrace) {
      log('[Open Bot] ERROR: $e');
      log('[Open Bot] STACK TRACE: $stackTrace');

      if (!mounted) return;

      CustomIconSnackBar.showAnimatedSnackBar(
        context,
        'Не удалось открыть бота: $e',
        icon: SvgPicture.asset(ChatifyVectors.closeCircle, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.danger, BlendMode.srcIn)),
        iconColor: ChatifyColors.danger,
        position: SnackBarPositionType.bottom,
        offset: 20,
      );
    }
  }

  Future<void> _loadAiConversationTimes() async {
    try {
      final conversations = await AIApi.getConversations();
      final times = <String, DateTime>{};

      for (final conversation in conversations) {
        if (conversation.isArchived || conversation.assistantId.isEmpty || conversation.messagesCount == 0) {
          log('[AI TIME] ПРОПУЩЕН');
          continue;
        }

        final previousTime = times[conversation.assistantId];

        if (previousTime == null || conversation.updatedAt.isAfter(previousTime)) {
          times[conversation.assistantId] = conversation.updatedAt;
        }
      }

      times.forEach((assistantId, dateTime) {
        log('[AI TIME] $assistantId => $dateTime');
      });

      if (!mounted) return;

      setState(() {
        lastMessageTimes = times;
      });

    } catch (e, stackTrace) {
      log('[AI TIME] ОШИБКА: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _loadAiAssistants() async {
    try {
      final assistants = await AIApi.getAssistants();
      log('[AI ASSISTANTS] API returned: ${assistants.length}');

      for (final assistant in assistants) {
        log('[AI ASSISTANTS] Raw model: ''${assistant.id} | ${assistant.name} | ''isEnabled: ${assistant.isEnabled} | ''sortOrder: ${assistant.sortOrder}');
      }

      final availableAssistants = assistants.where((assistant) => assistant.isEnabled).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      if (!mounted) return;

      setState(() {
        aiAssistants = availableAssistants;
      });

      log('[AI ASSISTANTS] Loaded: ${availableAssistants.length}');

      for (final assistant in availableAssistants) {
        log('[AI ASSISTANTS] ${assistant.id} | ${assistant.name} | ${assistant.modelId}');
      }
    } catch (e, stackTrace) {
      log('[AI ASSISTANTS] Loading error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void _listenToMyUsers() {
    _myUsersSubscription = APIs.getMyUsersId().listen((snapshot) {
      final userIds = snapshot.docs.map((doc) => doc.id).toList();

      userLastMessageTimes.clear();

      final newPinnedChats = <String>{};
      final newMutedChats = <String>{};
      final newMyUsers = <MyUserModel>[];
      final favoriteUsers = <String, bool>{};

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final lastMessageTime = int.tryParse(data['lastMessageTime']?.toString() ?? '') ?? 0;

        userLastMessageTimes[doc.id] = lastMessageTime;

        if (data['pinned'] == true) {
          newPinnedChats.add(doc.id);
        }

        if (data['muted'] == true) {
          newMutedChats.add(doc.id);
        }

        favoriteUsers[doc.id] = data['is_favorite'] == true;

        newMyUsers.add(MyUserModel.fromFirestore(doc));
      }

      if (!mounted) return;

      setState(() {
        myUsers = newMyUsers;
        pinnedChats..clear()..addAll(newPinnedChats);
        mutedChats..clear()..addAll(newMutedChats);
      });

      if (userIds.isEmpty) {
        setState(() {
          users = [];
          _rebuildHomeItems();
        });
        return;
      }

      APIs.getAllUsers(userIds).listen((usersSnapshot) {
        final loadedUsers = usersSnapshot.docs.map((doc) {
          final userData = {
            ...doc.data(),
            'id': doc.id,
            'is_favorite': favoriteUsers[doc.id] ?? false,
          };

          return APIs.createChatUserFromData(userData);
        }).toList();

        if (!mounted) return;

        setState(() {
          users = loadedUsers;
          _rebuildHomeItems();
        });
      });
    });
  }

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });

    if (_pageController.hasClients) {
      _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void clearSelection() {
    setState(() {
      selectedChats.clear();
      selectedNewsletterIds.clear();
      selectedCommunityIds.clear();
      selectedGroupIds.clear();
      selectedBotIds.clear();
      selectedSupportIds.clear();
      selectedInfoAppIds.clear();
      selectionType = SelectionType.none;
    });
  }

  void _handleDeleteSelectedChats() {
    if (selectedChats.isEmpty) return;

    final selectedUsers = users.where((user) => selectedChats.contains(user.id)).toList();

    if (selectedUsers.isEmpty) return;

    final allFromCurrentUser = selectedUsers.every((user) => user.id == APIs.user.uid);

    if (allFromCurrentUser) {
      showDeleteChatDialog(context, selectedUsers, APIs.me);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).unableDeleteUsersChats)));
    }
  }

  void onChatSelection(UserModel user) {
    setState(() {
      if (selectionType == SelectionType.none) {
        selectionType = SelectionType.chats;
      }

      if (selectionType != SelectionType.chats) {
        return;
      }

      if (selectedChats.contains(user.id)) {
        selectedChats.remove(user.id);
      } else {
        selectedChats.add(user.id);
      }

      if (selectedChats.isEmpty) {
        selectionType = SelectionType.none;
      }
    });
  }

  void onNewsletterSelection(NewsletterModel newsletter) {
    setState(() {
      if (selectionType == SelectionType.none) {
        selectionType = SelectionType.newsletters;
      }

      if (selectionType != SelectionType.newsletters) {
        return;
      }

      if (selectedNewsletterIds.contains(newsletter.id)) {
        selectedNewsletterIds.remove(newsletter.id);
      } else {
        selectedNewsletterIds.add(newsletter.id);
      }

      if (selectedNewsletterIds.isEmpty) {
        selectionType = SelectionType.none;
      }
    });
  }

  void onCommunitySelection(CommunityModel community) {
    setState(() {
      if (selectionType == SelectionType.none) {
        selectionType = SelectionType.communities;
      }

      if (selectionType != SelectionType.communities) {
        return;
      }

      if (selectedCommunityIds.contains(community.id)) {
        selectedCommunityIds.remove(community.id);
      } else {
        selectedCommunityIds.add(community.id);
      }

      if (selectedCommunityIds.isEmpty) {
        selectionType = SelectionType.none;
      }
    });
  }

  void onGroupSelection(GroupModel group) {
    setState(() {
      if (selectionType == SelectionType.none) {
        selectionType = SelectionType.groups;
      }

      if (selectionType != SelectionType.groups) {
        return;
      }

      if (selectedGroupIds.contains(group.id)) {
        selectedGroupIds.remove(group.id);
      } else {
        selectedGroupIds.add(group.id);
      }

      if (selectedGroupIds.isEmpty) {
        selectionType = SelectionType.none;
      }
    });
  }

  void onSupportSelection(SupportAppModel support) {
    setState(() {
      if (selectionType == SelectionType.none) {
        selectionType = SelectionType.supports;
      }

      if (selectionType != SelectionType.supports) {
        return;
      }

      if (selectedSupportIds.contains(support.id)) {
        selectedSupportIds.remove(support.id);
      } else {
        selectedSupportIds.add(support.id);
      }

      if (selectedSupportIds.isEmpty) {
        selectionType = SelectionType.none;
      }
    });
  }

  void onInfoAppSelection(InfoAppModel infoApp) {
    setState(() {
      if (selectionType == SelectionType.none) {
        selectionType = SelectionType.infosApp;
      }

      if (selectionType != SelectionType.infosApp) {
        return;
      }

      if (selectedInfoAppIds.contains(infoApp.id)) {
        selectedInfoAppIds.remove(infoApp.id);
      } else {
        selectedInfoAppIds.add(infoApp.id);
      }

      if (selectedInfoAppIds.isEmpty) {
        selectionType = SelectionType.none;
      }
    });
  }

  void onBotSelection(BotModel bot) {
    setState(() {
      if (selectionType == SelectionType.none) {
        selectionType = SelectionType.bots;
      }

      if (selectionType != SelectionType.bots) {
        return;
      }

      if (selectedBotIds.contains(bot.id)) {
        selectedBotIds.remove(bot.id);
      } else {
        selectedBotIds.add(bot.id);
      }

      if (selectedBotIds.isEmpty) {
        selectionType = SelectionType.none;
      }
    });
  }

  void _rebuildHomeItems() {
    final items = <HomeItem>[];

    for (final user in users) {
      items.add(ChatHomeItem(user: user, activityTime: userLastMessageTimes[user.id] ?? 0));
    }

    for (final group in groups) {
      items.add(GroupHomeItem(group: group, activityTime: group.lastMessageTimestamp));
    }

    for (final community in communities) {
      items.add(CommunityHomeItem(community: community, activityTime: 0));
    }

    for (final newsletter in newsletters) {
      items.add(NewsletterHomeItem(newsletter: newsletter, activityTime: 0));
    }

    for (final support in supports) {
      items.add(SupportHomeItem(support: support, activityTime: 0));
    }

    for (final info in infosApp) {
      items.add(InfoAppHomeItem(info: info, activityTime: 0));
    }

    items.sort((a, b) => b.activityTime.compareTo(a.activityTime));

    homeItems = items;
  }

  void openGlobalSearch() {
    setState(() {
      isGlobalSearchActive = true;
      isSearching = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !isGlobalSearchActive) return;

      globalSearchFocusNode.requestFocus();
    });
  }

  void closeGlobalSearch() {
    setState(() {
      isGlobalSearchActive = false;
      globalSearchQuery = '';
      isSearching = false;
    });

    globalSearchFocusNode.unfocus();
    globalSearchController.clear();
  }

  void onGlobalSearchChanged(String value) {
    final query = value.trim();

    searchDebounce?.cancel();

    setState(() {
      globalSearchQuery = query;
      globalSearchError = null;
      globalSearchResults = [];
      isGlobalSearchLoading = query.isNotEmpty;
    });

    final requestId = ++searchRequestId;

    if (query.isEmpty) {
      setState(() {
        isGlobalSearchLoading = false;
      });
      return;
    }

    searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () async {
        try {
          final results = await SearchApi.search(query);

          if (!mounted || requestId != searchRequestId) return;

          setState(() {
            globalSearchResults = results;
            isGlobalSearchLoading = false;
          });
        } catch (e, stackTrace) {
          log('Global search error: $e');
          log('Stack trace: $stackTrace');

          if (!mounted || requestId != searchRequestId) return;

          setState(() {
            globalSearchResults = [];
            isGlobalSearchLoading = false;
            globalSearchError = 'Не удалось выполнить поиск';
          });
        }
      },
    );
  }

  void _onGlobalSearchResultTap(GlobalSearchResultModel result) {
    FocusScope.of(context).unfocus();

    switch (result.type) {
      case GlobalSearchResultType.bot:
        _openBotFromSearch(result);
        break;
      case GlobalSearchResultType.user:
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(user: widget.user)));
        break;
      case GlobalSearchResultType.group:
        break;
      case GlobalSearchResultType.channel:
        break;
      case GlobalSearchResultType.community:
        break;
    }
  }

  void _onAiPressed() {
    final availableAssistants = aiAssistants.where((assistant) => assistant.isEnabled).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final assistant = availableAssistants.isNotEmpty ? availableAssistants.first : _createDefaultAssistant();

    showAIAssistantIntroBottomDialog(
      context,
      aiAssistants: availableAssistants.isNotEmpty ? availableAssistants : [assistant],
      assistant: assistant,
      onContinue: _addAiAssistant,
    );
  }

  void _onChatifyAIButtonChanged() {
    if (!mounted) return;

    setState(() {});
  }

  void _addAiAssistant(SystemAIModel assistant) {
    setState(() {
      final exists = aiAssistants.any((item) => item.id == assistant.id);

      if (!exists) {
        aiAssistants.add(assistant);
      }
    });
  }

  void _onAiAssistantSelected(SystemAIModel assistant) {
    Navigator.push(context, createPageRoute(AssistantAIChatScreen(assistant: assistant)));
  }

  void _updateLastMessageTimes(List<AiConversationModel> conversations) {
    final Map<String, DateTime> times = {};

    for (final conversation in conversations) {
      if (conversation.isArchived || conversation.assistantId.isEmpty) {
        continue;
      }

      if (conversation.messagesCount == 0) {
        continue;
      }

      final currentTime = times[conversation.assistantId];

      if (currentTime == null || conversation.updatedAt.isAfter(currentTime)) {
        times[conversation.assistantId] = conversation.updatedAt;
      }
    }

    if (!mounted) return;

    setState(() {
      lastMessageTimes = times;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMuted = selectedChats.isNotEmpty && selectedChats.every((id) => mutedChats.contains(id));
    isHomeScreen = selectedIndex == 0;

    return GestureDetector(
      onTap: () {
        if (isSearching) {
          setState(() {
            isSearching = false;
          });
        }
      },
      child: Scaffold(
        backgroundColor: isWebOrWindows ? context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.grey.withAlpha((0.7 * 255).toInt()) : null,
        appBar: defaultTargetPlatform == TargetPlatform.windows
          ? null
          : selectionType == SelectionType.groups
            ? SelectionAppBar(
                selectedChatsCount: selectedGroupIds.length,
                onClearSelection: clearSelection,
                onDelete: () {},
                onPin: () {},
                onMute: () {},
                onArchive: () {},
                isNewsletterMode: false,
              )
          : selectionType == SelectionType.newsletters
            ? SelectionAppBar(
                selectedChatsCount: selectedNewsletterIds.length,
                onClearSelection: clearSelection,
                onDelete: () {},
                onMute: () {},
                onArchive: () {},
                isNewsletterMode: true,
              )
            : selectionType == SelectionType.communities
              ? SelectionAppBar(
                  selectedChatsCount: selectedCommunityIds.length,
                  onClearSelection: clearSelection,
                  onDelete: () {},
                  onMute: () {},
                  onArchive: () {},
                  isCommunityMode: true,
                )
            : selectionType == SelectionType.bots
              ? SelectionAppBar(
                  selectedChatsCount: selectedBotIds.length,
                  onClearSelection: clearSelection,
                  onDelete: () {},
                  onMute: () {},
                  onArchive: () {},
                  isNewsletterMode: false,
                )
            : selectionType == SelectionType.supports
              ? SelectionAppBar(
                  selectedChatsCount: selectedSupportIds.length,
                  onClearSelection: clearSelection,
                  onPin: () {},
                  onDelete: () {},
                  onMute: () {},
                  onArchive: () {},
                  isNewsletterMode: false,
                  isSupportMode: true,
                )
            : selectionType == SelectionType.infosApp
              ? SelectionAppBar(
                  selectedChatsCount: selectedInfoAppIds.length,
                  onClearSelection: clearSelection,
                  onPin: () {},
                  onDelete: () {},
                  onMute: () {},
                  onArchive: () {},
                  isNewsletterMode: false,
                  isInfoAppMode: true,
                )
            : selectionType == SelectionType.chats
              ? SelectionAppBar(
                  selectedChatsCount: selectedChats.length,
                  onClearSelection: clearSelection,
                  onDelete: _handleDeleteSelectedChats,
                  onPin: _handlePinSelectedChats,
                  isNewsletterMode: false,
                  onMute: () async {
                    if (selectedChats.isEmpty) return;

                    if (isMuted) {
                      try {
                        for (final userId in selectedChats) {
                          await APIs.setChatMuted(userId: userId, muted: false);
                        }

                        clearSelection();
                      } catch (e) {
                        log('Error unmuting chats: $e');
                      }

                      return;
                    }

                    final initialDuration = await APIs.getChatMutedDuration(selectedChats.first);

                    if (!context.mounted) return;

                    showNoSoundDialog(
                      context,
                      initialDuration,
                      (duration) async {
                        try {
                          for (final userId in selectedChats) {
                            await APIs.setChatMuted(userId: userId, muted: true, duration: duration);
                          }

                          clearSelection();
                        } catch (e) {
                          log('Error muting chats: $e');
                        }
                      },
                    );
                  },
                  onArchive: chatListType == ChatListType.archived ? _handleUnarchiveSelectedChats : _handleArchiveSelectedChats,
                  isPinned: selectedChats.isNotEmpty && selectedChats.every((id) => pinnedChats.contains(id)),
                  isMuted: selectedChats.isNotEmpty && selectedChats.every((id) => mutedChats.contains(id)),
                )
              : selectedIndex == 0
                ? isGlobalSearchActive
                  ? GlobalSearchBar(
                      controller: globalSearchController,
                      focusNode: globalSearchFocusNode,
                      onChanged: onGlobalSearchChanged,
                      onBack: closeGlobalSearch,
                      selectedTab: selectedGlobalSearchTab,
                      onClearSelection: () {
                        setState(() {
                          selectedGlobalSearchTab = null;
                        });
                      },
                    )
                  : HomeAppBarWidget(
                      isSearching: isSearching,
                      users: users,
                      user: widget.user,
                      hintText: S.of(context).search,
                      searchList: searchList,
                      selectedIndex: selectedIndex,
                      onSearch: (val) {
                        searchList.clear();

                        for (final user in users) {
                          if (user.name.toLowerCase().contains(val.toLowerCase()) || user.email.toLowerCase().contains(val.toLowerCase())) {
                            searchList.add(user);
                          }
                        }

                        setState(() {});
                      },
                      onToggleSearch: openGlobalSearch,
                      onCameraPressed: () {
                        Navigator.push(context, createPageRoute(CameraScreen(chatTarget: widget.user)));
                      },
                      onTestPressed: () async {
                        await Test.testCreateBotWithForeignOwner();
                      },
                    )
                : null,
        floatingActionButton: getCurrentFloatingActionButton(),
        body: isGlobalSearchActive
          ? globalSearchQuery.isEmpty
              ? selectedGlobalSearchTab == null
                  ? GlobalSearchTabs(
                      onTabChanged: (tab) {
                        setState(() {
                          selectedGlobalSearchTab = tab;
                        });
                      },
                    )
                  : const SizedBox.shrink()
              : isGlobalSearchLoading
                  ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 4))
                  : globalSearchError != null
                    ? Center(child: Text(globalSearchError!))
                    : GlobalSearchResults(query: globalSearchQuery, results: globalSearchResults, onResultTap: _onGlobalSearchResultTap)
          : HomeScreenWidget(
              selectedIndex: selectedIndex,
              pageController: _pageController,
              isHomeScreen: isHomeScreen,
              isSearching: isSearching,
              groups: groups,
              users: users,
              newsletters: newsletters,
              communities: communities,
              searchList: searchList,
              supports: supports,
              infosApp: infosApp,
              bot: bots,
              selectedChats: selectedChats,
              onPageChanged: _onPageChanged,
              onItemTapped: onItemTapped,
              onUserSelected: onChatSelection,
              onGroupSelected: onGroupSelection,
              onNewsletterSelected: onNewsletterSelection,
              onCommunitySelected: onCommunitySelection,
              onBotSelected: onBotSelection,
              onAiAssistantSelected: _onAiAssistantSelected,
              onSupportSelected: onSupportSelection,
              onInfoAppSelected: onInfoAppSelection,
              user: widget.user,
              selectionType: selectionType,
              selectedNewsletterIds: selectedNewsletterIds,
              selectedCommunityIds: selectedCommunityIds,
              selectedGroupIds: selectedGroupIds,
              selectedSupportIds: selectedSupportIds,
              selectedInfoAppIds: selectedInfoAppIds,
              selectedBotIds: selectedBotIds,
              pinnedChats: pinnedChats,
              mutedChats: mutedChats,
              myUsers: myUsers,
              userLastMessageTimes: userLastMessageTimes,
              aiAssistants: aiAssistants,
              lastMessageTimes: lastMessageTimes,
            ),
        bottomNavigationBar: defaultTargetPlatform != TargetPlatform.windows && !isGlobalSearchActive
          ? BottomNavBar(selectedIndex: selectedIndex, onItemTapped: onItemTapped, unreadChatsCount: unreadChatsCount)
          : null,
      ),
    );
  }

  Widget? getCurrentFloatingActionButton() {
    if (isGlobalSearchActive) return null;

    switch (selectedIndex) {
      case 0:
        return HomeFloatingActionButton(
          isEmpty: isEmpty,
          showAiButton: ChatifySettings.showChatifyAIButton.value,
          backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
          onPressed: () {
            Navigator.push(context, createPageRoute(HomeSelectUserScreen(user: widget.user)));
          },
          onAiPressed: () {
            _onAiPressed();
          },
        );
      case 1:
        return StatusFAB(user: widget.user);
      case 3:
        return CallsFAB(
          isEmpty: recentCalls.isEmpty,
          backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
          onPressed: () {},
        );
      default:
        return null;
    }
  }
}
