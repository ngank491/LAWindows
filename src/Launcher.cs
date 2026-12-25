// LAWindows.exe - trinh khoi chay mot file.
// Ben trong chua toan bo chuong trinh (app.zip). Lan dau chay (hoac khi exe moi hon ban da cai), giai nen vao
// C:\Program Files\LAWindows (chi admin sua duoc), tao loi tat trong Start Menu, roi mo giao dien.
// LAWindows.exe /S : cai (hoac nang cap) im lang, khong mo giao dien; ma thoat 0 = xong, 1 = loi. Dung cho winget, Store, trien khai nhieu may.
// Bien dich bang csc co san trong Windows (C# 5) - xem build.ps1.
using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Windows.Forms;

// Thong tin phien ban (ten, cong ty, ban quyen) nam trong BuildInfo.cs do build.ps1 tao ra.

namespace LAWindows {
    static class Launcher {
        [STAThread]
        static int Main(string[] args) {
            bool silent = HasArg(args, "/S") || HasArg(args, "/silent") || HasArg(args, "--silent");
            try {
#if TESTMODE
                // Ban kiem thu (khong phat hanh): giai nen vao thu muc chi dinh, khong tao loi tat, khong mo giao dien.
                string target = args[0];
#else
                string target = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), "LAWindows");
#endif
                bool repair = HasArg(args, "--repair");
                Version embedded = new Version(BuildInfo.Version);
                Version installed = ReadVersion(Path.Combine(target, "version.txt"));
                if (repair || installed == null || embedded > installed || !File.Exists(Path.Combine(target, "LAWindows.ps1"))) {
                    Extract(target);
                    CopySelf(target);
#if !TESTMODE
                    CreateShortcut(target);
#endif
                }
#if TESTMODE
                return 0;
#endif
                if (silent) return RunSetup(target);
                string ps = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System), @"WindowsPowerShell\v1.0\powershell.exe");
                var psi = new ProcessStartInfo(ps, "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File \"" + Path.Combine(target, "LAWindows.ps1") + "\" -NoElevate");
                psi.UseShellExecute = false; psi.CreateNoWindow = true; psi.WorkingDirectory = target;
                Process.Start(psi);
                return 0;
            } catch (Exception ex) {
                if (silent) { Console.Error.WriteLine(ex.Message); return 1; }
                MessageBox.Show("Không khởi động được LAWindows:\n" + ex.Message, "LAWindows", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return 1;
            }
        }

        static bool HasArg(string[] args, string name) {
            return Array.Exists(args, delegate (string a) { return a.Equals(name, StringComparison.OrdinalIgnoreCase); });
        }

        // Ghi muc LAWindows vao danh sach ung dung cua Windows (LAWindows-Setup.ps1 -Register)
        static int RunSetup(string target) {
            string ps = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System), @"WindowsPowerShell\v1.0\powershell.exe");
            var psi = new ProcessStartInfo(ps, "-NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"" + Path.Combine(target, "LAWindows-Setup.ps1") + "\" -Register");
            psi.UseShellExecute = false; psi.CreateNoWindow = true; psi.WorkingDirectory = target;
            using (var p = Process.Start(psi)) {
                if (!p.WaitForExit(120000)) { try { p.Kill(); } catch { } return 1; }
                return p.ExitCode == 0 ? 0 : 1;
            }
        }

        static Version ReadVersion(string file) {
            try { return File.Exists(file) ? new Version(File.ReadAllText(file).Trim()) : null; } catch { return null; }
        }

        static void Extract(string target) {
            Directory.CreateDirectory(target);
            // Thay han lib va data de khong con file cu; giu file cua nguoi dung o thu muc goc (vd schedule-profile.json)
            foreach (var sub in new[] { "lib", "data" }) {
                string d = Path.Combine(target, sub);
                if (Directory.Exists(d)) Directory.Delete(d, true);
            }
            string root = Path.GetFullPath(target).TrimEnd('\\') + "\\";
            using (var s = Assembly.GetExecutingAssembly().GetManifestResourceStream("app.zip"))
            using (var zip = new ZipArchive(s, ZipArchiveMode.Read)) {
                foreach (var e in zip.Entries) {
                    string dest = Path.GetFullPath(Path.Combine(target, e.FullName.Replace('/', '\\')));
                    if (!dest.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue; // chong "zip slip"
                    if (e.FullName.EndsWith("/") || e.Name.Length == 0) { Directory.CreateDirectory(dest); continue; }
                    Directory.CreateDirectory(Path.GetDirectoryName(dest));
                    try {
                        using (var input = e.Open())
                        using (var output = new FileStream(dest, FileMode.Create, FileAccess.Write)) { input.CopyTo(output); }
                    } catch (IOException) {
                        if (!File.Exists(dest)) throw; // file dang mo (DLL cung ten = cung noi dung) thi bo qua
                    }
                }
            }
        }

        static void CopySelf(string target) {
            try {
                string self = Assembly.GetExecutingAssembly().Location;
                string dest = Path.Combine(target, "LAWindows.exe");
                if (!string.Equals(Path.GetFullPath(self), Path.GetFullPath(dest), StringComparison.OrdinalIgnoreCase)) File.Copy(self, dest, true);
            } catch { }
        }

        static void CreateShortcut(string target) {
            try {
                string lnk = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonPrograms), "LAWindows.lnk");
                Type t = Type.GetTypeFromProgID("WScript.Shell");
                object shell = Activator.CreateInstance(t);
                object sc = t.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { lnk });
                Type st = sc.GetType();
                st.InvokeMember("TargetPath", BindingFlags.SetProperty, null, sc, new object[] { Path.Combine(target, "LAWindows.exe") });
                st.InvokeMember("WorkingDirectory", BindingFlags.SetProperty, null, sc, new object[] { target });
                st.InvokeMember("Description", BindingFlags.SetProperty, null, sc, new object[] { "LAWindows – Dọn dẹp và tối ưu Windows · Linh Anh Digital" });
                st.InvokeMember("Save", BindingFlags.InvokeMethod, null, sc, null);
            } catch { }
        }
    }
}
