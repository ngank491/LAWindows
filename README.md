<p align="center"><img src="data/logo.png" width="120" alt="LAWindows"></p>

<h1 align="center">LAWindows</h1>
<p align="center"><b>Dọn dẹp, gỡ ứng dụng sạch và tối ưu Windows 10/11</b> · giao diện tiếng Việt · chạy tốt trên máy cấu hình yếu</p>
<p align="center"><a href="../../releases/latest"><b>⬇️ Tải LAWindows.exe</b></a> · Phát triển bởi <a href="https://linhanhdigital.com">Linh Anh Digital</a></p>

LAWindows gộp các tính năng hay nhất của nhiều công cụ mã nguồn mở vào một ứng dụng. Giao diện tiếng Việt, chỉ một file `LAWindows.exe`, không cần cài thêm thư viện nào. Phần duyệt và xóa file viết bằng C# chạy nền nên vẫn nhanh và không làm đơ máy cấu hình yếu.

## Tóm tắt chức năng

- **Tổng quan:** chấm điểm máy 0–100 kèm gợi ý; nút **Tối ưu 1 chạm** dọn rác, xóa cache DNS, thu gọn RAM.
- **Dọn rác:** 37 mục (file tạm, Windows Update, Thùng rác, cache trình duyệt, Zalo, CapCut, Teams, Discord, cache lập trình, phiên bản cũ của ứng dụng). Luôn quét xem trước rồi mới xóa.
- **Gỡ ứng dụng:** gỡ hàng loạt, gỡ im lặng, gợi ý bloatware, tự tìm phần sót (thư mục, registry, lối tắt, dịch vụ, tác vụ).
- **Cài & cập nhật phần mềm:** 61 phần mềm phổ biến ở Việt Nam, cài im lặng hàng loạt qua winget; cập nhật phần mềm đã cài lên bản mới.
- **Khởi động & tiến trình:** bật/tắt chương trình chạy cùng Windows; xem và đóng chương trình ngốn RAM/CPU hoặc bị treo.
- **Tối ưu:** 29 tinh chỉnh quyền riêng tư, quảng cáo, Copilot/Recall, hiệu năng, có gói gợi ý cho máy yếu; mục nào cũng hoàn tác được.
- **Dịch vụ & nguồn:** tắt dịch vụ ít dùng, đổi chế độ nguồn (có Hiệu suất tối đa), tạm dừng Windows Update 1–5 tuần.
- **Dung lượng, file trùng & lớn:** xem thư mục chiếm chỗ, tìm file trùng theo nội dung, file lớn, thư mục build của dự án lập trình cũ (`node_modules`, `.venv`…).
- **Lối tắt hỏng & driver cũ:** xóa lối tắt và mục gỡ cài đặt hỏng; dọn bản driver cũ Windows giữ lại (thường 1–5 GB).
- **Máy in & mạng LAN:** kiểm tra, sửa lỗi chia sẻ máy in theo mã lỗi (0x0000011b, 0x00000709, 0x00000bc4…); kết nối máy in chia sẻ theo tên máy hoặc IP.
- **Sửa lỗi nhanh:** 9 nút cho lỗi hay gặp: Windows Update kẹt, mất mạng, phím PrintScreen, Microsoft Store, máy in kẹt lệnh, biểu tượng, âm thanh, giờ hệ thống, ô tìm kiếm.
- **Thông tin máy & bảo trì:** cấu hình máy, sức khỏe ổ SSD/HDD, độ chai pin, gợi ý nâng cấp; điểm khôi phục, DISM + SFC, dọn WinSxS; lên lịch dọn rác tự động; xuất/nhập cấu hình cho nhiều máy; chạy bằng dòng lệnh.
- **Tự cập nhật** từ GitHub Releases, kiểm tra SHA-256 trước khi cài.

**An toàn:** luôn xem trước và hỏi xác nhận; tự tạo điểm khôi phục, sao lưu registry, đưa file sót vào Thùng rác; tinh chỉnh hoàn tác về đúng giá trị cũ; không xóa thư mục hệ thống, không đi theo junction. Chi tiết từng tab ở mục [Các tab](#các-tab).

## Nguồn ý tưởng

| Lấy ý tưởng từ | Phần đưa vào LAWindows |
|---|---|
| **Bulk Crap Uninstaller** | Gỡ hàng loạt, gỡ im lặng (MSI, Inno Setup, NSIS, Squirrel), phát hiện mục hỏng, quét phần sót có chấm điểm độ tin cậy |
| **RID Uninstaller** | Ghi rõ lý do của từng mục sót, không chọn sẵn mục chỉ trùng tên, cảnh báo khi thư mục chứa tài liệu, kiểm tra lại ngay trước khi xóa |
| **BleachBit** | Dọn rác theo từng mục, luôn quét xem trước, chỉ xóa cache (không đụng mật khẩu/cookie), bỏ qua khi trình duyệt đang mở |
| **WinUtil, Win11Debloat, Sophia, privacy.sexy** | Tinh chỉnh quyền riêng tư, quảng cáo, Copilot/Recall, hiệu năng; mỗi tinh chỉnh có trạng thái và nút hoàn tác; gỡ bloatware Store; điểm khôi phục; winget |
| **MangoDisk, optimizer** | Phân tích dung lượng thư mục, quản lý chương trình khởi động, cache cho lập trình viên (npm, pip, NuGet, Yarn) |
| **Ninite, winstall, dupeGuru, Czkawka** | Cài phần mềm hàng loạt từ danh mục, tìm file trùng theo nội dung, tìm file lớn |
| **UniGetUI, DriverStore Explorer, CCleaner** | Cập nhật phần mềm hàng loạt, dọn driver cũ trong DriverStore, tìm lối tắt và mục hỏng |
| **WindowsPrinterSharingFix** + hướng dẫn của Microsoft | Danh sách lỗi chia sẻ máy in và các khóa registry liên quan (chỉ lấy ý tưởng, viết lại từ đầu; LAWindows không hạ bảo mật mặc định) |

> LAWindows **không sao chép mã nguồn hay file định nghĩa** của các dự án trên. Một số dự án dùng giấy phép GPL/AGPL/PolyForm, nên toàn bộ mã và danh sách đường dẫn đều được viết lại từ đầu.

## Cách chạy

**Cách 1 – file exe (khuyên dùng):** tải **`LAWindows.exe`** ở trang [Releases](https://github.com/ngank491/LAWindows/releases/latest), nhấp đúp và bấm **Yes** khi Windows hỏi quyền Administrator.

- Lần đầu, LAWindows tự cài vào `C:\Program Files\LAWindows` và tạo lối tắt **LAWindows** trong Start Menu. Lần sau mở từ Start Menu, không cần giữ file exe.
- File exe chưa được ký số nên Windows SmartScreen có thể báo *"Windows protected your PC"*: bấm **More info → Run anyway**. Một số phần mềm diệt virus cũng có thể cảnh báo nhầm vì exe khởi chạy PowerShell.

**Cách 2 – thư mục:** tải `LAWindows.zip`, giải nén, nhấp đúp **`Start-LAWindows.cmd`**.

Yêu cầu: Windows 10 hoặc 11, có sẵn Windows PowerShell 5.1 và .NET Framework 4.5 trở lên (Windows 10/11 đều có).

## Các tab

| Tab | Chức năng |
|---|---|
| 🏠 **Tổng quan** | Chấm điểm máy (0–100) theo file rác, ổ hệ thống, chương trình khởi động, RAM, SSD/HDD, thời gian chưa khởi động lại; mỗi hạng mục có gợi ý và nút **Đi tới**. **Tối ưu 1 chạm**: dọn các mục rác chọn sẵn, xóa cache DNS, thu gọn RAM. |
| 🧹 **Dọn rác** | 37 mục: Temp, Windows Update, Delivery Optimization, báo cáo lỗi, file dump, thumbnail, Thùng rác, log cũ, cache Chrome/Edge/Cốc Cốc/Brave/Opera/Firefox, Teams, Discord, VS Code, **phiên bản cũ của ứng dụng** (CapCut, Zalo, Discord… giữ bản mới nhất), **Zalo**, **CapCut**, npm/pip/pnpm/Gradle/Cargo/Go/uv, model AI Hugging Face... Bấm **Quét** để xem dung lượng trước, rồi mới **Dọn dẹp**. |
| 📦 **Gỡ ứng dụng** | Liệt kê ứng dụng Win32 và Store, tìm kiếm, gỡ nhiều ứng dụng cùng lúc, gỡ im lặng khi có thể, **Chọn bloatware gợi ý**. Sau khi gỡ, LAWindows tự quét phần sót: thư mục, registry, lối tắt, dịch vụ, tác vụ định kỳ, mục khởi động. |
| 📥 **Cài phần mềm** | 61 phần mềm phổ biến ở Việt Nam (Chrome, Cốc Cốc, Zalo, UniKey, EVKey, Foxit, WinRAR, UltraViewer, VLC...) chia 11 nhóm. Tick rồi bấm **Cài phần mềm đã chọn**: LAWindows cài im lặng lần lượt bằng winget và tự bỏ qua phần mềm đã có. Muốn thêm phần mềm, sửa `data/apps.json`. |
| 🔄 **Cập nhật phần mềm** | Liệt kê phần mềm đã cài có bản mới (qua winget), tick chọn rồi cập nhật im lặng hàng loạt. |
| 🚀 **Khởi động** | Tắt/bật chương trình chạy cùng Windows theo đúng cơ chế của Task Manager, xóa mục hỏng. |
| 📈 **Tiến trình** | Chương trình đang dùng nhiều RAM/CPU (gộp theo tên), chương trình **không phản hồi**, đóng chương trình đã chọn, giải phóng RAM. Tiến trình hệ thống được bảo vệ. |
| ⚙ **Tối ưu** | 29 tinh chỉnh kèm trạng thái *Đã áp dụng / Chưa / Một phần*. Bấm **Chọn mục khuyên dùng ★** hoặc **Chọn gợi ý cho máy yếu** (giảm hiệu ứng, tắt trong suốt, không cho ứng dụng chạy ngầm, tắt Widgets…) để chọn nhanh, và **Hoàn tác** được từng mục. |
| 🧰 **Dịch vụ & nguồn** | Tắt/khôi phục 16 dịch vụ ít dùng (gợi ý theo máy: SysMain khi dùng HDD, Print Spooler khi không có máy in…), đổi chế độ nguồn, thêm **Hiệu suất tối đa**, **tạm dừng Windows Update** 1–5 tuần. |
| 📊 **Dung lượng** | Xem thư mục nào chiếm nhiều chỗ, nhấp đúp để xem bên trong. Tab này chỉ đọc, không xóa gì. |
| 🔁 **File trùng & lớn** | Tìm file trùng **theo nội dung** (so kích thước → băm 64 KB đầu → băm SHA-256 toàn bộ), hoặc liệt kê file lớn nhất. **Tự chọn bản thừa** giữ lại bản cũ nhất mỗi nhóm; không cho xóa hết mọi bản của một nhóm; xóa vào Thùng rác. File OneDrive chỉ có trên mây được bỏ qua. Chế độ **Dự án lập trình cũ**: tìm `node_modules`, `target`, `.venv`, `bin/obj`, `.next`… của dự án lâu không sửa (≥ 30 ngày) để xóa, lần sau chỉ cần cài / build lại. |
| 🔗 **Lối tắt & mục hỏng** | Lối tắt trỏ tới file không còn (Start Menu, Desktop, thanh tác vụ), thư mục Start Menu rỗng, mục *App Paths* hỏng, mục gỡ cài đặt hỏng. Lối tắt trỏ tới USB hay ổ mạng không bị coi là hỏng. |
| 🧩 **Driver cũ** | Tìm các bản driver cũ mà Windows giữ lại mỗi lần cập nhật (card màn hình, âm thanh, máy in…), thường 1–5 GB. Luôn giữ bản mới nhất và bản đang dùng; tạo điểm khôi phục trước khi xóa. |
| 🖨 **Máy in & mạng LAN** | Kiểm tra và sửa lỗi chia sẻ máy in qua mạng LAN. Chọn **máy này là máy cắm máy in hay máy in qua mạng**, LAWindows kiểm tra Print Spooler, mạng Private, tường lửa, dịch vụ chia sẻ, RPC, SMB, Point and Print. Gõ **mã lỗi** (0x0000011b, 0x00000709, 0x00000bc4, 0x00000bcb, 0x0000007c, 0x00000040, 0x80070035, 0x80004005...) để chọn sẵn cách sửa, kèm chỉ dẫn việc cần làm trên máy kia. Mục hạ bảo mật có ⚠ và không được chọn sẵn; mọi mục đều **hoàn tác** được. Có ô **kết nối máy in chia sẻ** theo tên máy hoặc IP: kiểm tra cổng 445/135, liệt kê máy in, thêm máy in, gặp lỗi thì tự chọn cách sửa. |
| 🔧 **Sửa lỗi nhanh** | 9 nút sửa lỗi hay gặp: Windows Update kẹt, mất mạng/DNS (giữ nguyên IP tĩnh), **phím PrintScreen không chụp được**, Microsoft Store, máy in kẹt lệnh in, biểu tượng hiển thị sai, mất âm thanh, sai giờ, ô tìm kiếm Start. |
| 💻 **Thông tin máy** | CPU, RAM (số thanh, khe trống), card đồ họa, ổ đĩa SSD/HDD và sức khỏe (nhiệt độ, hao mòn), dung lượng trống, độ chai pin, kèm **gợi ý nâng cấp** cho máy yếu. Lưu được báo cáo ra file. |
| 🛠 **Bảo trì** | Điểm khôi phục, DISM + SFC, dọn WinSxS, Disk Cleanup (Windows.old), xóa cache DNS, khởi động lại Explorer, **cập nhật LAWindows**, gỡ LAWindows. |
| 📝 **Nhật ký** | Mọi thao tác được ghi lại. |

## Lên lịch dọn rác tự động

Ở tab **Dọn rác**, tick các mục muốn dọn rồi bấm **⏰ Lên lịch tự động…**, chọn *hàng ngày / hàng tuần / 2 tuần / 4 tuần* và giờ chạy.

- LAWindows tạo tác vụ `\LAWindows\LAWindows Auto Clean` trong Task Scheduler, chạy với quyền cao nhất khi bạn đang đăng nhập; máy tắt lúc hẹn thì chạy bù khi bật lại.
- Bản dùng cho lịch được chép vào `C:\Program Files\LAWindows` (chỉ admin sửa được), để phần mềm khác không thể sửa script rồi chạy với quyền admin. **Sau khi cập nhật LAWindows, mở hộp thoại lịch và bấm Lưu lịch lại.**
- Lúc chạy có thể lóe một cửa sổ PowerShell trong tích tắc. Kết quả ghi vào nhật ký trong `%LOCALAPPDATA%\LAWindows\logs`.
- Nếu chọn cả mục **Thùng rác**, LAWindows hỏi lại vì Thùng rác sẽ bị xóa vĩnh viễn theo định kỳ.

## Cấu hình cho nhiều máy

Bấm **💾 Xuất cấu hình** ở góc trên: LAWindows lưu ra một file `.json` gồm các mục đang tick ở tab Dọn rác, Tối ưu, Gỡ ứng dụng và Cài phần mềm.

Trên máy khác, có hai cách dùng file đó:

1. **Giao diện:** bấm **📂 Nhập cấu hình**. LAWindows chỉ **tick sẵn**, không tự chạy gì; bạn xem lại từng tab rồi tự bấm nút thực hiện. Ứng dụng không có trên máy đó sẽ được bỏ qua.
2. **Dòng lệnh** (mở PowerShell bằng quyền admin, trong thư mục LAWindows):

```powershell
# Xem trước – không thay đổi gì
powershell -ExecutionPolicy Bypass -File .\LAWindows-Cli.ps1 -Config .\cauhinh.json -All
# Thực hiện thật
powershell -ExecutionPolicy Bypass -File .\LAWindows-Cli.ps1 -Config .\cauhinh.json -All -Yes
```

| Tham số | Ý nghĩa |
|---|---|
| `-Clean` `-Tweaks` `-Uninstall` `-Install` | Chỉ làm phần được chọn; `-All` = cả bốn |
| `-Yes` | Thực hiện thật (thiếu tham số này thì chỉ chạy thử) |
| `-RemoveLeftovers` | Sau khi gỡ, xóa phần sót có độ tin cậy **Cao** |
| `-NoRestorePoint` | Không tạo điểm khôi phục |
| `-Quiet` | Không in ra màn hình, chỉ ghi nhật ký |

Dòng lệnh chỉ gỡ những ứng dụng gỡ im lặng được; ứng dụng cần bấm tay sẽ được báo lại để bạn gỡ trong giao diện. Mã thoát: `0` thành công, `1` có lỗi, `2` sai tham số hoặc thiếu quyền admin.

## Chạy nhanh trên máy yếu

- Duyệt, tính dung lượng, xóa file và tìm file trùng chạy bằng mã C# biên dịch sẵn (`bin\LAWindows.Core.*.dll`), trên luồng nền có độ ưu tiên thấp: nhanh hơn bản cũ 5–10 lần và máy vẫn dùng được trong lúc quét.
- Ở ổ SSD, tab Dung lượng tính nhiều thư mục song song; ở ổ HDD tính lần lượt để đầu đọc không phải nhảy qua lại.
- Mỗi tab chỉ đọc dữ liệu khi bạn mở nó lần đầu, nên LAWindows mở nhanh hơn.
- Thanh tab nằm dọc bên trái và cửa sổ tự co theo màn hình nhỏ (ví dụ laptop 1366×768).

## Tự cập nhật từ GitHub

Mỗi ngày, lần đầu mở LAWindows, chương trình hỏi GitHub (chạy nền, không làm chậm) xem có bản mới không. Nếu có, nút xanh **⬆ Có bản mới** hiện ở góc trên. Bấm vào để xem ghi chú phiên bản và chọn:

- **Yes:** tải `LAWindows.zip` của bản đó, kiểm tra mã SHA-256 với file `SHA256SUMS.txt` cùng bản phát hành, thay file chương trình rồi tự mở lại.
- **No:** bỏ qua bản này.
- **Cancel:** để sau.

Có thể kiểm tra thủ công hoặc tắt tự kiểm tra ở tab **Bảo trì → Cập nhật LAWindows**. Kho GitHub được ghi trong `data/update.json`.

### Phát hành bản mới (cho người phát triển)

Sửa code ngay trên GitHub (hoặc máy mình), rồi:

1. Tăng số trong **`version.txt`** (ví dụ `2.0.0` → `2.0.1`).
2. Thêm mục `## 2.0.1` vào **`CHANGELOG.md`**, ghi những gì thay đổi (nội dung này hiện trong hộp thoại cập nhật).
3. Commit vào nhánh `main`.

GitHub Actions (`.github/workflows/release.yml`) tự kiểm tra cú pháp, dựng `LAWindows.exe` + `LAWindows.zip` + `SHA256SUMS.txt` và tạo Release `v2.0.1`. Các máy đang dùng LAWindows sẽ thấy bản mới trong vòng một ngày. Nếu chỉ sửa code mà không tăng `version.txt` thì không có bản phát hành mới.

Dựng thử trên máy: `powershell -ExecutionPolicy Bypass -File .\build.ps1` (kết quả ở `dist\`).

## Cơ chế an toàn

- **Luôn xem trước:** dọn rác phải quét trước, và mọi thao tác xóa, gỡ hay áp dụng đều hỏi xác nhận kèm danh sách mục.
- **Điểm khôi phục:** tự tạo trước khi gỡ ứng dụng hoặc áp dụng tinh chỉnh (có thể tắt).
- **Không xóa vĩnh viễn phần sót:** file và thư mục sót được chuyển vào **Thùng rác**. Khóa registry, dịch vụ và tác vụ được **xuất file sao lưu** (`.reg`, `.xml`) trước khi xóa.
- **Hoàn tác tinh chỉnh chính xác:** giá trị gốc được lưu ở lần áp dụng đầu tiên, nên hoàn tác trả về đúng giá trị trước đó chứ không phải giá trị "mặc định" đoán chừng.
- **Đường dẫn được bảo vệ:** không bao giờ xóa `C:\`, `Windows`, `Program Files`, `ProgramData`, thư mục hồ sơ người dùng, Desktop, Documents, Downloads, OneDrive...
- **Không đi theo junction/symlink**, nên không thể xóa lan sang thư mục khác. Lúc xóa, mỗi file được mở lại và kiểm tra đường dẫn thật vẫn nằm trong thư mục đã quét, nên đổi thư mục thành junction sau khi quét cũng không lừa được.
- **Không gán nhầm sang ứng dụng khác:** thư mục hoặc khóa đang thuộc một ứng dụng khác còn cài sẽ bị loại khỏi danh sách phần sót.
- **Độ tin cậy của phần sót:** chỉ mục **Cao** (từ 8 điểm trở lên, không chứa tài liệu) được chọn sẵn. Mục **Trung bình** và **Thấp** phải tự tick.
- **Cài phần mềm chỉ từ kho winget chính thức** (`--source winget`, khớp đúng ID), không tải file cài từ trang web lạ.
- **Driver:** chỉ xóa bản cũ của driver hãng thứ ba bằng `pnputil /delete-driver` (không `/force`), nên Windows tự từ chối nếu driver còn dùng.
- **Cập nhật LAWindows** chỉ tải từ kho GitHub trong `data/update.json`, qua HTTPS, và đối chiếu SHA-256 trước khi thay file.
- **Sửa lỗi máy in không tự hạ bảo mật:** các mục như `RpcAuthnLevelPrivacyEnabled = 0` (lỗi 0x0000011b), cho phép cài driver không cần admin, tắt ký SMB, đăng nhập khách đều có cảnh báo ⚠, chỉ chạy khi người dùng tự tick, và hoàn tác trả về đúng giá trị cũ.
- **Bảo vệ ứng dụng Store hệ thống:** Store, App Installer (winget), Calculator, Photos, Terminal, Teams (mới)... được bảo vệ, không gỡ được.
- **Không động vào ứng dụng Microsoft khi tìm phần sót:** với ứng dụng của Microsoft, LAWindows chỉ dựa vào bằng chứng trực tiếp, không tìm theo tên.

Sao lưu và nhật ký nằm ở `%LOCALAPPDATA%\LAWindows\` (tab Bảo trì có nút **Mở thư mục**). Muốn khôi phục một khóa registry, nhấp đúp file `.reg` tương ứng.

## Lưu ý

- Bản **Home/Pro** không cho tắt telemetry hoàn toàn; tinh chỉnh chỉ giảm về mức thấp nhất mà bản đó cho phép.
- Một số trình gỡ không hỗ trợ chế độ im lặng, ví dụ trình cài Office, driver máy in. Khi đó cửa sổ gỡ vẫn hiện như bình thường.
- Edge thường chạy ngầm nên mục cache Edge hay bị bỏ qua. Hãy tắt *Tăng tốc khởi động* của Edge, hoặc dùng tinh chỉnh **Không cho Edge chạy ngầm**.
- Nếu tài khoản đang dùng là tài khoản thường và phải nhập mật khẩu admin khác khi chạy, các tinh chỉnh `HKCU` sẽ áp dụng cho tài khoản admin đó, không phải tài khoản đang dùng.

## Cấu trúc

```
LAWindows/
├─ Start-LAWindows.cmd        # nhấp đúp để chạy (bản thư mục)
├─ LAWindows.ps1              # giao diện WPF
├─ LAWindows-Cli.ps1          # dòng lệnh: áp dụng file cấu hình, dùng cho lịch tự động
├─ version.txt              # số phiên bản – tăng số này để phát hành bản mới
├─ CHANGELOG.md             # ghi chú từng phiên bản
├─ build.ps1                # dựng LAWindows.exe / LAWindows.zip vào dist\
├─ src/Launcher.cs          # mã của LAWindows.exe (giải nén vào Program Files rồi mở giao diện)
├─ lib/
│  ├─ Core.cs               # phần lõi C#: duyệt/xóa file, dung lượng, file trùng, tải về
│  ├─ Common.ps1            # nạp Core, nhật ký, bảo vệ đường dẫn, sao lưu registry, điểm khôi phục
│  ├─ Cleaner.ps1           # quét / dọn rác
│  ├─ Uninstaller.ps1       # liệt kê, gỡ, quét phần sót + chấm điểm
│  ├─ Startup.ps1           # chương trình khởi động
│  ├─ Tweaks.ps1            # áp dụng / hoàn tác tinh chỉnh
│  ├─ DiskUsage.ps1         # phân tích dung lượng
│  ├─ Duplicates.ps1        # file trùng, file lớn
│  ├─ AppInstaller.ps1      # cài phần mềm qua winget
│  ├─ Updates.ps1           # cập nhật phần mềm qua winget
│  ├─ Drivers.ps1           # dọn driver cũ
│  ├─ Broken.ps1            # lối tắt và mục hỏng
│  ├─ SysInfo.ps1           # thông tin máy, sức khỏe ổ đĩa, gợi ý nâng cấp
│  ├─ Profile.ps1           # xuất / nhập file cấu hình
│  ├─ Schedule.ps1          # lịch dọn rác (Task Scheduler)
│  ├─ Health.ps1            # chấm điểm máy (tab Tổng quan)
│  ├─ Processes.ps1         # tiến trình nặng, giải phóng RAM
│  ├─ Services.ps1          # dịch vụ, chế độ nguồn, tạm dừng Windows Update
│  ├─ QuickFix.ps1          # sửa lỗi nhanh
│  ├─ PrinterFix.ps1        # kiểm tra / sửa lỗi chia sẻ máy in qua mạng LAN
│  ├─ Projects.ps1          # thư mục build của dự án lập trình cũ
│  └─ Updater.ps1           # tự cập nhật từ GitHub Releases
├─ data/
│  ├─ cleaners.json         # định nghĩa các mục dọn rác (thêm mục mới tại đây)
│  ├─ tweaks.json           # định nghĩa tinh chỉnh (registry, dịch vụ, giá trị mặc định)
│  ├─ bloatware.json        # danh sách ứng dụng Store gợi ý gỡ và danh sách được bảo vệ
│  ├─ apps.json             # danh mục phần mềm để cài (ID winget)
│  ├─ services.json         # dịch vụ ít dùng có thể tắt
│  ├─ printfix.json         # mục sửa lỗi máy in và bảng mã lỗi → cách sửa
│  └─ update.json           # kho GitHub dùng để tự cập nhật
└─ tests/Test-LAWindows.ps1   # kiểm thử: trên máy thật chỉ đọc, thao tác xóa chạy trong sandbox
```

Muốn thêm mục dọn rác hoặc tinh chỉnh, chỉ cần sửa file JSON trong `data/`, không phải sửa code.

## Kiểm thử

```powershell
powershell -ExecutionPolicy Bypass -File tests\Test-LAWindows.ps1 -Verbose
```

## ⚖️ Giấy phép

- **Mã nguồn**: [MIT](LICENSE) — tự do dùng, sửa, phân phối, chỉ cần giữ ghi công.
- **Tên và logo LAWindows / Linh Anh Digital** là dấu hiệu nhận diện của Linh Anh Digital, không thuộc giấy phép MIT: không dùng để giới thiệu sản phẩm khác như thể do Linh Anh Digital làm ra.

---

Ý tưởng & phát triển: **Linh Anh Digital** · [linhanhdigital.com](https://linhanhdigital.com) · 📞 0328 083 886 · ✉️ linhanhdigital@gmail.com
