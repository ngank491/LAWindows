<p align="center"><img src="data/logo.png" width="120" alt="LAWindows"></p>

<h1 align="center">LAWindows</h1>
<p align="center"><b>Dọn dẹp, gỡ ứng dụng sạch và tối ưu Windows 10/11</b> · giao diện tiếng Việt & tiếng Anh · chạy tốt trên máy cấu hình yếu</p>
<p align="center"><a href="../../releases/latest"><b>⬇️ Tải LAWindows.exe</b></a> · Phát triển bởi <a href="https://linhanhdigital.com">Linh Anh Digital</a></p>
<p align="center"><b>Tiếng Việt</b> · <a href="README.en.md">English</a></p>

LAWindows gộp các tính năng hay nhất của nhiều công cụ mã nguồn mở vào một ứng dụng. Giao diện tiếng Việt (có tiếng Anh), chỉ một file `LAWindows.exe`, không cần cài thêm thư viện nào. Phần duyệt và xóa file viết bằng C# chạy nền nên vẫn nhanh và không làm đơ máy cấu hình yếu.

## Tóm tắt chức năng

- **Giao diện hiện đại, sáng hoặc tối:** menu bên trái, mỗi trang chia tab con; chạy tốt trên màn hình nhỏ. **Tiếng Việt hoặc tiếng Anh**, đổi bất cứ lúc nào.
- **Tổng quan:** CPU / RAM / GPU cập nhật trực tiếp, thông tin máy (serial, BIOS, bo mạch), hệ điều hành, card mạng, ổ cứng; **Tìm driver** theo hãng; chấm điểm máy 0–100 và **Tối ưu 1 chạm**.
- **Dọn dẹp:** 37 mục rác (file tạm, Windows Update, Thùng rác, cache trình duyệt, Zalo, CapCut, Teams, Discord, cache lập trình, phiên bản cũ của ứng dụng), dung lượng thư mục, file trùng & lớn, lối tắt hỏng, driver cũ.
- **Tối ưu:** 5 gói **tối ưu tự động** (Cơ bản, Văn phòng, Gaming, Bảo mật tối đa, Tốc độ tối đa); 35 tinh chỉnh lọc theo nhóm (giao diện, hiệu năng, bảo mật, riêng tư, Windows Update), mục nào cũng hoàn tác được; khởi động, dịch vụ & nguồn, tiến trình.
- **Thư viện phần mềm:** 61 phần mềm phổ biến ở Việt Nam chia nhóm, cài / cài lại im lặng qua winget; cập nhật phần mềm; gỡ ứng dụng sạch kèm quét phần sót.
- **Sửa lỗi:** lỗi Windows hay gặp, DISM + SFC, chkdsk; **mạng** (kiểm tra Internet, đổi DNS, làm mới IP); **máy in** (quét & sửa tự động, theo mã lỗi 0x0000011b, 0x00000709…, tiện ích Spooler, Credential, chia sẻ, Local Port).
- **Sao lưu & khôi phục:** điểm khôi phục; sao lưu driver, mật khẩu Wi-Fi; lên lịch dọn rác; xuất/nhập cấu hình cho nhiều máy; chạy bằng dòng lệnh.
- **Tự cập nhật** từ GitHub Releases, kiểm tra SHA-256 trước khi cài.

**An toàn:** luôn xem trước và hỏi xác nhận; tự tạo điểm khôi phục, sao lưu registry, đưa file sót vào Thùng rác; tinh chỉnh hoàn tác về đúng giá trị cũ; không xóa thư mục hệ thống, không đi theo junction. Chi tiết từng trang ở mục [Các trang](#các-trang).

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
- File exe chưa được ký số nên Windows SmartScreen có thể báo *"Windows protected your PC"*: bấm **More info → Run anyway** (xem [chính sách ký số](CODE_SIGNING.md)). Một số phần mềm diệt virus cũng có thể cảnh báo nhầm vì exe khởi chạy PowerShell.

**Cài im lặng (nhiều máy):** `LAWindows.exe /S` cài hoặc nâng cấp mà không mở giao diện, mã thoát 0 là xong. Gỡ ở **Cài đặt Windows › Ứng dụng › LAWindows**, hoặc im lặng: `powershell -ExecutionPolicy Bypass -File "C:\Program Files\LAWindows\LAWindows-Setup.ps1" -Uninstall -Silent`.

**Cách 2 – thư mục:** tải `LAWindows.zip`, giải nén, nhấp đúp **`Start-LAWindows.cmd`**.

Yêu cầu: Windows 10 hoặc 11, có sẵn Windows PowerShell 5.1 và .NET Framework 4.5 trở lên (Windows 10/11 đều có).

## Các trang

| Trang | Tab con | Chức năng |
|---|---|---|
| 🏠 **Tổng quan** | Tổng quan · Sức khỏe máy · Báo cáo chi tiết | CPU / RAM / GPU trực tiếp; hãng, model, bo mạch, serial (nút chép), BIOS, **Tìm driver** (Dell, Lenovo theo serial; hãng khác theo model); hệ điều hành, ngày cài, thời gian đã bật (tính đúng cả khi bật Fast Startup); card mạng (Kết nối / Ngắt, IP); ổ cứng và từng phân vùng. Điểm máy 0–100 kèm gợi ý và nút **Đi tới**; **Tối ưu 1 chạm** dọn các mục rác chọn sẵn, xóa cache DNS, thu gọn RAM. Báo cáo chi tiết: sức khỏe SSD/HDD, độ chai pin, gợi ý nâng cấp, lưu ra file. |
| 🧹 **Dọn dẹp** | Dọn rác · Dung lượng · File trùng & lớn · Lối tắt & mục hỏng · Windows & driver cũ | 37 mục rác, luôn **Quét** xem trước rồi mới **Dọn dẹp**; lên lịch dọn tự động. Xem thư mục chiếm chỗ. Tìm file trùng **theo nội dung**, file lớn, thư mục build của dự án lập trình cũ. Lối tắt và mục gỡ cài đặt hỏng. Bản driver cũ Windows giữ lại (thường 1–5 GB), kho WinSxS và Windows.old. |
| ⚡ **Tối ưu** | Tự động · Tinh chỉnh · Khởi động · Dịch vụ & Windows Update · Tiến trình | **Tự động:** chọn gói, xem từng bước, bỏ tick bước không muốn rồi bấm **Bắt đầu** (tự tạo điểm khôi phục, cần quyền Administrator). **Tinh chỉnh:** 35 mục lọc theo nhóm, trạng thái *Đã áp dụng / Chưa / Một phần*, hoàn tác từng mục. Chương trình chạy cùng Windows; tắt / khôi phục dịch vụ ít dùng, tạm dừng Windows Update; chương trình ngốn RAM/CPU hoặc bị treo. |
| 📚 **Thư viện phần mềm** | Thư viện phần mềm · Thành phần Windows · Cập nhật phần mềm · Gỡ ứng dụng | 61 phần mềm chia 11 nhóm, nhãn **Đã cài**, nút **Cài / Cài lại** từng dòng hoặc tick nhiều rồi **Cài đặt (N)**; muốn thêm phần mềm, sửa `data/apps.json`. Windows 10 cũ không dùng được winget vẫn cài được: LAWindows tải bộ cài gốc theo kho manifest winget và kiểm tra SHA-256. **Thành phần Windows**: kiểm tra và cài Visual C++ 2008–2022, .NET Framework 4.8, WebView2, DirectX 9.0c, .NET Desktop Runtime 8, winget. Cập nhật phần mềm đã cài qua winget. Gỡ hàng loạt, gỡ im lặng, gợi ý bloatware, tự quét phần sót (thư mục, registry, lối tắt, dịch vụ, tác vụ). |
| 🔧 **Sửa lỗi** | Hệ thống · Thiết bị & driver · Mạng · Máy in | Windows Update kẹt, phím PrintScreen, Microsoft Store, biểu tượng, âm thanh, sai giờ, ô tìm kiếm Start, DISM + SFC, chkdsk. **Thiết bị & driver:** liệt kê thiết bị thiếu driver, lỗi hoặc đang bị tắt kèm cách sửa, tìm trong kho driver Microsoft theo mã phần cứng. **Mạng:** IP / cổng / DNS của card đang dùng, **Kiểm tra Internet** từng bước, **đổi DNS**, làm mới IP, đặt lại mạng. **Máy in:** **Quét & Sửa** (Print Spooler, mạng Private, tường lửa, RPC, SMB, Point and Print), tra **mã lỗi**, nhật ký; **Tiện ích**: xóa hàng đợi in, quyền thư mục Spooler, Print Management, Credential, chia sẻ tất cả máy in, kết nối máy in chia sẻ theo tên máy / IP, tạo cổng Local Port rồi mở Add Printer Wizard. Mục hạ bảo mật có ⚠, không chọn sẵn, hoàn tác được. |
| 🛠 **Sao lưu & khôi phục** | – | Điểm khôi phục, xuất / nhập cấu hình, sao lưu / khôi phục **driver** và **mật khẩu Wi-Fi**. |
| ⚙️ **Thiết lập** | Định danh · Tài khoản · Cá nhân hóa · Pin & Nguồn · Bản quyền | Đổi tên máy, mô tả, Workgroup. Quản lý tài khoản cục bộ (thêm, quyền Admin, khóa, mật khẩu, xóa). Chế độ màu Windows, biểu tượng màn hình. Pin, độ chai, báo cáo pin, chế độ nguồn, Fast Startup, ngủ đông, thời gian ngủ. **Trạng thái kích hoạt Windows / Office / Visio / Project**, diệt virus, phần mềm thương mại đã cài; kích hoạt bằng key hoặc key BIOS, dọn kích hoạt. |
| 📝 **Nhật ký** | | Mọi thao tác được ghi lại. |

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

## Ngôn ngữ (Tiếng Việt / English)

Mặc định tiếng Việt. Đổi bằng nút gạt **VI / EN** ở thanh bên (dưới ô quyền Administrator, cạnh nút gạt Sáng / Tối) hoặc ở **Giới thiệu › Ngôn ngữ**; LAWindows mở lại để áp dụng.

Tiếng Việt là ngôn ngữ gốc trong mã. Bản dịch nằm ở `data/lang/en.json` (mỗi dòng `"chuỗi tiếng Việt": "bản tiếng Anh"`, chuỗi có biến dùng `{0}`, `{1}`…) và được dịch lúc hiển thị, nên logic chương trình không đổi. Sau khi thêm hoặc sửa chữ trong mã, chạy:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\Update-TWLangKeys.ps1
```

Công cụ thêm chuỗi mới (giá trị rỗng = chưa dịch, hiện tiếng Việt), bỏ chuỗi không còn dùng và báo số chuỗi còn thiếu. Kiểm tra giao diện tiếng Anh: đặt `LAWINDOWS_LANG=en` và `LAWINDOWS_I18N_QA=1` rồi chạy `-RenderTo`; chữ tiếng Việt còn sót được ghi ra `<tên>-vi.txt`.

## Tự cập nhật từ GitHub

Mỗi ngày, lần đầu mở LAWindows, chương trình hỏi GitHub (chạy nền, không làm chậm) xem có bản mới không. Nếu có, nút xanh **⬆ Có bản mới** hiện ở góc trên. Bấm vào để xem ghi chú phiên bản và chọn:

- **Yes:** tải `LAWindows.zip` của bản đó, kiểm tra mã SHA-256 với file `SHA256SUMS.txt` cùng bản phát hành, thay file chương trình rồi tự mở lại.
- **No:** bỏ qua bản này.
- **Cancel:** để sau.

Có thể kiểm tra thủ công hoặc tắt tự kiểm tra ở trang **Giới thiệu**. Kho GitHub được ghi trong `data/update.json`.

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

Sao lưu và nhật ký nằm ở `%LOCALAPPDATA%\LAWindows\` (trang Nhật ký có nút **Mở thư mục nhật ký & sao lưu**). Muốn khôi phục một khóa registry, nhấp đúp file `.reg` tương ứng.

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
├─ LAWindows-Setup.ps1        # ghi mục "Ứng dụng đã cài" và gỡ LAWindows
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
│  ├─ Install.ps1           # mục trong danh sách ứng dụng của Windows, gỡ sạch LAWindows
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
│  ├─ PrinterTools.ps1      # tiện ích máy in: quyền Spooler, chia sẻ, Local Port, credential
│  ├─ Dashboard.ps1         # thông tin máy, CPU / RAM / GPU trực tiếp, trang tải driver
│  ├─ Network.ps1           # trạng thái mạng, kiểm tra Internet, đổi DNS
│  ├─ Presets.ps1           # gói tối ưu tự động
│  ├─ Setup.ps1             # trang Thiết lập: bản quyền, định danh, tài khoản, cá nhân hóa, pin & nguồn
│  ├─ DirectInstall.ps1     # cài phần mềm không cần winget (đọc manifest winget-pkgs)
│  ├─ Prereqs.ps1           # thành phần Windows: Visual C++, .NET, WebView2, DirectX
│  ├─ Stats.ps1             # thống kê ẩn danh số máy đang dùng (tắt được ở Giới thiệu)
│  ├─ Backup.ps1            # sao lưu driver, hồ sơ Wi-Fi
│  ├─ Projects.ps1          # thư mục build của dự án lập trình cũ
│  └─ Updater.ps1           # tự cập nhật từ GitHub Releases
├─ data/
│  ├─ cleaners.json         # định nghĩa các mục dọn rác (thêm mục mới tại đây)
│  ├─ tweaks.json           # định nghĩa tinh chỉnh (registry, dịch vụ, giá trị mặc định)
│  ├─ bloatware.json        # danh sách ứng dụng Store gợi ý gỡ và danh sách được bảo vệ
│  ├─ apps.json             # danh mục phần mềm để cài (ID winget)
│  ├─ services.json         # dịch vụ ít dùng có thể tắt
│  ├─ printfix.json         # mục sửa lỗi máy in và bảng mã lỗi → cách sửa
│  ├─ presets.json          # các gói tối ưu tự động (bước tham chiếu id trong tweaks.json / cleaners.json)
│  └─ update.json           # kho GitHub dùng để tự cập nhật
├─ server/lawstats/        # nơi nhận thống kê ẩn danh (Python + SQLite, chạy trên server Oracle sau Caddy)
├─ tools/New-WingetManifest.ps1  # tạo manifest winget cho bản đã phát hành
├─ tests/Test-Install.ps1     # thử cài/gỡ im lặng thật, chỉ chạy trên máy ảo hoặc GitHub Actions
└─ tests/Test-LAWindows.ps1   # kiểm thử: trên máy thật chỉ đọc, thao tác xóa chạy trong sandbox
```

Muốn thêm mục dọn rác hoặc tinh chỉnh, chỉ cần sửa file JSON trong `data/`, không phải sửa code.

## Kiểm thử

```powershell
powershell -ExecutionPolicy Bypass -File tests\Test-LAWindows.ps1 -Verbose
```

## Quyền riêng tư

Lần đầu mở, LAWindows hỏi trước khi gửi thống kê ẩn danh. Chi tiết ở [PRIVACY.md](PRIVACY.md).

## Chính sách ký số (Code signing policy)

LAWindows đang xin ký số miễn phí do [SignPath.io](https://signpath.io) cung cấp, chứng chỉ của [SignPath Foundation](https://signpath.org). Các bản hiện tại chưa được ký. Chi tiết ở [CODE_SIGNING.md](CODE_SIGNING.md).

## ⚖️ Giấy phép

- **Mã nguồn**: [MIT](LICENSE) — tự do dùng, sửa, phân phối, chỉ cần giữ ghi công.
- **Tên và logo LAWindows / Linh Anh Digital** là dấu hiệu nhận diện của Linh Anh Digital, không thuộc giấy phép MIT: không dùng để giới thiệu sản phẩm khác như thể do Linh Anh Digital làm ra.

---

Ý tưởng & phát triển: **Linh Anh Digital** · [linhanhdigital.com](https://linhanhdigital.com) · 📞 0328 083 886 · ✉️ hotro@linhanhdigital.com
