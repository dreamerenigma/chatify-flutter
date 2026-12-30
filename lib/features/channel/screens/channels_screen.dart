import 'dart:developer';
import 'package:chatify/api/channel_api.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/channel/screens/channel_screen.dart';
import 'package:chatify/features/channel/widgets/cards/channel_card.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class ChannelsScreen extends StatefulWidget {
  final UserModel user;

  const ChannelsScreen({
    super.key,
    required this.user,
  });

  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final Set<String> _subscribedChannelIds = {};
  List<ChannelModel> _channels = [];
  bool _isLoading = true;
  bool _isSearching = false;
  bool showClearButton = true;
  String? _errorMessage;

  String _normalizeSearch(String value) {
    return value.toLowerCase().replaceAll('ё', 'е').trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  List<ChannelModel> get _filteredChannels {
    final query = _normalizeSearch(_searchController.text);

    if (query.isEmpty) return _channels;

    return _channels.where((channel) {
      final channelName = _normalizeSearch(channel.name);

      return channelName.contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadChannels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() {
      _isSearching = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();

    setState(() {
      _isSearching = false;
    });
  }

  void _onSearchChanged(String value) {
    setState(() {});
  }

  Future<void> _loadChannels() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) {
        throw Exception('Пользователь не авторизован.');
      }

      final result = await ChannelApi.getChannels();
      final channels = result.where((channel) => channel.isPublic && channel.ownerId != uid).toList();

      final subscriptionResults = await Future.wait(
        channels.map((channel) async {
          final followerDoc = await ChannelApi.channels.doc(channel.id).collection('followers').doc(uid).get();

          return MapEntry(channel.id, followerDoc.exists);
        }),
      );

      final subscribedIds = <String>{};

      for (final entry in subscriptionResults) {
        if (entry.value) {
          subscribedIds.add(entry.key);
        }
      }

      channels.sort((a, b) {
        final comparison = b.subscribersCount.compareTo(a.subscribersCount);

        if (comparison != 0) return comparison;

        return b.createdAt.compareTo(a.createdAt);
      });

      if (!mounted) return;

      setState(() {
        _channels = channels;
        _subscribedChannelIds..clear()..addAll(subscribedIds);
        _isLoading = false;
      });
    } catch (e) {
      log('Ошибка загрузки каналов: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Не удалось загрузить каналы';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Padding(
          padding: EdgeInsets.only( top: _isSearching ? MediaQuery.of(context).padding.top : 0),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slideAnimation = Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero).animate(animation);

              return FadeTransition(opacity: animation, child: SlideTransition(position: slideAnimation, child: child));
            },
            child: _isSearching
              ? SizedBox(key: const ValueKey('search'), height: kToolbarHeight, child: _buildSearchField())
              : AppBar(
                  key: const ValueKey('normal'),
                  title: Text('Каналы', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
                  titleSpacing: 0,
                  backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 25),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  actions: [
                    IconButton(icon: const Icon(Icons.search, size: 25), tooltip: 'Поиск', onPressed: _openSearch),
                    IconButton(icon: const Icon(Icons.filter_list_rounded, size: 25), tooltip: 'Фильтрация', onPressed: () {}),
                    const SizedBox(width: 8),
                  ],
                ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 8, top: 12, bottom: 12),
            child: Row(
              children: [
                Text('Смотреть каналы', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Material(
                    color: ChatifyColors.transparent,
                    child: InkWell(
                      splashFactory: NoSplash.splashFactory,
                      borderRadius: BorderRadius.circular(35),
                      splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                      highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                      hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                      onTap: () {},
                      child: Ink(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.grey, borderRadius: BorderRadius.circular(35)),
                        child: const Text('Все', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildChannelsContent()),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.lightGrey, borderRadius: BorderRadius.circular(30)),
        child: TextSelectionTheme(
          data: TextSelectionThemeData(
            cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
            selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
            selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: _onSearchChanged,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.search,
            style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
            decoration: InputDecoration(
              hintText: 'Поиск каналов',
              hintStyle: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
              prefixIcon: IconButton(onPressed: _closeSearch, icon: const Icon(Icons.arrow_back_rounded, size: 25)),
              suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close_rounded, size: 25, color: ChatifyColors.darkGrey),
                    onPressed: () {
                      _searchController.clear();
                      _searchFocusNode.requestFocus();
                      setState(() {});
                    },
                  )
                : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.only(top: 8),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChannelsContent() {
    final channels = _filteredChannels;

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3));
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
            const SizedBox(height: 12),
            TextButton(onPressed: _loadChannels, child: Text('Повторить', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
          ],
        ),
      );
    }

    if (channels.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.trim().isNotEmpty ? 'Каналы не найдены' : 'Пока нет доступных каналов',
          style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
        ),
      );
    }

    return RefreshIndicator(
      color: colorsController.getColor(colorsController.selectedColorScheme.value),
      onRefresh: _loadChannels,
      child: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: ListView.builder(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 20),
          itemCount: channels.length,
          itemBuilder: (context, index) {
            final channel = channels[index];

            return ChannelCard(
              channel: channel,
              isSubscribed: _subscribedChannelIds.contains(channel.id),
              onTap: () {
                Navigator.push(context, createPageRoute(ChannelScreen(channel: channel, user: widget.user)));
              },
              onSubscribe: () async {
                try {
                  final subscribed = await ChannelApi.subscribeToChannel(channel.id);

                  if (!subscribed || !mounted) return;

                  setState(() {
                    _subscribedChannelIds.add(channel.id);
                  });
                } catch (e) {
                  log('Ошибка подписки на канал: $e');
                }
              },
            );
          },
        ),
      ),
    );
  }
}
