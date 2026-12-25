# Chính sách quyền riêng tư · Privacy policy

*Cập nhật / Last updated: 25/12/2026*

## Tiếng Việt

LAWindows do **Linh Anh Digital** phát triển. Phần mềm chạy trên máy của bạn, không có tài khoản và không có quảng cáo.

### Thống kê ẩn danh (bạn chọn bật hoặc tắt)

Lần đầu mở, LAWindows hỏi bạn có cho gửi thống kê không; chọn **No** thì không gửi gì. Máy đã gửi thống kê từ trước bản 3.1.0 giữ nguyên lựa chọn đang có. Đổi lại lúc nào cũng được ở **Giới thiệu › Gửi thống kê ẩn danh**.

Khi bật, mỗi ngày tối đa một lần LAWindows gửi tới máy chủ của chúng tôi (`dns.manhdungfd.com`):

- mã máy ngẫu nhiên, tạo lần đầu, không lấy từ phần cứng;
- phiên bản LAWindows;
- phiên bản, số bản dựng, loại (Home, Pro…) và 32/64-bit của Windows;
- dung lượng RAM, số luồng CPU, ngôn ngữ.

Không gửi tên máy, tên người dùng, danh sách phần mềm, file hay key bản quyền. Dữ liệu chỉ dùng để đếm số máy và biết nên hỗ trợ cấu hình nào; không bán, không chia sẻ cho bên khác.

**Địa chỉ IP:** không lưu trong cơ sở dữ liệu thống kê. Từ 25/12/2026, máy chủ web cũng không ghi nhật ký truy cập cho đường nhận thống kê; các dòng ghi trước ngày này sẽ mất dần khi nhật ký xoay vòng. IP chỉ có thể xuất hiện trong nhật ký lỗi khi máy chủ gặp sự cố.

### Các kết nối khác

LAWindows kết nối tới các dịch vụ sau để làm việc của nó. Các dịch vụ này thấy IP của bạn như khi mở trang web, và áp dụng chính sách riêng của họ:

- **GitHub:** kiểm tra và tải bản cập nhật LAWindows (tắt kiểm tra tự động được ở Giới thiệu); đọc danh mục winget và tải công cụ winget.
- **Microsoft:** tải thành phần Windows, cập nhật driver, kiểm tra kết nối Internet, kích hoạt Windows và Office khi bạn yêu cầu.
- **Trang của hãng phần mềm:** tải bộ cài khi bạn chọn cài hoặc cập nhật phần mềm.
- **Cloudflare (1.1.1.1):** một lệnh ping khi kiểm tra mạng.
- **Trình duyệt của bạn:** mở trang driver của hãng máy (địa chỉ có thể chứa số serial hoặc mẫu máy) hoặc tìm mã phần cứng, chỉ khi bạn bấm nút.

### Dữ liệu trên máy bạn

Cài đặt, nhật ký và bản sao lưu nằm ở `%LOCALAPPDATA%\LAWindows` và không tự gửi đi đâu. Gỡ LAWindows vẫn giữ thư mục này để bạn còn khôi phục được; muốn xóa hết thì xóa thư mục đó.

### Xóa dữ liệu và liên hệ

Muốn xóa dữ liệu thống kê của máy bạn hoặc có câu hỏi, liên hệ qua [linhanhdigital.com](https://linhanhdigital.com) hoặc [GitHub Issues](https://github.com/ngank491/LAWindows/issues). Để xóa, cần mã máy: mục `installId` trong file cài đặt ở thư mục trên. GitHub Issues là nơi công khai, đừng đăng thông tin riêng ở đó.

## English

LAWindows is developed by **Linh Anh Digital**. It runs on your PC, has no accounts and shows no ads.

### Anonymous statistics (your choice)

On first launch LAWindows asks whether it may send statistics. If you choose **No**, nothing is sent. PCs that already sent statistics before version 3.1.0 keep their current setting. Change it at any time under **About › Send anonymous statistics**.

When this is on, LAWindows sends the following to our server (`dns.manhdungfd.com`) at most once a day:

- a random PC ID created on first run, not derived from hardware;
- the LAWindows version;
- the Windows version, build, edition and 32/64-bit type;
- RAM size, number of CPU threads and language.

No PC name, user name, software list, files or license keys are sent. The data is only used to count PCs and decide which configurations to support. It is not sold or shared.

**IP addresses:** not stored in the statistics database. Since 25 December 2026 the web server also keeps no access log for the statistics address; entries written before that date disappear as the log is rotated. An IP address can only appear in an error log if the server has a fault.

### Other connections

LAWindows connects to the services below to do its job. They see your IP address, as any website does, and their own policies apply:

- **GitHub:** checking for and downloading LAWindows updates (automatic checks can be turned off under About); reading the winget catalog and downloading winget tools.
- **Microsoft:** downloading Windows components, updating drivers, checking the Internet connection, and activating Windows or Office when you ask for it.
- **Software vendors' sites:** downloading installers when you choose to install or update software.
- **Cloudflare (1.1.1.1):** a ping during the network check.
- **Your browser:** opening your PC maker's driver page (the address may contain the serial number or model) or searching for a hardware ID, only when you click the button.

### Data on your PC

Settings, logs and backups are stored in `%LOCALAPPDATA%\LAWindows` and are not sent anywhere automatically. Uninstalling LAWindows keeps this folder so you can still restore from it; delete the folder to remove everything.

### Deletion and contact

To have your PC's statistics deleted, or to ask a question, use [linhanhdigital.com](https://linhanhdigital.com) or [GitHub Issues](https://github.com/ngank491/LAWindows/issues). Deletion requires the PC ID: the `installId` value in the settings file in the folder above. GitHub Issues is public, so don't post private information there.
