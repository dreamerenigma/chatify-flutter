import 'package:material_ui/material_ui.dart';
import '../../../../utils/platforms/platform_utils.dart';
import '../../../bot/models/support_model.dart';
import '../../../bot/widgets/cards/support_card.dart';

class SupportList extends StatelessWidget {
  final SupportAppModel? selectedSupport;
  final bool isSelectionMode;
  final List<SupportAppModel> supports;
  final Set<String> selectedSupportIds;
  final Function(SupportAppModel) onSupportSelected;

  const SupportList({
    super.key,
    this.selectedSupport,
    required this.supports,
    required this.onSupportSelected,
    this.isSelectionMode = false,
    this.selectedSupportIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    if (supports.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: isWindows ? 6 : 0),
      child: ListView.builder(
        itemCount: supports.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          final support = supports[index];
          final isSelected = selectedSupportIds.contains(support.id);

          return SupportCard(
            support: support,
            isSelected: isSelected,
            onSupportSelected: (_) => onSupportSelected(support),
          );
        },
      ),
    );
  }
}
