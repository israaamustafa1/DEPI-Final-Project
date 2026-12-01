import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final QuestStatus status;

  Color get _color {
    switch (status) {
      case QuestStatus.pending:
        return AppColors.outlineColor;
      case QuestStatus.inProgress:
        return AppColors.warningColor;
      case QuestStatus.completed:
        return AppColors.successColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      status.label,
      style: TextStyle(
        color: _color,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
