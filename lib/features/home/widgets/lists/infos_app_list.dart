import 'package:material_ui/material_ui.dart';
import '../../../bot/models/info_app_model.dart';
import '../../../bot/models/support_model.dart';
import '../../../bot/widgets/cards/info_app_card.dart';

class InfosAppList extends StatefulWidget {
  final List<InfoAppModel> infosApp;
  final SupportAppModel support;
  final Function(InfoAppModel) onInfoAppSelected;
  final InfoAppModel? selectedInfoApp;

  const InfosAppList({
    super.key,
    required this.infosApp,
    required this.support,
    required this.onInfoAppSelected,
    this.selectedInfoApp,
  });

  @override
  State<InfosAppList> createState() => _InfosAppListState();
}

class _InfosAppListState extends State<InfosAppList> {
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.infosApp.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.infosApp.length,
      separatorBuilder: (context, index) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final infoApp = widget.infosApp[index];

        final isSelected = widget.selectedInfoApp?.id == infoApp.id;

        return InfoAppCard(
          infoApp: infoApp,
          onInfoAppSelected: (_) {
            widget.onInfoAppSelected(infoApp);
          },
          isSelected: isSelected,
          support: widget.support,
        );
      },
    );
  }
}
