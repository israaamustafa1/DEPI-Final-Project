
import 'package:depi_final_project/features/quests/cubit/quest_cubit.dart';
import 'package:depi_final_project/features/quests/cubit/quest_state.dart';
import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:depi_final_project/features/quests/presentation/widgets/difficulty_card.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:depi_final_project/features/auth/widgets/custom_text_form_field.dart';
import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

class CreateQuestScreen extends StatefulWidget {
  const CreateQuestScreen({super.key, this.quest});

  final QuestModel? quest;

  @override
  State<CreateQuestScreen> createState() => _CreateQuestScreenState();
}

class _CreateQuestScreenState extends State<CreateQuestScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  final _hoursController = TextEditingController();
  final _minutesController = TextEditingController();

  DateTime? _date;
  TimeOfDay? _time;

  QuestDifficulty _difficulty = QuestDifficulty.medium;

  bool get _isEdit => widget.quest != null;

  bool get _isCompleted =>
      widget.quest?.status == QuestStatus.completed;

  @override
  void initState() {
    super.initState();

    final q = widget.quest;

    if (q != null) {
      _titleController.text = q.title;
      _descController.text = q.description;

      _difficulty = q.difficulty;

      _date = DateTime(
        q.dueDate.year,
        q.dueDate.month,
        q.dueDate.day,
      );

      _time = TimeOfDay.fromDateTime(q.dueDate);

      _dateController.text = _fmtDate(_date!);
      _timeController.text = _fmtTime(_time!);

      // Load the saved quest duration.
      _hoursController.text =
          (q.durationMinutes ~/ 60).toString();

      _minutesController.text =
          (q.durationMinutes % 60).toString();
    } else {
      _hoursController.text = '0';
      _minutesController.text = '25';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) =>
      DateFormat('MM/dd/yyyy').format(d);

  String _fmtTime(TimeOfDay t) =>
      DateFormat('hh:mm a').format(
        DateTime(2000, 1, 1, t.hour, t.minute),
      );

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  int get _durationMinutes {
    final hours = int.tryParse(_hoursController.text.trim()) ?? 0;
    final minutes = int.tryParse(_minutesController.text.trim()) ?? 0;

    return (hours * 60) + minutes;
  }

  Future<void> _pickDate() async {
    final initialDate = (_date != null && _date!.isBefore(_today))
        ? _today
        : (_date ?? _today);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: _isCompleted &&
              _date != null &&
              _date!.isBefore(_today)
          ? DateTime(2000)
          : _today,
      lastDate: DateTime(_today.year + 5),
    );

    if (picked != null) {
      setState(() {
        _date = picked;
        _dateController.text = _fmtDate(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        _time = picked;
        _timeController.text = _fmtTime(picked);
      });
    }
  }

  String? _validateDate(String? _) {
    if (_date == null) {
      return 'Please pick a due date.';
    }

    if (!_isCompleted && _date!.isBefore(_today)) {
      return 'Due date cannot be in the past.';
    }

    return null;
  }

  String? _validateTime(String? _) {
    if (_time == null) {
      return 'Please pick a time.';
    }

    if (_date != null && !_isCompleted) {
      final due = DateTime(
        _date!.year,
        _date!.month,
        _date!.day,
        _time!.hour,
        _time!.minute,
      );

      if (due.isBefore(DateTime.now())) {
        return 'Time cannot be in the past.';
      }
    }

    return null;
  }

  String? _validateHours(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }

    final hours = int.tryParse(value.trim());

    if (hours == null || hours < 0) {
      return 'Invalid';
    }

    return null;
  }

  String? _validateMinutes(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }

    final minutes = int.tryParse(value.trim());

    if (minutes == null || minutes < 0 || minutes > 59) {
      return 'Use 0–59';
    }

    final hours = int.tryParse(_hoursController.text.trim()) ?? 0;

    if (hours == 0 && minutes == 0) {
      return 'Duration must be greater than 0.';
    }

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final due = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );

    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final durationMinutes = _durationMinutes;

    final cubit = context.read<QuestCubit>();

    if (_isEdit) {
      final originalQuest = widget.quest!;

      cubit.updateQuest(
        originalQuest.copyWith(
          title: title,
          description: desc,
          difficulty: _isCompleted
              ? originalQuest.difficulty
              : _difficulty,
          xp: _isCompleted
              ? originalQuest.xp
              : _difficulty.xp,
          dueDate: due,
          durationMinutes: durationMinutes,
        ),
      );
    } else {
      cubit.createQuest(
        title: title,
        description: desc,
        difficulty: _difficulty,
        dueDate: due,
        durationMinutes: durationMinutes,
      );
    }
  }

  Widget _pickerField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required VoidCallback onTap,
    required FormFieldValidator<String> validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          validator: validator,
          cursorColor: AppColors.tertiaryColor,
          style: const TextStyle(
            color: AppColors.whiteColor,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.outlineColor,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            suffixIcon: Icon(
              icon,
              size: 18,
              color: AppColors.outlineColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _durationField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.offWhite,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            validator: validator,
            cursorColor: AppColors.tertiaryColor,
            style: const TextStyle(
              color: AppColors.whiteColor,
              fontSize: 16,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: AppColors.outlineColor,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<QuestCubit, QuestState>(
      listener: (context, state) {
        if (state is QuestActionSuccess &&
            (state.action == QuestAction.create ||
                state.action == QuestAction.update)) {
          Navigator.pop(context);
        } else if (state is QuestActionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceContainerColor,
              ),
              icon: const Icon(Icons.arrow_back, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          titleSpacing: 12,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEdit ? 'Edit Quest' : 'Create New Quest',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _isEdit
                    ? 'Update your quest details.'
                    : 'Turn your goals into achievements.',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.outlineColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerColor
                        .withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.outlineColor
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      CustomTextFormField(
                        label: 'Quest Title',
                        hintText:
                            'e.g. Complete Chapter 5 Physics Review',
                        controller: _titleController,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Quest title is required.'
                                : null,
                      ),

                      const Gap(16),

                      CustomTextFormField(
                        label: 'Description',
                        hintText: 'Add a few details (optional)',
                        controller: _descController,
                        maxLines: 4,
                        keyboardType: TextInputType.multiline,
                      ),

                      const Gap(16),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _pickerField(
                              label: 'Due Date',
                              hint: 'MM/DD/YYYY',
                              icon: Icons.calendar_today_outlined,
                              controller: _dateController,
                              onTap: _pickDate,
                              validator: _validateDate,
                            ),
                          ),
                          const Gap(12),
                          Expanded(
                            child: _pickerField(
                              label: 'Time',
                              hint: '06:00 PM',
                              icon: Icons.access_time,
                              controller: _timeController,
                              onTap: _pickTime,
                              validator: _validateTime,
                            ),
                          ),
                        ],
                      ),

                      const Gap(20),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 8),
                          child: Text(
                            'Quest Duration',
                            style: TextStyle(
                              color: AppColors.offWhite,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _durationField(
                            label: 'Hours',
                            hint: 'e.g. 1',
                            controller: _hoursController,
                            validator: _validateHours,
                          ),
                          const Gap(12),
                          _durationField(
                            label: 'Minutes',
                            hint: 'e.g. 10',
                            controller: _minutesController,
                            validator: _validateMinutes,
                          ),
                        ],
                      ),

                      const Gap(8),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text(
                            'Enter how long you expect the quest to take.',
                            style: TextStyle(
                              color: AppColors.outlineColor,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Gap(24),

                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'Difficulty',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                if (_isCompleted)
                  const Padding(
                    padding: EdgeInsets.only(
                      bottom: 12,
                      left: 4,
                    ),
                    child: Text(
                      'Difficulty cannot be changed after completing a quest.',
                      style: TextStyle(
                        color: AppColors.outlineColor,
                        fontSize: 12,
                      ),
                    ),
                  ),

                IgnorePointer(
                  ignoring: _isCompleted,
                  child: Opacity(
                    opacity: _isCompleted ? 0.5 : 1,
                    child: Column(
                      children: QuestDifficulty.values.map((d) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DifficultyCard(
                            difficulty: d,
                            selected: d == _difficulty,
                            onTap: () {
                              setState(() {
                                _difficulty = d;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: BlocBuilder<QuestCubit, QuestState>(
              buildWhen: (_, s) =>
                  s is QuestActionLoading ||
                  s is QuestActionError ||
                  s is QuestActionSuccess,
              builder: (context, state) {
                final loading = state is QuestActionLoading;

                return IgnorePointer(
                  ignoring: loading,
                  child: Opacity(
                    opacity: loading ? 0.6 : 1,
                    child: MainButtons(
                      text: loading
                          ? 'Saving...'
                          : (_isEdit
                              ? 'Save Changes'
                              : 'Create Quest'),
                      onPressed: _submit,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
