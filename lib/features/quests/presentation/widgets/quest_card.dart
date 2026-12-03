import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/features/quests/presentation/widgets/xp_badge.dart';
import 'package:depi_final_project/features/quests/utils/quest_formatters.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class QuestCard extends StatelessWidget {
  const QuestCard({super.key, required this.quest, required this.onTap});

  final QuestModel quest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = quest.isCompleted;
    final accent = done ? AppColors.tertiaryColor : AppColors.secondaryColor;
    final overdue = !done && quest.dueDate.isBefore(DateTime.now());

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: done ? 0.7 : 1,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerColor.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.outlineColor.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    done ? Icons.check_circle : Icons.flag_outlined,
                    color: accent,
                    size: 22,
                  ),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      quest.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: done
                            ? AppColors.outlineColor
                            : AppColors.whiteColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.outlineColor,
                      ),
                    ),
                  ),
                  const Gap(8),
                  XpBadge(xp: quest.xp, color: accent),
                ],
              ),
              if (quest.description.isNotEmpty && !done) ...[
                const Gap(8),
                Text(
                  quest.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 13,
                  ),
                ),
              ],
              const Gap(12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  QuestFormatters.dueLabel(quest),
                  style: TextStyle(
                    color: overdue
                        ? AppColors.errorColor
                        : AppColors.outlineColor,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
