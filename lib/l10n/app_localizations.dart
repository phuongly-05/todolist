import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Todo List Notification',
      'appBarTitle': 'Todo Notification',
      'sort_default': 'Default sort',
      'sort_time': 'Sorting by time',
      'remaining': 'Remaining: {count} tasks',
      'all': 'All',
      'active': 'Active',
      'overdue': 'Overdue',
      'completed': 'Completed',
      'empty_tasks': 'Add tasks to receive notifications!',
      'no_tasks_filter': 'No tasks match the filter',
      'add_task': 'Add Task',
      'edit_task': 'Edit Task',
      'title': 'Title',
      'description': 'Description',
      'pick_reminder': 'Pick reminder time',
      'cancel': 'Cancel',
      'save': 'Save',
      'edit': 'Edit',
      'close': 'Close',
      'confirm_delete': 'Confirm delete',
      'confirm_delete_content': 'Are you sure you want to delete?',
      'delete': 'Delete',
      'fab_label': 'Set Reminder',
      'language': 'Language',
      'lang_en': 'English',
      'lang_vi': 'Tiếng Việt',
    },
    'vi': {
      'appTitle': 'Todo List Notification',
      'appBarTitle': 'Todo Notification',
      'sort_default': 'Sắp xếp mặc định',
      'sort_time': 'Đang sắp xếp theo thời gian',
      'remaining': 'Còn lại: {count} việc',
      'all': 'Tất cả',
      'active': 'Chưa xong',
      'overdue': 'Quá hạn',
      'completed': 'Đã xong',
      'empty_tasks': 'Thêm công việc để nhận thông báo!',
      'no_tasks_filter': 'Không có công việc phù hợp với bộ lọc',
      'add_task': 'Thêm công việc',
      'edit_task': 'Chỉnh sửa công việc',
      'title': 'Tiêu đề',
      'description': 'Mô tả',
      'pick_reminder': 'Chọn giờ nhắc',
      'cancel': 'Hủy',
      'save': 'Lưu',
      'edit': 'Chỉnh sửa',
      'close': 'Đóng',
      'confirm_delete': 'Xác nhận xóa',
      'confirm_delete_content': 'Bạn có chắc chắn muốn xóa?',
      'delete': 'Xóa',
      'fab_label': 'Hẹn giờ',
      'language': 'Ngôn ngữ',
      'lang_en': 'English',
      'lang_vi': 'Tiếng Việt',
    },
  };

  String _t(String key) {
    final map =
        _localizedValues[locale.languageCode] ?? _localizedValues['en']!;
    return map[key] ?? key;
  }

  String get appTitle => _t('appTitle');
  String get appBarTitle => _t('appBarTitle');
  String get sortDefault => _t('sort_default');
  String get sortTime => _t('sort_time');
  String remaining(int count) =>
      _t('remaining').replaceAll('{count}', count.toString());
  String get all => _t('all');
  String get active => _t('active');
  String get overdue => _t('overdue');
  String get completed => _t('completed');
  String get emptyTasks => _t('empty_tasks');
  String get noTasksFilter => _t('no_tasks_filter');
  String get addTask => _t('add_task');
  String get editTask => _t('edit_task');
  String get titleLabel => _t('title');
  String get descLabel => _t('description');
  String get pickReminder => _t('pick_reminder');
  String get cancel => _t('cancel');
  String get save => _t('save');
  String get edit => _t('edit');
  String get close => _t('close');
  String get confirmDelete => _t('confirm_delete');
  String get confirmDeleteContent => _t('confirm_delete_content');
  String get delete => _t('delete');
  String get fabLabel => _t('fab_label');
  String get language => _t('language');
  String get langEn => _t('lang_en');
  String get langVi => _t('lang_vi');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'vi'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
