# Nhật ký thay đổi

## 3.1.3

- **Biểu tượng mới:** giữ logo LA của Linh Anh Digital, thêm huy hiệu cửa sổ màu xanh lá để dễ phân biệt với các ứng dụng LA khác.

## 3.1.2

- **Sửa lỗi Dọn rác** báo "Cannot convert… Int32" và dừng giữa chừng khi một mục còn trên 2 GB (ví dụ ảnh, video Zalo).
- Sửa lỗi tương tự ở Tối ưu 1 chạm, dọn Thùng rác, thu gọn RAM và tìm file trùng.

## 3.1.1

- **Khởi động cùng Windows** có thêm ứng dụng Store (WhatsApp, Phone Link, Teams…), bật/tắt được như trong Task Manager.
- **Bấm Dừng** không còn làm cửa sổ đứng im; việc đang làm dở được trả lại đúng trạng thái (Explorer mở lại, IP được xin lại). Tối ưu 1 chạm, quét dung lượng và tìm file lớn báo rõ khi kết quả chưa đầy đủ.
- **Cập nhật phần mềm:** mất mạng hoặc winget lỗi thì báo lỗi, không còn ghi nhầm "đã là bản mới nhất".
- **Mượt hơn:** các trang Máy in, Tinh chỉnh, Dịch vụ, Lối tắt hỏng và Thành phần Windows không còn đứng khi mở; gỡ ứng dụng Store và cài winget không làm đơ cửa sổ; danh sách tiến trình tự làm mới nhẹ hơn.
- **An toàn dữ liệu:** cài đặt và bản lưu trạng thái dịch vụ có bản dự phòng, mất điện giữa chừng không làm mất.
- Lịch dọn tự động hiện lần chạy trước. Hoàn tác chế độ nguồn đã bị xóa thì về Balanced. Nhật ký quá 90 ngày tự xóa.

## 3.1.0

- **Thiết bị & driver** (trang mới trong **Sửa lỗi**): liệt kê thiết bị thiếu driver, driver lỗi, đang bị tắt hoặc báo hỏng, kèm cách xử lý. Thiết bị Windows chỉ ghi "Unknown device" được đoán loại và hãng theo mã phần cứng.
- Mở nhanh Windows Update, trang driver của hãng máy, kho driver Microsoft theo mã phần cứng; dò lại phần cứng; bật lại thiết bị bị tắt.
- **Sức khỏe máy** nhắc khi có thiết bị thiếu hoặc lỗi driver.
- **Driver cũ:** không còn gợi ý xóa driver mở rộng (Intel, Realtek…) mà Windows đang dùng.
- **Nhanh hơn:** trang Mạng, nhận biết loại ổ đĩa và Báo cáo chi tiết đọc nhanh hơn nhiều. Dọn rác không dừng dịch vụ Windows khi không có gì để xóa (bớt khoảng 4 giây).
- **Tối ưu 1 chạm** chỉ thu gọn RAM khi đang dùng từ 70 %, vì thu gọn lúc còn nhiều RAM làm chương trình đang mở bị khựng.
- Nhật ký gọn hơn: bỏ qua mục không có gì để dọn; báo rõ khi Windows khóa một cài đặt. Hết lỗi thỉnh thoảng không đọc được danh sách bản cập nhật phần mềm.
- **Cài và gỡ chuẩn Windows:** LAWindows có trong **Cài đặt › Ứng dụng** và gỡ được từ đó. `LAWindows.exe /S` cài im lặng, dùng khi cài cho nhiều máy.
- **Quyền riêng tư:** máy mới được hỏi trước khi gửi thống kê ẩn danh; máy đang dùng giữ nguyên lựa chọn cũ. Có thêm trang chính sách quyền riêng tư.

## 3.0.9

**Gộp tính năng trùng**
- Bỏ tab Công cụ; trang Bảo trì đổi thành **Sao lưu & khôi phục**. Dọn WinSxS và Windows.old sang **Dọn dẹp › Windows & driver cũ**, khởi động lại Explorer sang **Sửa lỗi**, cập nhật và gỡ LAWindows sang **Giới thiệu**.
- **Chế độ nguồn** nằm cùng Fast Startup, ngủ đông, giờ ngủ ở **Thiết lập › Pin & Nguồn**.
- Xóa cache DNS, làm mới IP và đặt lại mạng gộp thành một thẻ 3 mức từ nhẹ đến mạnh.
- File ẩn, đuôi file và hiệu ứng trong suốt chỉ còn ở **Tinh chỉnh**.

**An toàn hơn**
- Quét phần sót không còn chọn nhầm dịch vụ, tác vụ, lối tắt của ứng dụng khác dùng chung thư mục (vd ứng dụng web của Chrome); thư mục có tên khác ứng dụng không tự được tick.
- Lối tắt trỏ tới file tên tiếng Việt không còn bị báo hỏng nhầm.
- File vừa được ghi lại sau khi quét thì không bị dọn. Chạy bằng dòng lệnh không xóa vĩnh viễn thứ mà Thùng rác không chứa nổi.
- Đổi DNS lưu lại DNS riêng để quay về, và không cho chuyển sang Tự động khi máy dùng IP tĩnh. Mạng có IPv6 được đổi cả DNS IPv6.
- Mở tường lửa cho máy in chỉ áp dụng mạng Private. Gói tối ưu không tắt dịch vụ in nữa. UAC và SmartScreen đang ở mức chặt hơn thì được giữ nguyên.
- Nhật ký không ghi key Windows / Office đầy đủ. Giá trị gốc của tinh chỉnh có bản dự phòng khi mất điện giữa chừng.

**Sửa lỗi**
- Tick đúng một mục rồi quét rác, cập nhật phần mềm, gỡ ứng dụng… nay chạy đúng (trước đây báo lỗi hoặc lấy nhầm dòng đang bôi đen).
- Chỉ có một bản cập nhật hoặc một mục hỏng thì không còn báo "không có gì".
- Cột CPU và các cột ngày sắp xếp theo số. Danh sách tiến trình không bị trống sau khi bấm Dừng.
- Tinh chỉnh "Không tự khởi động lại" nay đặt giờ hoạt động 6–23 giờ nên có tác dụng thật.
- Tạo điểm khôi phục và kích hoạt bản quyền không làm đơ giao diện.
- Tên file, thư mục của bạn không bị dịch khi dùng tiếng Anh; tìm phần mềm được bằng tiếng Anh.
- Một mục dọn rác bị lỗi thì được bỏ qua và ghi vào Nhật ký, không dừng cả lượt dọn.
- Trình gỡ mở trang web góp ý không còn làm LAWindows chờ mãi.

**Nhanh hơn**
- Mở máy nhanh hơn: không đọc lại loại ổ đĩa và lịch dọn; chế độ nhẹ không quét rác lúc mở. Tìm file trùng đọc ổ đĩa ít hơn nhiều. Đo GPU thưa lại khi cửa sổ không ở trên cùng.

## 3.0.8

- **Mặc định tiếng Việt:** bản 3.0.7 tự chuyển sang tiếng Anh trên máy Windows không đặt vùng Việt Nam; nay luôn là tiếng Việt cho đến khi bạn chọn English.
- **Nút gạt Sáng/Tối và VI/EN ở thanh bên**, ngay dưới ô quyền Administrator: bấm để đổi giao diện hoặc ngôn ngữ (LAWindows hỏi rồi mở lại). Vẫn chọn được ở trang Giới thiệu.

## 3.0.7

- **Giao diện tiếng Anh (English):** toàn bộ chữ trên giao diện, hộp thoại, thông báo, nhật ký, tên và mô tả mục dọn rác, tinh chỉnh, phần mềm đều có bản tiếng Anh. Chọn ở **Giới thiệu › Ngôn ngữ**: Tự động (mặc định: tiếng Việt nếu Windows dùng tiếng Việt hoặc vùng Việt Nam, còn lại tiếng Anh), Tiếng Việt hoặc English. Đổi ngôn ngữ thì LAWindows mở lại.

## 3.0.6

- **Sức khỏe ổ đĩa đánh giá đúng hơn:** hiện số lỗi đọc không sửa được; ổ vẫn báo bình thường mà có lỗi đọc thì là "Nên xem" thay vì "Cần xử lý" (một số ổ cơ báo số này không chuẩn). Lời khuyên nói đúng lý do: hao mòn, quá nóng hay lỗi đọc.
- **Card đồ họa tích hợp** (Intel HD, AMD APU) hiện "Dùng chung … RAM" thay vì "Đang dùng 32 KB VRAM".
- Trang Bảo trì ghi đúng tần suất tự kiểm tra bản mới (tối đa mỗi giờ một lần khi mở).
- Email liên hệ đổi thành hotro@linhanhdigital.com.

## 3.0.5

- **Thống kê ẩn danh số máy đang dùng LAWindows:** mỗi ngày tối đa một lần, gửi mã máy ngẫu nhiên (tạo lần đầu chạy, không lấy từ phần cứng), phiên bản LAWindows, bản Windows, dung lượng RAM, số luồng CPU và ngôn ngữ. Không gửi tên máy, tên người dùng hay dữ liệu cá nhân; nơi nhận không lưu địa chỉ IP. Tắt được ở **Giới thiệu › Gửi thống kê ẩn danh**.

## 3.0.4

- **Tổng quan đọc thông tin máy nhanh hơn nhiều** (khoảng 5 giây xuống dưới 1 giây trên máy thử): chỉ lấy đúng cột cần từ WMI (thông tin CPU không còn chờ tính % tải), card mạng đọc bằng .NET, ổ cứng đọc thẳng lớp Storage thay vì nạp module. Thông tin lần trước được lưu lại nên mở trang là hiện ngay, rồi cập nhật số mới.
- **Nút "Có bản mới" dưới số phiên bản cạnh logo:** hiện khi có bản mới, bấm để xem thay đổi và cập nhật; vẫn hiện kể cả khi đã chọn để sau. LAWindows kiểm tra bản mới mỗi lần mở (cách nhau ít nhất 1 giờ, trước đây 20 giờ).

## 3.0.3

- **% CPU ở Tổng quan khớp với Task Manager:** dùng cùng bộ đếm "% Processor Utility" (tính theo xung nhịp thực tế). Trước đây trên laptop hạ xung (vd 0,8 GHz trên CPU 1,7 GHz) LAWindows báo cao gấp đôi Task Manager.
- **Biểu tượng LAWindows trên thanh tác vụ** thay cho biểu tượng PowerShell; ghim vào thanh tác vụ thì mở lại bằng LAWindows.

## 3.0.2

- **Cài phần mềm trên Windows 10 cũ (trước bản 1809), không cần winget:** LAWindows lấy link bộ cài gốc, mã SHA-256 và tham số cài im lặng từ kho manifest chính thức của winget trên GitHub, tải về, kiểm tra rồi cài. Bản mới nhất đòi Windows mới hơn thì tự lùi về bản cũ hơn chạy được. Phần mềm portable (UniKey, EVKey…) được chép vào Program Files, tạo lối tắt và gỡ được như phần mềm thường. Máy Windows 10 1809+ chưa có winget được hỏi: cài winget hay cài trực tiếp.
- **Mới – Thư viện phần mềm › Thành phần Windows:** kiểm tra và cài thư viện bổ trợ còn thiếu: Visual C++ 2015–2022, 2013, 2012, 2010, 2008 (x64/x86), .NET Framework 4.8, WebView2 Runtime, DirectX 9.0c, .NET Desktop Runtime 8, winget. Tải thẳng từ Microsoft, chỉ cài file có chữ ký số hợp lệ của Microsoft. Khi cài phần mềm, thành phần cần thiết còn thiếu được cài luôn. Trang Sức khỏe máy báo thành phần còn thiếu.
- **Chế độ nhẹ cho máy yếu** (Giới thiệu › Chế độ nhẹ, mặc định tự bật khi máy ≤ 2 luồng CPU hoặc ≤ 4 GB RAM): số liệu Tổng quan cập nhật thưa hơn, đo GPU ít hơn; luôn dừng cập nhật khi cửa sổ thu nhỏ. Đo GPU dùng lại một luồng nền thay vì tạo mới mỗi lần; khởi động nhanh hơn (không đọc gói App Installer lúc mở).
- **Cập nhật phần mềm** trên Windows không dùng được winget: hướng dẫn dùng nút "Cài lại" ở Thư viện để lên bản mới.

## 3.0.1

- **Sửa:** trên Windows 10 bản cũ (hoặc máy không có Microsoft Store), bấm Cài trong Thư viện phần mềm mở Microsoft Store đòi cài "App Installer". LAWindows giờ nhận ra winget thiếu hoặc quá cũ và tự cài winget từ bản phát hành chính thức của Microsoft trên GitHub (kiểm tra SHA-256, không cần Store). Windows 10 cũ hơn bản 1809 được báo rõ cần cập nhật Windows.
- **Bản quyền – chi tiết hơn:** tách rõ "đã cài key" và "đã kích hoạt" cho Windows và Office (trước đây key Office đã cài nhưng chưa kích hoạt bị hiểu là chưa có key). Mỗi sản phẩm hiện key (5 ký tự cuối), loại key, phiên bản giấy phép, Product ID, mã trạng thái 0x… kèm giải thích tiếng Việt, thời hạn, máy chủ KMS và hướng xử lý. Nhận ra cả Office cài bằng MSI (2010–2016).

## 3.0.0

- **Mới – trang Thiết lập:**
  - *Bản quyền:* trạng thái kích hoạt Windows, Office / Visio / Project (kênh key, 5 ký tự cuối của key, máy chủ KMS, số ngày còn lại), phần mềm diệt virus và danh sách phần mềm thương mại cần giấy phép riêng. Kích hoạt bằng key bản quyền hoặc key trong BIOS, nhập key Office, dọn kích hoạt (gỡ key, xóa KMS, rearm).
  - *Định danh:* đổi tên máy, mô tả, Workgroup, chủ sở hữu / tổ chức.
  - *Tài khoản:* xem tài khoản cục bộ, thêm, cấp / bỏ quyền Admin, khóa / mở khóa, đặt mật khẩu, xóa; cảnh báo Guest đang bật hoặc tài khoản không mật khẩu.
  - *Cá nhân hóa:* chế độ màu Windows / ứng dụng, trong suốt, hiện file ẩn và phần mở rộng, biểu tượng trên màn hình.
  - *Pin & Nguồn:* % pin, độ chai, báo cáo pin; bật / tắt Fast Startup và ngủ đông; thời gian tắt màn hình, ngủ, hành động gập máy.
- **Sửa:** ô chọn chế độ nguồn (Tối ưu › Dịch vụ & nguồn) hiện chuỗi "@{Guid=…}" thay vì tên chế độ.
- **Giao diện Sáng / Tối**, mặc định theo chế độ màu của Windows; đổi bằng nút mặt trời / mặt trăng ở góc dưới menu hoặc ở trang Giới thiệu.
- **Giao diện mới:** menu bên trái (Tổng quan, Dọn dẹp, Tối ưu, Thư viện phần mềm, Sửa lỗi, Bảo trì & sao lưu, Nhật ký, Giới thiệu), mỗi trang chia tab con có biểu tượng; thanh tiêu đề tối trên Windows 10/11; mọi hộp thoại cùng giao diện.
- **Mới – Tổng quan:** CPU / RAM / GPU cập nhật trực tiếp; thông tin máy (hãng, model, bo mạch, serial, BIOS, nút chép), hệ điều hành, card mạng kèm IP, ổ cứng kèm từng phân vùng; nút **Tìm driver** mở trang hỗ trợ của hãng (Dell, Lenovo theo serial).
- **Mới – Tối ưu tự động:** 5 gói chạy một lần: Cơ bản, Văn phòng, Gaming, Bảo mật tối đa, Tốc độ tối đa. Xem trước từng bước, bỏ tick bước không muốn, tự tạo điểm khôi phục; tinh chỉnh vẫn hoàn tác được.
- **Mới – 6 tinh chỉnh Bảo mật:** UAC, SmartScreen, tắt AutoRun USB, tắt Remote Assistance, tắt Remote Desktop, tắt SMBv1. Trang Tinh chỉnh có bộ lọc theo nhóm.
- **Thư viện phần mềm:** lọc theo nhóm (kèm số lượng), nhãn **Đã cài**, nút **Cài / Cài lại** từng dòng, đếm số phần mềm đã chọn.
- **Mới – Sửa lỗi › Mạng:** trạng thái card mạng (IP, cổng, DNS), **Kiểm tra Internet** từng bước, **đổi DNS** (Google, Cloudflare, Quad9, OpenDNS, tự động), làm mới IP.
- **Máy in:** nút **Quét & Sửa** tự động, bộ đếm Đã sửa / Bình thường / Cảnh báo / Cần sửa, nhật ký riêng; tab **Tiện ích**: xóa hàng đợi in, khôi phục quyền thư mục Spooler, Print Management, Print Server Properties, Credential (lưu tài khoản máy chủ), chia sẻ tất cả máy in, tạo cổng Local Port `\\máy\máy-in` rồi mở Add Printer Wizard.
- **Thời gian máy đã bật** tính từ lần bật / thức dậy gần nhất: máy bật Fast Startup trước đây hiện sai thành nhiều ngày. Mục sức khỏe ghi rõ "chưa Restart" và nhắc chọn Restart thay vì Tắt máy.
- **Mới – Sao lưu:** sao lưu / khôi phục driver, mật khẩu Wi-Fi; điểm khôi phục và xuất / nhập cấu hình chuyển vào đây. Thêm thẻ **Kiểm tra lỗi ổ đĩa** (chkdsk /scan).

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
