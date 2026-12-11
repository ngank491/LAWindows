# Nhật ký thay đổi

## 2.4.0

- **Mới – tab Máy in & mạng LAN:** kiểm tra và sửa lỗi chia sẻ máy in qua mạng: Print Spooler, mạng Private, tường lửa Chia sẻ máy in, dịch vụ Server/Workstation, RPC (named pipe ↔ TCP trên Windows 11 22H2+), Point and Print, ký SMB / đăng nhập khách (Windows 11 24H2), máy in mặc định tự đổi.
- **Chọn theo mã lỗi:** 0x0000011b, 0x00000709, 0x00000bc4, 0x00000bcb, 0x0000007c, 0x000003e3, 0x00000040, 0x00000002, 0x00000057, 0x00000006, 0x80070035, 0x80004005, 3227320323. LAWindows chọn sẵn cách sửa trên máy này và ghi rõ việc cần làm trên máy kia.
- **Kết nối máy in chia sẻ** theo tên máy hoặc IP: kiểm tra cổng 445/135, liệt kê máy in chia sẻ, thêm máy in; nếu Windows báo lỗi thì tự chọn cách sửa tương ứng.
- Mục nào hạ bảo mật đều có cảnh báo ⚠, không được chọn sẵn, và **hoàn tác** được về đúng giá trị cũ.

## 2.3.1

- **Sửa:** tự cập nhật LAWindows báo lỗi "The process cannot access the file ...LAWindows.ico because it is being used by another process". Biểu tượng chuyển vào thư mục `data` và được đọc vào bộ nhớ, không còn giữ file. File phụ đang bị khóa không còn làm hỏng cả lần cập nhật; `version.txt` được chép sau cùng.

## 2.3.0

- **Mới – Tổng quan:** chấm điểm máy 0–100 kèm gợi ý từng hạng mục và nút **Tối ưu 1 chạm** (dọn rác chọn sẵn, xóa cache DNS, thu gọn RAM).
- **Mới – Tiến trình:** xem chương trình ngốn RAM/CPU, chương trình bị treo, đóng nhanh, giải phóng RAM.
- **Mới – Dịch vụ & nguồn:** tắt/khôi phục dịch vụ ít dùng theo gợi ý, đổi chế độ nguồn, Hiệu suất tối đa, tạm dừng Windows Update 1–5 tuần.
- **Mới – Sửa lỗi nhanh:** 9 nút sửa lỗi hay gặp (Windows Update kẹt, mất mạng, PrintScreen, Store, máy in, biểu tượng, âm thanh, giờ, tìm kiếm).
- **Mới – Dọn phiên bản cũ của ứng dụng:** CapCut, Zalo, Discord, Slack… giữ lại cả thư mục bản cũ sau mỗi lần cập nhật (thường vài GB); LAWindows chỉ giữ bản mới nhất.
- **Mới – Dọn Zalo, CapCut** (bộ nhớ đệm, gói cập nhật, ảnh/video Zalo cũ hơn 60 ngày) và cache pnpm, Gradle, Cargo, Go, uv, model AI Hugging Face.
- **Mới – Dự án lập trình cũ** (tab File trùng & lớn): tìm `node_modules`, `target`, `.venv`, `bin/obj`… của dự án lâu không sửa.
- **Sửa:** cài phần mềm báo lỗi "Key cannot be null" (vd ShareX).
- **Sửa:** sau khi áp dụng "Không cho ứng dụng chạy ngầm", phím PrintScreen không mở Snipping Tool. Máy đã áp dụng được tự sửa ở lần mở LAWindows bằng quyền Administrator, hoặc bấm thẻ **Phím PrintScreen** ở tab Sửa lỗi nhanh.
- **An toàn hơn:** xóa file qua handle và kiểm tra lại đường dẫn thật (chống lừa bằng junction); chỉ quét phần sót khi ứng dụng đã thật sự gỡ xong; driver của thiết bị đang rút ra (USB LAN, cáp COM…) không bị coi là bản cũ; ổ không rõ loại không bị coi là HDD; tìm file trùng không tự chọn DLL/EXE hay file trong thư mục hệ thống; đóng chương trình kiểm tra lại tiến trình trước khi đóng; thư mục rỗng vừa tạo trong Temp được giữ lại.
- **Sửa lỗi nhỏ:** gõ `[` trong ô tìm kiếm báo lỗi; hoàn tác "Tắt ngủ đông" luôn bật lại ngủ đông; áp dụng chế độ nguồn nhiều lần tạo nhiều bản sao; cập nhật LAWindows giờ thay file theo kiểu chép tạm rồi đổi tên.

## 2.2.0

- **Logo mới** của LAWindows trên cửa sổ, thanh tác vụ, file exe và lối tắt Start Menu.
- **Tab Giới thiệu:** phiên bản, kiểm tra bản mới, mã nguồn trên GitHub và thông tin liên hệ Linh Anh Digital.
- Dòng "Phát triển bởi Linh Anh Digital" ở thanh trạng thái; thông tin công ty và bản quyền trong thuộc tính file exe.
- Mã nguồn phát hành theo giấy phép MIT.

## 2.1.0

- **Đổi tên thành LAWindows** (trước đây là TidyWin): file chạy là `LAWindows.exe`, cài vào `C:\Program Files\LAWindows`, lối tắt Start Menu tên **LAWindows**.
- Lần đầu mở, LAWindows tự chép sao lưu, nhật ký và cài đặt của TidyWin, chuyển lịch dọn rác tự động sang tên mới, rồi xóa lối tắt và thư mục cài của TidyWin.
- Biểu tượng mới.

## 2.0.0

- **Nhanh hơn nhiều trên máy yếu:** phần duyệt, tính dung lượng, dọn rác và tìm file trùng viết lại bằng C# chạy nền (nhanh hơn 5–10 lần, máy không bị đơ khi quét). Ở SSD tính dung lượng song song.
- **Mở nhanh hơn:** mỗi tab chỉ đọc dữ liệu khi được mở lần đầu. Thanh tab chuyển sang cột bên trái, cửa sổ tự co theo màn hình nhỏ.
- **Mới – Cập nhật phần mềm:** xem phần mềm có bản mới và cập nhật hàng loạt bằng winget.
- **Mới – Driver cũ:** tìm và xóa các bản driver cũ trong DriverStore (giữ bản mới nhất và bản đang dùng).
- **Mới – Lối tắt & mục hỏng:** lối tắt hỏng, thư mục Start Menu rỗng, App Paths hỏng, mục gỡ cài đặt hỏng.
- **Mới – Thông tin máy:** CPU, RAM, ổ đĩa SSD/HDD và sức khỏe, dung lượng trống, độ chai pin, gợi ý nâng cấp.
- **Mới – Tinh chỉnh cho máy yếu:** tắt hiệu ứng trong suốt, không cho ứng dụng Store chạy nền, không chia sẻ bản cập nhật qua mạng; nút "Chọn gợi ý cho máy yếu".
- **Mới – LAWindows.exe:** một file duy nhất, tự cài vào Program Files và tạo lối tắt Start Menu.
- **Mới – Tự cập nhật** từ GitHub Releases (kiểm tra SHA-256 trước khi thay file).

## 1.1.0

- File trùng & file lớn, cài phần mềm hàng loạt, lên lịch dọn tự động, xuất/nhập cấu hình cho nhiều máy.

## 1.0.0

- Bản đầu tiên: dọn rác, gỡ ứng dụng sạch, khởi động, tối ưu, dung lượng, bảo trì.
