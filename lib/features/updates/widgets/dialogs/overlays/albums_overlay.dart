import 'package:chatify/features/updates/widgets/dialogs/overlays/widgets/album_preview.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../personalization/widgets/dialogs/light_dialog.dart';

OverlayEntry showAlbumsOverlay(
  BuildContext context, {
  required LayerLink link,
  required List<AssetPathEntity> albums,
  required bool isLoadingAlbums,
  required ValueChanged<AssetPathEntity> onAlbumSelected,
  required VoidCallback onMoreAppsSelected,
  Offset offset = const Offset(-45, 15),
}) {
  late OverlayEntry overlay;

  overlay = OverlayEntry(
    builder: (_) {
      return AlbumsOverlay(
        link: link,
        albums: albums,
        isLoadingAlbums: isLoadingAlbums,
        onAlbumSelected: onAlbumSelected,
        onClose: () {
          if (overlay.mounted) {
            overlay.remove();
          }
        },
        offset: offset,
        onMoreAppsSelected: onMoreAppsSelected,
      );
    },
  );

  Overlay.of(context).insert(overlay);

  return overlay;
}

class AlbumsOverlay extends StatefulWidget {
  final LayerLink link;
  final List<AssetPathEntity> albums;
  final bool isLoadingAlbums;
  final ValueChanged<AssetPathEntity> onAlbumSelected;
  final VoidCallback onClose;
  final VoidCallback onMoreAppsSelected;
  final Offset offset;

  const AlbumsOverlay({
    super.key,
    required this.link,
    required this.albums,
    required this.isLoadingAlbums,
    required this.onAlbumSelected,
    required this.onClose,
    required this.onMoreAppsSelected,
    this.offset = const Offset(-45, 15),
  });

  @override
  State<AlbumsOverlay> createState() => _AlbumsOverlayState();
}

class _AlbumsOverlayState extends State<AlbumsOverlay> {
  final Map<String, Future<String>> _albumCountFutures = {};

  String getLocalizedAlbumName(BuildContext context, AssetPathEntity album) {
    final name = album.name.trim().toLowerCase();

    switch (name) {
      case 'camera':
      case 'камера':
        return S.of(context).camera;
      case 'screenshots':
      case 'screenshot':
      case 'снимки экрана':
        return 'Скриншоты';
      case 'movies':
      case 'movie':
      case 'videos':
      case 'video':
      case 'видео':
        return S.of(context).video;
      case 'download':
      case 'загрузки':
        return 'Загрузки';
      case 'favorites':
      case 'избранное':
        return S.of(context).favorites;
      case 'recents':
      case 'recent':
      case 'недавние':
        return S.of(context).recent;
      default:
        return album.name;
    }
  }

  List<AssetPathEntity> get _displayAlbums {
    final result = <AssetPathEntity>[];
    final usedIds = <String>{};

    void addAlbum(AssetPathEntity? album) {
      if (album != null && usedIds.add(album.id)) {
        result.add(album);
      }
    }

    AssetPathEntity? findAlbum(List<String> names) {
      for (final name in names) {
        for (final album in widget.albums) {
          if (album.name.trim().toLowerCase() == name) {
            return album;
          }
        }
      }

      return null;
    }

    addAlbum(widget.albums.where((album) => album.isAll).firstOrNull);
    addAlbum(findAlbum(['camera']));
    addAlbum(findAlbum(['screenshots', 'screenshot']));
    addAlbum(findAlbum(['movies', 'movie', 'videos', 'video']));
    addAlbum(findAlbum(['download', 'downloads']));

    for (final album in widget.albums) {
      addAlbum(album);
    }

    return result;
  }

  Future<String> getAlbumAssetCountLabel(AssetPathEntity album) async {
    const pageSize = 200;

    var page = 0;
    var imageCount = 0;
    var videoCount = 0;

    while (true) {
      final assets = await album.getAssetListPaged(page: page, size: pageSize);

      if (assets.isEmpty) break;

      for (final asset in assets) {
        switch (asset.type) {
          case AssetType.image:
            imageCount++;
            break;
          case AssetType.video:
            videoCount++;
            break;
          default:
            break;
        }
      }

      if (assets.length < pageSize) break;

      page++;
    }

    if (imageCount == 0 && videoCount == 0) {
      return '0 медиа';
    }

    if (imageCount == 0) {
      return '$videoCount видео';
    }

    if (videoCount == 0) {
      return '$imageCount фото';
    }

    return '$imageCount фото · $videoCount видео';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: widget.onClose, child: const SizedBox.expand())),
        CompositedTransformFollower(
          link: widget.link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomLeft,
          followerAnchor: Alignment.topLeft,
          offset: widget.offset,
          child: Material(
            color: ChatifyColors.transparent,
            child: Container(
              width: 200,
              constraints: const BoxConstraints(maxHeight: 380),
              decoration: BoxDecoration(
                color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(blurRadius: 12, spreadRadius: 1, offset: const Offset(0, 4), color: ChatifyColors.black.withAlpha(40))],
              ),
              child: _buildContent(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (widget.isLoadingAlbums) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3)),
      );
    }

    if (widget.albums.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text('Альбомы не найдены', style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w400)),
      );
    }

    final visibleAlbums = _displayAlbums;

    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 7),
        children: [
          ...visibleAlbums.map((album) => _buildAlbumOverlayTile(context, album)),
          _buildMoreAppsTile(context),
          _buildMoreAlbumsTile(context),
        ],
      ),
    );
  }

  Widget _buildAlbumOverlayTile(BuildContext context, AssetPathEntity album) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashColor: ChatifyColors.transparent,
        highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.3 * 255).toInt()) : ChatifyColors.steelGrey,
        onTap: () {
          widget.onAlbumSelected(album);
          widget.onClose();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              AlbumPreview(album: album),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(getLocalizedAlbumName(context, album), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    FutureBuilder<String>(
                      future: _albumCountFutures.putIfAbsent(album.id, () => getAlbumAssetCountLabel(album)),
                      builder: (context, snapshot) {
                        return Text(snapshot.data ?? 'Загрузка...', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 13, fontWeight: FontWeight.w400));
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoreAlbumsTile(BuildContext context) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: ChatifyColors.transparent,
        highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.3 * 255).toInt()) : ChatifyColors.steelGrey,
        onTap: () {
          widget.onClose();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.lightGrey, borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.photo_library_outlined, size: 20, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ещё',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoreAppsTile(BuildContext context) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: ChatifyColors.transparent,
        highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.3 * 255).toInt()) : ChatifyColors.steelGrey,
        onTap: () {
          widget.onMoreAppsSelected();
          widget.onClose();
        },
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 8, top: 7, bottom: 7),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: ChatifyColors.violet, borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: SvgPicture.asset(ChatifyVectors.downloads, width: 20, height: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ещё приложения',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_right, size: 20, color: ChatifyColors.darkGrey),
            ],
          ),
        ),
      ),
    );
  }
}
