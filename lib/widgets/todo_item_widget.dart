import 'package:flutter/material.dart';
import '../models/task.dart';

typedef TaskCallback = void Function();

class TodoItemWidget extends StatelessWidget {
  final Task task;
  final TaskCallback onToggle;
  final TaskCallback onEdit;
  final TaskCallback onDelete;
  final bool showCheckbox;

  const TodoItemWidget({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.showCheckbox = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isOverdue = task.isOverdue;

    final background = task.isCompleted
        ? colorScheme.secondaryContainer.withOpacity(0.18)
        : (isOverdue
              ? colorScheme.errorContainer.withOpacity(0.14)
              : colorScheme.surfaceVariant);

    return Card(
      color: background,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: task.isCompleted ? 0 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: showCheckbox
            ? Checkbox(
                value: task.isCompleted,
                onChanged: (_) => onToggle(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                fillColor: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.selected))
                    return colorScheme.primary;
                  return colorScheme.onSurface.withOpacity(0.12);
                }),
              )
            : Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: colorScheme.error,
                ),
              ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted
                ? colorScheme.onSurface.withOpacity(0.5)
                : colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: task.deadline != null
            ? Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 14,
                    color: isOverdue && !task.isCompleted
                        ? colorScheme.error
                        : colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      "${task.deadline!.hour}:${task.deadline!.minute.toString().padLeft(2, '0')} - ${task.deadline!.day}/${task.deadline!.month}/${task.deadline!.year} ${isOverdue && !task.isCompleted ? '(Quá hạn)' : ''}",
                      style: TextStyle(
                        color: isOverdue && !task.isCompleted
                            ? colorScheme.error
                            : colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: colorScheme.primary),
              onPressed: onEdit,
              tooltip: 'Chỉnh sửa',
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              onPressed: onDelete,
              tooltip: 'Xóa',
            ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }
}
