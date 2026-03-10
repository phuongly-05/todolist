# TodoList — Mô tả hệ thống (Chi tiết)

Ứng dụng **TodoList** là một ứng dụng quản lý công việc nhỏ được viết bằng Flutter. Mục tiêu của dự án là làm ví dụ thực tế cho các khái niệm: quản lý trạng thái, lên lịch thông báo (local notifications), localization (đa ngôn ngữ), và cách mở rộng lưu trữ cục bộ hoặc đồng bộ lên backend.

## 1. Tổng quan chức năng

- Tạo, chỉnh sửa, xóa công việc (Task).
- Thêm thời gian nhắc/điểm hẹn cho từng công việc và lên lịch thông báo cục bộ.
- Đánh dấu hoàn thành/không hoàn thành.
- Lọc và sắp xếp công việc (Tất cả / Chưa xong / Quá hạn / Đã xong).
- Hỗ trợ giao diện đa ngôn ngữ (hiện có tiếng Việt và tiếng Anh) với khả năng thay đổi tại runtime.

## 2. Kiến trúc & thành phần chính

- **Presentation (UI):** các widget nằm trong `lib/widgets/`. `TodoItemWidget` chịu trách nhiệm render từng item, hiển thị deadline, nút hoàn thành, chỉnh sửa và xóa.
- **Domain / Model:** `lib/models/task.dart` chứa lớp `Task` (id, title, description, deadline, isCompleted, notifId,...). Đây là điểm mở rộng để thêm trường metadata hoặc đồng bộ.
- **Services:**
  - `NotificationService` (định nghĩa trong `lib/main.dart` hiện tại) quản lý khởi tạo và lên lịch thông báo thông qua `flutter_local_notifications`.
  - Các service lưu trữ (có thể thêm): LocalStorage (SharedPreferences), Hive, hoặc SQFlite.
- **State management:** hiện sử dụng `setState` và StatefulWidgets cho ví dụ đơn giản. Để mở rộng cho app lớn hơn, đề xuất chuyển sang `Provider`/`Riverpod`/`Bloc`.

## 3. Luồng dữ liệu (Data Flow)

1. Người dùng nhập dữ liệu trong form (tiêu đề, mô tả, deadline).
2. Ứng dụng tạo một `Task` mới và thêm vào danh sách local trong memory.
3. Nếu có `deadline`, `NotificationService` sẽ lên lịch thông báo cục bộ với một `notifId` liên quan đến `Task`.
4. Khi người dùng đánh dấu hoàn thành hoặc xóa task, ứng dụng huỷ thông báo tương ứng.
5. (Tuỳ cấu hình) Lưu trạng thái vào lưu trữ cục bộ để phục hồi khi khởi động lại.

## 4. Mô hình dữ liệu (Task)

Ví dụ các trường cơ bản trong `Task`:

- `id` (String): khoá xác định duy nhất (ví dụ timestamp hoặc UUID).
- `title` (String): tiêu đề công việc.
- `description` (String): mô tả chi tiết.
- `deadline` (DateTime?): thời điểm nhắc (nullable).
- `isCompleted` (bool): trạng thái hoàn thành.
- `notifId` (int): id dùng để lên lịch/hủy thông báo.

Bạn có thể mở rộng thêm `priority`, `tags`, `repeat`, hoặc `createdAt/updatedAt` tuỳ nhu cầu.

## 5. Localization (Đa ngôn ngữ)

- Dự án đã thêm `flutter_localizations` và một `AppLocalizations` đơn giản ở `lib/l10n/`.
- Hỗ trợ hiện tại: `en` và `vi`. Người dùng có thể chuyển ngôn ngữ tại runtime từ menu ngôn ngữ trên AppBar.

Hướng dẫn thêm ngôn ngữ mới:

1. Thêm các chuỗi mới vào `lib/l10n/app_localizations.dart` (hoặc chuyển sang `arb` + `flutter gen-l10n`).
2. Thêm locale vào `supportedLocales` trong `MaterialApp`.

## 6. Theme color (Tùy chỉnh giao diện)

- Ứng dụng hỗ trợ thay đổi màu chủ đạo (theme seed color) tại runtime. Người dùng có thể mở menu màu trên AppBar và chọn một màu (ví dụ: Blue, Green, Red, Purple, Orange, Teal). Sau khi chọn, toàn bộ color scheme của ứng dụng sẽ cập nhật theo màu mới nhờ `ThemeData(colorSchemeSeed: ...)`.
- Vị trí mã nguồn: chức năng đổi màu được xử lý trong `lib/main.dart`:
  - `MyApp` giữ state cho `Color _seedColor` và truyền callback `onThemeChange` xuống `TodoListPage`.
  - `TodoListPage` hiển thị `PopupMenuButton` (palette) trên AppBar để người dùng chọn màu.
- Gợi ý lưu lựa chọn: hiện demo lưu color chỉ trong memory; để nhớ theme sau khởi động lại, bạn có thể lưu `seedColor.value` (int) vào `SharedPreferences` và load lại khi khởi tạo `MyApp`.
- Mở rộng: thêm lựa chọn tùy chỉnh màu (color picker), lưu profile người dùng, hoặc hỗ trợ theme tối/sáng riêng biệt.

## 6. Thông báo (Notifications)

- Dùng `flutter_local_notifications` và `timezone` để lên lịch thông báo theo múi giờ thiết bị.
- Khi tạo task có `deadline`, ứng dụng gọi `NotificationService.scheduleNotification(...)`.
- Khi xóa task hoặc đánh dấu hoàn thành, ứng dụng gọi `NotificationService.cancelNotification(notifId)`.

Lưu ý khi chạy trên web: thông báo cục bộ không hoạt động giống nền tảng di động; chức năng chính của notification hướng tới Android/iOS/desktop.

## 7. Lưu trữ (Persistence) — Tùy chọn

- Không có persistence mặc định trong phiên bản demo (dữ liệu chỉ lưu trong memory). Đề xuất:
  - **Hive**: dễ dùng, hiệu năng tốt cho mobile.
  - **Sqflite**: nếu cần truy vấn SQL mạnh mẽ.
  - **SharedPreferences**: cho dữ liệu nhẹ, không phức tạp.

## 8. Chạy & Build

- Cài Flutter: https://docs.flutter.dev
- Cài dependencies và chạy debug:

```bash
flutter pub get
flutter run -d edge     # chạy trên Microsoft Edge (Web)
flutter run -d chrome   # chạy trên Chrome
flutter run -d windows  # chạy trên Windows desktop
```

- Build release (web):

```bash
flutter build web
```

## 9. Test & Debug

- Unit/widget tests: đặt mã test trong thư mục `test/` và chạy `flutter test`.
- Debug: dùng DevTools hoặc debug console trong IDE.

## 10. Triển khai & Mở rộng

- Đồng bộ hóa lên server: tạo REST API hoặc dùng Firebase để lưu trữ người dùng và task.
- Thêm authentication để hỗ trợ nhiều người dùng.

## 11. Cấu trúc thư mục (chi tiết hơn)

- `lib/main.dart` — điểm khởi chạy, khởi tạo notification và UI chính.
- `lib/models/task.dart` — mô hình dữ liệu.
- `lib/widgets/` — chứa widget tái sử dụng như `todo_item_widget.dart`.
- `lib/l10n/` — mã localization hiện tại.

## 12. Hướng dẫn đóng góp

- Fork repository, tạo branch mới, thực hiện thay đổi và gửi pull request.
- Mô tả rõ tính năng, cách test và ảnh chụp màn hình (nếu liên quan).

---

Nếu bạn muốn, tôi có thể:

- (A) Chuyển `AppLocalizations` sang `arb` + `flutter gen-l10n` để dùng workflow i18n chuẩn.
- (B) Thêm persistence bằng Hive và ví dụ migration đơn giản.
- (C) Viết tests cho `NotificationService` và widget chính.

Cho tôi biết bạn muốn tiếp theo phương án nào để tôi triển khai.
