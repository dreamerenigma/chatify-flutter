import 'package:material_ui/material_ui.dart';
import '../../../bot/models/info_app_model.dart';
import '../../../bot/models/support_model.dart';
import '../../../bot/widgets/cards/info_app_card.dart';

class InfosAppList extends StatelessWidget {
  final List<InfoAppModel> infosApp;
  final SupportAppModel support;
  final Set<String> selectedInfoAppIds;
  final bool isSelectionMode;
  final Function(InfoAppModel) onInfoAppSelected;
  final InfoAppModel? selectedInfoApp;
  final ValueChanged<int>? onNavigateToTab;

  const InfosAppList({
    super.key,
    required this.infosApp,
    required this.support,
    required this.onInfoAppSelected,
    this.selectedInfoApp,
    this.isSelectionMode = false,
    this.selectedInfoAppIds = const {},
    this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    if (infosApp.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: infosApp.length,
      padding: EdgeInsets.zero,
      separatorBuilder: (context, index) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final infoApp = infosApp[index];
        final isSelected = selectedInfoAppIds.contains(infoApp.id);

        return InfoAppCard(
          infoApp: infoApp,
          isSelected: isSelected,
          onInfoAppSelected: (_) => onInfoAppSelected(infoApp),
          support: support,
          onNavigateToTab: onNavigateToTab,
        );
      },
    );
  }
}
