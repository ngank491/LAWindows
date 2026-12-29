// LAWindows Core - phan loi chay nhanh (duyet file, xoa, tinh dung luong, tim file trung, tai ve).
// Viet theo cu phap C# 5 de bien dich duoc bang csc co san trong Windows (.NET Framework 4.x).
// Moi tac vu nang chay tren luong nen (do uu tien thap hon binh thuong) de giao dien khong bi do va may yeu van dung duoc.
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Threading;

namespace LAWindows {
    // ===== Da ngon ngu =====
    // Van ban goc trong ma nguon la tieng Viet. Khi chon tieng Anh, moi chuoi hien len man hinh di qua I18n.T:
    // tim nguyen cau; neu khong co thi tim theo mau co cho trong {0} {1}... (vd "Da cai {0}/{1} phan mem");
    // khong co nua thi dich tung dong. Logic ben trong (so sanh trang thai...) van dung chuoi tieng Viet.
    public static class I18n {
        public static bool On;
        public static bool Track;                       // ghi lai chuoi tieng Viet chua dich (kiem thu)
        public static readonly HashSet<string> Misses = new HashSet<string>(StringComparer.Ordinal);
        static readonly Dictionary<string, string> exact = new Dictionary<string, string>(StringComparer.Ordinal);
        class Tpl { public System.Text.RegularExpressions.Regex Re; public string Out; public int Lit; public string Anchor; }
        static readonly List<Tpl> mid = new List<Tpl>();   // mau co cho trong o ca hai dau: loc bang doan chu dai nhat
        static readonly Dictionary<string, List<Tpl>> byPrefix = new Dictionary<string, List<Tpl>>(StringComparer.Ordinal);
        static readonly Dictionary<string, List<Tpl>> bySuffix = new Dictionary<string, List<Tpl>>(StringComparer.Ordinal);
        static readonly Dictionary<string, string> cache = new Dictionary<string, string>(StringComparer.Ordinal);
        static readonly object gate = new object();
        static readonly System.Text.RegularExpressions.Regex ph = new System.Text.RegularExpressions.Regex(@"\{\{|\}\}|\{(\d+)(?:[,:][^}]*)?\}");
        const int Key = 3;

        public static int Count { get { return exact.Count; } }
        public static void Clear() { lock (gate) { exact.Clear(); byPrefix.Clear(); bySuffix.Clear(); mid.Clear(); cache.Clear(); Misses.Clear(); } }

        const string Edge = " \t:.,;–-·…";
        public static void Add(string key, string value) {
            if (string.IsNullOrEmpty(key) || string.IsNullOrEmpty(value)) return;
            AddOne(key, value);
            // Ban rut gon (bo dau cau / dau noi o hai dau) de khop manh ghep: ", du lieu moi" -> "du lieu moi"
            string k2 = key.Trim(Edge.ToCharArray()), v2 = value.Trim(Edge.ToCharArray());
            if (k2.Length >= 2 && k2 != key && v2.Length > 0 && key.IndexOf('{') < 0) lock (gate) { if (!exact.ContainsKey(k2)) AddOne(k2, v2); }
        }
        static void AddOne(string key, string value) {
            lock (gate) {
                exact[key] = value;
                if (!ph.IsMatch(key) || key.IndexOf('{') < 0) return;
                // Mau: phan chu thuong -> khop nguyen van, cho trong -> (.*?)
                var re = new StringBuilder("^"); int last = 0, lit = 0, holes = 0; string prefix = null, suffix = "", anchor = "";
                foreach (System.Text.RegularExpressions.Match m in ph.Matches(key)) {
                    string t = key.Substring(last, m.Index - last);
                    re.Append(System.Text.RegularExpressions.Regex.Escape(t)); lit += t.Length; if (t.Length > anchor.Length) anchor = t;
                    if (m.Value == "{{" || m.Value == "}}") { re.Append(System.Text.RegularExpressions.Regex.Escape(m.Value.Substring(1))); lit++; }
                    else { if (prefix == null) prefix = key.Substring(0, m.Index).Replace("{{", "{"); re.Append("(?<g" + m.Groups[1].Value + ">.*?)"); holes++; }
                    last = m.Index + m.Length;
                }
                suffix = key.Substring(last); if (suffix.Length > anchor.Length) anchor = suffix; re.Append(System.Text.RegularExpressions.Regex.Escape(suffix)).Append("$"); lit += suffix.Length;
                if (holes == 0) return;
                if (anchor.Trim().Length < 2) return;   // mau qua chung ("{0} ({1})") de khop nham
                var tpl = new Tpl { Re = new System.Text.RegularExpressions.Regex(re.ToString(), System.Text.RegularExpressions.RegexOptions.Singleline), Out = value, Lit = lit, Anchor = anchor };
                if (prefix != null && prefix.Length >= Key) Put(byPrefix, prefix.Substring(0, Key), tpl);
                else if (suffix.Length >= Key) Put(bySuffix, suffix.Substring(suffix.Length - Key), tpl);
                else mid.Add(tpl);
            }
        }
        static void Put(Dictionary<string, List<Tpl>> d, string k, Tpl t) { List<Tpl> l; if (!d.TryGetValue(k, out l)) d[k] = l = new List<Tpl>(); l.Add(t); }

        static bool HasVi(string s) {
            foreach (char c in s) {
                if (c == 'đ' || c == 'Đ') return true;
                if (c >= 'À' && c <= 'ỹ' && "ÀÁÂÃÈÉÊÌÍÒÓÔÕÙÚÝàáâãèéêìíòóôõùúýĂăĨĩŨũƠơƯư".IndexOf(c) >= 0) return true;
                if (c >= 'Ạ' && c <= 'ỹ') return true;
            }
            return false;
        }

        public static string T(string s) { return T(s, 0); }
        static string T(string s, int depth) { return T(s, depth, false); }
        static string T(string s, int depth, bool quiet) {
            if (!On || string.IsNullOrEmpty(s)) return s;
            string r;
            if (!HasVi(s)) { lock (gate) { return exact.TryGetValue(s, out r) ? r : s; } }   // tu khong dau ("Cao"): chi tra tu dien
            lock (gate) { if (cache.TryGetValue(s, out r)) return r; }
            r = Lookup(s, depth);
            if (r == null) {
                // Giu khoang trang / ky hieu dau dong / dau cuoi cau, dich phan giua (thu bo dau, bo cuoi, ca hai)
                int a = 0, b = s.Length;
                while (a < b && (char.IsWhiteSpace(s[a]) || "•-–*·⚠✓✔⬆→★".IndexOf(s[a]) >= 0)) a++;
                while (b > a && (char.IsWhiteSpace(s[b - 1]) || ":.…★⚠".IndexOf(s[b - 1]) >= 0)) b--;
                if (a > 0 && a < s.Length) { string m1 = Lookup(s.Substring(a), depth); if (m1 != null) r = s.Substring(0, a) + m1; }
                if (r == null && b < s.Length && b > 0) { string m2 = Lookup(s.Substring(0, b), depth); if (m2 != null) r = m2 + s.Substring(b); }
                if (r == null && (a > 0 || b < s.Length) && b > a) { string m3 = Lookup(s.Substring(a, b - a), depth); if (m3 != null) r = s.Substring(0, a) + m3 + s.Substring(b); }
            }
            if (r == null && s.IndexOf('\n') >= 0 && depth < 6) {
                var parts = s.Split('\n'); bool any = false;
                for (int i = 0; i < parts.Length; i++) { string cr = parts[i].EndsWith("\r") ? "\r" : ""; string line = cr.Length > 0 ? parts[i].Substring(0, parts[i].Length - 1) : parts[i]; string t = T(line, depth + 1); if (t != line) any = true; parts[i] = t + cr; }
                if (any) r = string.Join("\n", parts);
            }
            if (r == null && depth < 6 && !quiet) r = Split(s, depth);   // trong cho trong cua mau: khong ghep tung manh
            if (r == null) { if (Track && depth == 0 && !quiet) lock (gate) Misses.Add(s); r = s; }
            if (r != s || (!quiet && depth == 0)) lock (gate) { if (cache.Count > 20000) cache.Clear(); cache[s] = r; }
            return r;
        }
        // Chuoi ghep luc chay ("Ten (12)", "Nhan: gia tri", "a · b", "a; b"): dich tung manh
        static readonly string[] seps = { " · ", "; ", ": ", " – ", " = ", " (", ", ", " / " };
        static string Split(string s, int depth) {
            foreach (string sep in seps) {
                int i = s.IndexOf(sep, StringComparison.Ordinal);
                if (i <= 0) continue;
                int cut = sep == " (" ? i + 1 : i + sep.Length;
                string left = s.Substring(0, i), mids = s.Substring(i, cut - i), right = s.Substring(cut);
                string tl = T(left, depth + 1), tr = T(right, depth + 1);
                if (tl != left || tr != right) return tl + mids + tr;
            }
            return null;
        }
        static bool Ok(string src, string res) { return res != src || !HasVi(src); }
        static string Lookup(string s, int depth) {
            string r;
            lock (gate) { if (exact.TryGetValue(s, out r)) return r; }
            if (s.Length < Key) return null;
            List<Tpl> l1 = null, l2 = null;
            lock (gate) { byPrefix.TryGetValue(s.Substring(0, Key), out l1); bySuffix.TryGetValue(s.Substring(s.Length - Key), out l2); }
            var cands = new List<KeyValuePair<Tpl, System.Text.RegularExpressions.Match>>();
            lock (gate) {
                foreach (var l in new[] { l1, l2, mid }) {
                    if (l == null) continue;
                    foreach (var t in l) {
                        if (l == mid && s.IndexOf(t.Anchor, StringComparison.Ordinal) < 0) continue;
                        var m = t.Re.Match(s);
                        if (m.Success) cands.Add(new KeyValuePair<Tpl, System.Text.RegularExpressions.Match>(t, m));
                    }
                }
            }
            cands.Sort((x, y) => y.Key.Lit.CompareTo(x.Key.Lit));
            if (depth > 8) return null;
            // Mau dai nhat thang; bo mau neu manh tieng Viet trong cho trong khong dich duoc ("{0} phut" khong nuot ca cau)
            foreach (var c in cands) {
                var mm = c.Value; bool bad = false;
                string res = ph.Replace(c.Key.Out, delegate (System.Text.RegularExpressions.Match m) {
                    if (m.Value == "{{") return "{"; if (m.Value == "}}") return "}";
                    var g = mm.Groups["g" + m.Groups[1].Value];
                    if (!g.Success) return m.Value;
                    string tv = T(g.Value, depth + 1, true);
                    if (!Ok(g.Value, tv)) bad = true;
                    return tv;
                });
                if (!bad) return res;
            }
            return null;
        }
        // Doc file dich dang {"khoa": "gia tri", ...} (phan biet hoa thuong; ConvertFrom-Json cua PowerShell thi khong)
        public static Dictionary<string, string> ReadMap(string path) {
            var d = new Dictionary<string, string>(StringComparer.Ordinal);
            string t = File.ReadAllText(path, Encoding.UTF8); int i = 0;
            Ws(t, ref i); if (i >= t.Length || t[i] != '{') throw new FormatException("JSON: thieu {");
            i++; Ws(t, ref i);
            if (i < t.Length && t[i] == '}') return d;
            while (true) {
                string k = Str(t, ref i); Ws(t, ref i);
                if (i >= t.Length || t[i] != ':') throw new FormatException("JSON: thieu : o vi tri " + i);
                i++; Ws(t, ref i);
                string v = Str(t, ref i); d[k] = v; Ws(t, ref i);
                if (i < t.Length && t[i] == ',') { i++; Ws(t, ref i); continue; }
                if (i < t.Length && t[i] == '}') return d;
                throw new FormatException("JSON: loi o vi tri " + i);
            }
        }
        public static int LoadFile(string path) {
            var d = ReadMap(path); int n = 0;
            foreach (var kv in d) if (!string.IsNullOrEmpty(kv.Value)) { Add(kv.Key, kv.Value); n++; }
            return n;
        }
        static void Ws(string t, ref int i) { while (i < t.Length && char.IsWhiteSpace(t[i])) i++; }
        static string Str(string t, ref int i) {
            if (i >= t.Length || t[i] != '"') throw new FormatException("JSON: can chuoi o vi tri " + i);
            var sb = new StringBuilder(); i++;
            while (i < t.Length && t[i] != '"') {
                char c = t[i++];
                if (c != '\\') { sb.Append(c); continue; }
                char e = t[i++];
                switch (e) {
                    case 'n': sb.Append('\n'); break; case 'r': sb.Append('\r'); break; case 't': sb.Append('\t'); break;
                    case 'b': sb.Append('\b'); break; case 'f': sb.Append('\f'); break;
                    case 'u': sb.Append((char)System.Convert.ToInt32(t.Substring(i, 4), 16)); i += 4; break;
                    default: sb.Append(e); break;
                }
            }
            i++; return sb.ToString();
        }
        public static string[] GetMisses() { lock (gate) { var a = new string[Misses.Count]; Misses.CopyTo(a); return a; } }
    }

    // Dich chuoi hien thi qua Binding trong giao dien (vd cot Trang thai cua bang)
    public class TrConverter : System.Windows.Data.IValueConverter {
        public static readonly TrConverter Instance = new TrConverter();
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            var s = value as string; return s != null ? I18n.T(s) : value;
        }
        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) { return value; }
    }

    public class TWRow : INotifyPropertyChanged {
        public event PropertyChangedEventHandler PropertyChanged;
        protected void OnPC(string name) { var h = PropertyChanged; if (h != null) h(this, new PropertyChangedEventArgs(name)); }

        private bool _selected; public bool Selected { get { return _selected; } set { _selected = value; OnPC("Selected"); } }
        private string _status; public string Status { get { return _status; } set { _status = value; OnPC("Status"); } }
        private string _name; public string Name { get { return _name; } set { _name = value; OnPC("Name"); } }
        private string _group; public string Group { get { return _group; } set { _group = value; OnPC("Group"); } }
        private string _description; public string Description { get { return _description; } set { _description = value; OnPC("Description"); } }
        private string _publisher; public string Publisher { get { return _publisher; } set { _publisher = value; OnPC("Publisher"); } }
        private string _version; public string Version { get { return _version; } set { _version = value; OnPC("Version"); } }
        private string _kind; public string Kind { get { return _kind; } set { _kind = value; OnPC("Kind"); } }
        private string _path; public string Path { get { return _path; } set { _path = value; OnPC("Path"); } }
        private string _extra; public string Extra { get { return _extra; } set { _extra = value; OnPC("Extra"); } }
        private long _size; public long Size { get { return _size; } set { _size = value; OnPC("Size"); OnPC("SizeText"); } }
        private long _count; public long Count { get { return _count; } set { _count = value; OnPC("Count"); OnPC("CountText"); } }
        public string CountText { get { return _hasSize ? _count.ToString("N0") : ""; } }
        private bool _hasSize; public bool HasSize { get { return _hasSize; } set { _hasSize = value; OnPC("SizeText"); OnPC("CountText"); } }
        public string SizeText { get { return _hasSize ? FormatSize(_size) : ""; } }
        public double SortKey { get; set; }   // so de sap xep cot hien chu (%, ngay)
        public object Tag { get; set; }
        public object Tag2 { get; set; }

        public static string FormatSize(long b) {
            if (b >= 1073741824L) return (b / 1073741824.0).ToString("N2") + " GB";
            if (b >= 1048576L) return (b / 1048576.0).ToString("N1") + " MB";
            if (b >= 1024L) return (b / 1024.0).ToString("N0") + " KB";
            return b.ToString() + " B";
        }
    }

    public static class Native {
        // Thanh tac vu: dat ma ung dung rieng de Windows hien bieu tuong LAWindows (khong phai bieu tuong powershell.exe)
        // va ghim vao thanh tac vu thi mo lai bang LAWindows.exe.
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SetCurrentProcessExplicitAppUserModelID(string id);
        [StructLayout(LayoutKind.Sequential, Pack = 4)] struct PROPERTYKEY { public Guid fmtid; public uint pid; }
        [StructLayout(LayoutKind.Sequential)] struct PROPVARIANT { public ushort vt, r1, r2, r3; public IntPtr p; public IntPtr p2; }
        [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
        interface IPropertyStore {
            [PreserveSig] int GetCount(out uint count);
            [PreserveSig] int GetAt(uint i, out PROPERTYKEY key);
            [PreserveSig] int GetValue(ref PROPERTYKEY key, out PROPVARIANT pv);
            [PreserveSig] int SetValue(ref PROPERTYKEY key, ref PROPVARIANT pv);
            [PreserveSig] int Commit();
        }
        [DllImport("shell32.dll")] static extern int SHGetPropertyStoreForWindow(IntPtr hwnd, ref Guid riid, out IPropertyStore store);
        static readonly Guid AumFmt = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3");
        static void SetProp(IPropertyStore st, uint pid, string value) {
            var key = new PROPERTYKEY { fmtid = AumFmt, pid = pid };
            var pv = new PROPVARIANT { vt = 31, p = Marshal.StringToCoTaskMemUni(value) }; // VT_LPWSTR
            try { st.SetValue(ref key, ref pv); } finally { Marshal.FreeCoTaskMem(pv.p); }
        }
        [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)] static extern int SHLoadIndirectString(string src, StringBuilder buf, uint len, IntPtr reserved);
        // Doc ten hien thi dang "@{goi?ms-resource://...}" cua ung dung Store; null neu khong doc duoc
        public static string IndirectString(string src) {
            try { var sb = new StringBuilder(512); return SHLoadIndirectString(src, sb, (uint)sb.Capacity, IntPtr.Zero) == 0 && sb.Length > 0 ? sb.ToString() : null; } catch { return null; }
        }
        public static void SetProcessAppId(string id) { try { SetCurrentProcessExplicitAppUserModelID(id); } catch { } }
        public static void SetWindowAppId(IntPtr hwnd, string id, string relaunchCommand, string iconPath, string displayName) {
            try {
                Guid iid = typeof(IPropertyStore).GUID; IPropertyStore st;
                if (SHGetPropertyStoreForWindow(hwnd, ref iid, out st) != 0 || st == null) return;
                try {
                    if (!String.IsNullOrEmpty(relaunchCommand)) {
                        SetProp(st, 2, relaunchCommand);                 // RelaunchCommand
                        SetProp(st, 3, iconPath);                        // RelaunchIconResource
                        SetProp(st, 4, displayName);                     // RelaunchDisplayNameResource
                    }
                    SetProp(st, 5, id);                                  // ID
                    st.Commit();
                } finally { Marshal.ReleaseComObject(st); }
            } catch { }
        }
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct SHFILEOPSTRUCT {
            public IntPtr hwnd; public uint wFunc;
            [MarshalAs(UnmanagedType.LPWStr)] public string pFrom;
            [MarshalAs(UnmanagedType.LPWStr)] public string pTo;
            public ushort fFlags; public bool fAnyOperationsAborted; public IntPtr hNameMappings;
            [MarshalAs(UnmanagedType.LPWStr)] public string lpszProgressTitle;
        }
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHFileOperation(ref SHFILEOPSTRUCT op);

        [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int value, int size);
        // Thanh tieu de toi (Windows 10 20H1+ / 11) va mau thanh tieu de (Windows 11, COLORREF 0x00BBGGRR). Bo qua neu Windows khong ho tro.
        public static void DarkTitleBar(IntPtr hwnd, int captionColor) {
            int on = 1;
            if (DwmSetWindowAttribute(hwnd, 20, ref on, 4) != 0) DwmSetWindowAttribute(hwnd, 19, ref on, 4);
            if (captionColor >= 0) DwmSetWindowAttribute(hwnd, 35, ref captionColor, 4);
        }

        // Chuyen file/thu muc vao Thung rac, khong hien hop thoai.
        public static int Recycle(string path) { return Recycle(path, false); }
        // warnIfPermanent: neu file qua lon khong vao duoc Thung rac, Windows se hoi truoc khi xoa vinh vien.
        public static int Recycle(string path, bool warnIfPermanent) {
            var op = new SHFILEOPSTRUCT();
            op.wFunc = 3; // FO_DELETE
            op.pFrom = path + "\0\0";
            op.fFlags = 0x0040 | 0x0010 | 0x0400 | 0x0004; // ALLOWUNDO | NOCONFIRMATION | NOERRORUI | SILENT
            if (warnIfPermanent) op.fFlags = (ushort)(op.fFlags | 0x4000); // WANTNUKEWARNING
            return SHFileOperation(ref op);
        }

        [StructLayout(LayoutKind.Sequential)]
        public struct SHQUERYRBINFO { public int cbSize; public long i64Size; public long i64NumItems; }
        [StructLayout(LayoutKind.Sequential, Pack = 1)]
        struct SHQUERYRBINFO32 { public int cbSize; public long i64Size; public long i64NumItems; }
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHQueryRecycleBin(string root, ref SHQUERYRBINFO info);
        [DllImport("shell32.dll", CharSet = CharSet.Unicode, EntryPoint = "SHQueryRecycleBinW")] static extern int SHQueryRecycleBin32(string root, ref SHQUERYRBINFO32 info);
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHEmptyRecycleBin(IntPtr hwnd, string root, uint flags);

        // Dich cua loi tat .lnk (Unicode). WScript.Shell doi chu ngoai bang ma he thong (vd tieng Viet) thanh '?'.
        [ComImport, Guid("00021401-0000-0000-C000-000000000046")] class ShellLink { }
        [ComImport, Guid("000214F9-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
        interface IShellLinkW {
            [PreserveSig] int GetPath([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder file, int max, IntPtr findData, uint flags);
        }
        public static string LinkTarget(string lnk) {
            object o = null;
            try {
                o = new ShellLink();
                ((System.Runtime.InteropServices.ComTypes.IPersistFile)o).Load(lnk, 0);
                var sb = new StringBuilder(1024);
                return ((IShellLinkW)o).GetPath(sb, sb.Capacity, IntPtr.Zero, 0) == 0 ? sb.ToString() : null;
            } catch { return null; }
            finally { if (o != null) Marshal.ReleaseComObject(o); }
        }

        public static long[] QueryRecycleBin() {
            if (IntPtr.Size == 4) {
                var i32 = new SHQUERYRBINFO32();
                i32.cbSize = Marshal.SizeOf(typeof(SHQUERYRBINFO32));
                return SHQueryRecycleBin32(null, ref i32) != 0 ? new long[] { 0, 0 } : new long[] { i32.i64Size, i32.i64NumItems };
            }
            var info = new SHQUERYRBINFO();
            info.cbSize = Marshal.SizeOf(typeof(SHQUERYRBINFO));
            int hr = SHQueryRecycleBin(null, ref info);
            if (hr != 0) return new long[] { 0, 0 };
            return new long[] { info.i64Size, info.i64NumItems };
        }
        public static int EmptyRecycleBin() { return SHEmptyRecycleBin(IntPtr.Zero, null, 7); }

        // ---- Duyet file nhanh bang FindFirstFileEx (khong tao doi tuong FileInfo cho tung file) ----
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        public struct WIN32_FIND_DATA {
            public uint dwFileAttributes;
            public uint ftCreationLow, ftCreationHigh, ftAccessLow, ftAccessHigh, ftWriteLow, ftWriteHigh;
            public uint nFileSizeHigh, nFileSizeLow, dwReserved0, dwReserved1;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string cFileName;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 14)] public string cAlternateFileName;
        }
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern IntPtr FindFirstFileExW(string name, int infoLevel, out WIN32_FIND_DATA data, int searchOp, IntPtr filter, int flags);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern bool FindNextFileW(IntPtr h, out WIN32_FIND_DATA data);
        [DllImport("kernel32.dll")] public static extern bool FindClose(IntPtr h);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern bool DeleteFileW(string path);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern bool RemoveDirectoryW(string path);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern bool SetFileAttributesW(string path, uint attrs);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern uint GetFileAttributesW(string path);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern IntPtr CreateFileW(string name, uint access, uint share, IntPtr sa, uint disposition, uint flags, IntPtr template);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern uint GetFinalPathNameByHandleW(IntPtr h, StringBuilder buf, uint len, uint flags);
        [DllImport("kernel32.dll", SetLastError = true)]
        public static extern bool SetFileInformationByHandle(IntPtr h, int infoClass, byte[] info, uint size);
        [DllImport("kernel32.dll", SetLastError = true)] public static extern bool CloseHandle(IntPtr h);
    }

    // Mot file tim thay; ten thuoc tinh giong FileInfo de ma PowerShell cu van dung duoc.
    public class FileEntry {
        public string FullName { get; set; }
        public long Length { get; set; }
        public DateTime LastWriteTime { get; set; }
        public uint Attributes { get; set; }
        public string Name { get { return Path.GetFileName(FullName); } }
        public string Extension { get { return Path.GetExtension(FullName); } }
        public string DirectoryName { get { return Path.GetDirectoryName(FullName); } }
    }

    public static class FS {
        public const uint ATTR_READONLY = 0x1, ATTR_DIRECTORY = 0x10, ATTR_REPARSE = 0x400;
        public const uint CLOUD_MASK = 0x1000 | 0x40000 | 0x400000; // Offline | RecallOnOpen | RecallOnDataAccess

        // Them tien to \\?\ cho duong dan dai de khong bi gioi han 260 ky tu.
        public static string Long(string p) {
            if (p.StartsWith(@"\\?\")) return p;
            if (p.Length < 240) return p;
            if (p.StartsWith(@"\\")) return @"\\?\UNC\" + p.Substring(2);
            return @"\\?\" + p;
        }

        public static bool Match(string name, string pattern) {
            if (pattern == null || pattern == "*" || pattern == "*.*") return true;
            return Glob(name.ToLowerInvariant(), 0, pattern.ToLowerInvariant(), 0);
        }
        static bool Glob(string s, int si, string p, int pi) {
            int star = -1, mark = 0;
            while (si < s.Length) {
                if (pi < p.Length && (p[pi] == '?' || p[pi] == s[si])) { si++; pi++; }
                else if (pi < p.Length && p[pi] == '*') { star = pi++; mark = si; }
                else if (star >= 0) { pi = star + 1; si = ++mark; }
                else return false;
            }
            while (pi < p.Length && p[pi] == '*') pi++;
            return pi == p.Length;
        }

        public static long ToLong(uint hi, uint lo) { return ((long)hi << 32) | lo; }

        // Reparse point tro sang noi khac (junction, symlink). Thu muc / file OneDrive cung la reparse point nhung khong tro di dau.
        public static bool IsLink(ref Native.WIN32_FIND_DATA d) {
            return (d.dwFileAttributes & ATTR_REPARSE) != 0 && (d.dwReserved0 & 0x20000000) != 0;
        }
        public static bool IsLink(string path) {
            Native.WIN32_FIND_DATA d;
            IntPtr h = Native.FindFirstFileExW(Long(path.TrimEnd('\\')), 1, out d, 0, IntPtr.Zero, 0);
            if (h == new IntPtr(-1)) return false;
            Native.FindClose(h);
            return IsLink(ref d);
        }

        public delegate void FileVisitor(string dir, ref Native.WIN32_FIND_DATA d);

        // Duyet cay thu muc (khong de quy bang stack), khong di theo junction/symlink.
        // skipPrefixes: cac duong dan (ket thuc bang \) can bo qua. Tra ve so thu muc da duyet.
        public static long Walk(string root, bool recurse, string[] skipPrefixes, Job job, FileVisitor onFile) {
            var stack = new Stack<string>();
            stack.Push(root.TrimEnd('\\'));
            long dirs = 0;
            while (stack.Count > 0) {
                if (job != null && job.Cancel) break;
                string dir = stack.Pop();
                dirs++;
                if (job != null) { job.Current = dir; }
                Native.WIN32_FIND_DATA d;
                IntPtr h = Native.FindFirstFileExW(Long(dir + "\\*"), 1, out d, 0, IntPtr.Zero, 2);
                if (h == new IntPtr(-1)) continue;
                try {
                    do {
                        string n = d.cFileName;
                        if (n == "." || n == "..") continue;
                        if ((d.dwFileAttributes & ATTR_DIRECTORY) != 0) {
                            if (!recurse || IsLink(ref d) || (d.dwFileAttributes & 0x40000) != 0) continue; // 0x40000: thu muc chua tai ve
                            string sub = dir + "\\" + n;
                            if (skipPrefixes != null && skipPrefixes.Length > 0) {
                                string subSlash = sub + "\\";
                                bool skip = false;
                                foreach (var sp in skipPrefixes) { if (subSlash.StartsWith(sp, StringComparison.OrdinalIgnoreCase)) { skip = true; break; } }
                                if (skip) continue;
                            }
                            stack.Push(sub);
                        } else {
                            if (IsLink(ref d)) continue;
                            onFile(dir, ref d);
                        }
                    } while (Native.FindNextFileW(h, out d));
                } finally { Native.FindClose(h); }
            }
            return dirs;
        }

        public static string Sha256(string path, long maxBytes) {
            try {
                using (var sha = SHA256.Create())
                using (var fs = new FileStream(Long(path), FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, maxBytes > 0 ? 4096 : 1 << 20, FileOptions.SequentialScan)) {
                    byte[] hash;
                    if (maxBytes > 0) {
                        var buf = new byte[maxBytes];
                        int read = 0, r;
                        while (read < buf.Length && (r = fs.Read(buf, read, buf.Length - read)) > 0) read += r;
                        hash = sha.ComputeHash(buf, 0, read);
                    } else hash = sha.ComputeHash(fs);
                    return BitConverter.ToString(hash).Replace("-", "");
                }
            } catch { return null; }
        }

        // Xoa thu muc rong ben trong root (khong xoa root), tu duoi len.
        public static int RemoveEmptyDirs(string root) { return RemoveDirs(CollectDirs(root, 0)); }
        public static int RemoveEmptyDirs(string root, double minAgeHours) { return RemoveDirs(CollectDirs(root, minAgeHours)); }
        // Liet ke thu muc con (khong theo junction) co lan sua cuoi cu hon minAgeHours (0 = tat ca).
        // Goi TRUOC khi xoa file: xoa file lam thoi gian sua cua thu muc thanh "vua xong".
        public static List<string> CollectDirs(string root, double minAgeHours) {
            long cutoff = minAgeHours > 0 ? DateTime.UtcNow.AddHours(-minAgeHours).ToFileTimeUtc() : long.MaxValue;
            var all = new List<string>();
            var stack = new Stack<string>();
            stack.Push(root.TrimEnd('\\'));
            while (stack.Count > 0) {
                string dir = stack.Pop();
                Native.WIN32_FIND_DATA d;
                IntPtr h = Native.FindFirstFileExW(Long(dir + "\\*"), 1, out d, 0, IntPtr.Zero, 2);
                if (h == new IntPtr(-1)) continue;
                try {
                    do {
                        if (d.cFileName == "." || d.cFileName == "..") continue;
                        if ((d.dwFileAttributes & ATTR_DIRECTORY) != 0 && (d.dwFileAttributes & ATTR_REPARSE) == 0) {
                            string sub = dir + "\\" + d.cFileName; stack.Push(sub);
                            if (ToLong(d.ftWriteHigh, d.ftWriteLow) <= cutoff) all.Add(sub);
                        }
                    } while (Native.FindNextFileW(h, out d));
                } finally { Native.FindClose(h); }
            }
            return all;
        }
        // Xoa cac thu muc rong trong danh sach, sau nhat truoc. RemoveDirectory chi xoa duoc thu muc rong.
        public static int RemoveDirs(List<string> dirs) {
            var all = new List<string>(dirs);
            all.Sort(delegate (string a, string b) { return b.Length.CompareTo(a.Length); });
            int removed = 0;
            foreach (var dir in all) {
                uint a = Native.GetFileAttributesW(Long(dir));
                if (a == 0xFFFFFFFF || (a & ATTR_REPARSE) != 0) continue;
                if (Native.RemoveDirectoryW(Long(dir))) removed++;
            }
            return removed;
        }
    }

    // Tac vu nen: PowerShell goi Start() roi Wait(ms) lien tuc de giu giao dien muot va doc tien do.
    public abstract class Job {
        public volatile bool Cancel;
        public volatile bool Done;
        public volatile string Current = "";
        public long Processed;   // so muc da xu ly (file, byte...)
        public long Total;       // tong (neu biet truoc), 0 = chua biet
        public int Phase;        // giai doan (dung cho thong bao)
        public Exception Error;
        Thread _t;
        readonly ManualResetEvent _ev = new ManualResetEvent(false);
        protected abstract void Run();
        public Job Start() {
            _t = new Thread(delegate () {
                try { Run(); } catch (Exception ex) { Error = ex; }
                finally { Done = true; _ev.Set(); }
            });
            _t.IsBackground = true;
            _t.Priority = ThreadPriority.BelowNormal;
            _t.Start();
            return this;
        }
        public bool Wait(int ms) { return _ev.WaitOne(ms); }
        public double Percent { get { long t = Interlocked.Read(ref Total); return t > 0 ? Math.Min(100.0, Interlocked.Read(ref Processed) * 100.0 / t) : -1; } }
    }

    // Quet muc don rac: nhieu thu muc goc, loc theo mau ten va tuoi file, bo trung.
    public class CleanScanJob : Job {
        class Target { public string Root; public string Pattern; public bool Recurse; public double MinAgeHours; }
        readonly List<Target> _targets = new List<Target>();
        public readonly List<string> Files = new List<string>();
        public long Bytes;
        public void AddTarget(string root, string pattern, bool recurse, double minAgeHours) {
            _targets.Add(new Target { Root = root, Pattern = string.IsNullOrEmpty(pattern) ? "*" : pattern, Recurse = recurse, MinAgeHours = minAgeHours });
        }
        protected override void Run() {
            var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (var t in _targets) {
                if (Cancel) break;
                DateTime cutoff = DateTime.UtcNow.AddHours(-t.MinAgeHours);
                long cutoffFt = t.MinAgeHours > 0 ? cutoff.ToFileTimeUtc() : long.MaxValue;
                string pat = t.Pattern;
                FS.Walk(t.Root, t.Recurse, null, this, delegate (string dir, ref Native.WIN32_FIND_DATA d) {
                    if ((d.dwFileAttributes & FS.ATTR_REPARSE) != 0 || !FS.Match(d.cFileName, pat)) return;
                    if (FS.ToLong(d.ftWriteHigh, d.ftWriteLow) > cutoffFt) return;
                    string full = dir + "\\" + d.cFileName;
                    if (!seen.Add(full)) return;
                    Files.Add(full);
                    Bytes += FS.ToLong(d.nFileSizeHigh, d.nFileSizeLow);
                    Processed++;
                });
            }
        }
    }

    // Xoa danh sach file da quet. Kiem tra lai: phai nam duoi thu muc goc, khong phai junction.
    public class DeleteJob : Job {
        class Root { public string Path; public string Final; public bool Recurse; public double MinAgeHours; public bool RemoveSelf; public List<string> OldDirs; }
        readonly List<Root> _roots = new List<Root>();
        public List<string> Files = new List<string>();
        public long Freed; public int Deleted; public int Failed; public int OutsideRoots;
        public void AddRoot(string path, bool recurse) { AddRoot(path, recurse, 0); }
        public void AddRoot(string path, bool recurse, double minAgeHours) { AddRoot(path, recurse, minAgeHours, false); }
        // removeSelf: xoa ca thu muc goc khi da rong (vd thu muc phien ban cu cua ung dung)
        public void AddRoot(string path, bool recurse, double minAgeHours, bool removeSelf) {
            _roots.Add(new Root { Path = path.TrimEnd('\\'), Recurse = recurse, MinAgeHours = minAgeHours, RemoveSelf = removeSelf });
        }

        const uint DELETE = 0x10000, READ_ATTR = 0x80, WRITE_ATTR = 0x100;
        const uint SHARE_ALL = 7, OPEN_EXISTING = 3;
        const uint FLAG_OPEN_REPARSE = 0x00200000, FLAG_BACKUP = 0x02000000;
        static readonly IntPtr INVALID = new IntPtr(-1);

        // Duong dan that (da giai junction/symlink) cua handle, bo tien to \\?\.
        static string FinalPath(IntPtr h) {
            var sb = new StringBuilder(1024);
            uint n = Native.GetFinalPathNameByHandleW(h, sb, (uint)sb.Capacity, 0);
            if (n == 0) return null;
            if (n >= sb.Capacity) { sb = new StringBuilder((int)n + 1); n = Native.GetFinalPathNameByHandleW(h, sb, (uint)sb.Capacity, 0); if (n == 0) return null; }
            string p = sb.ToString();
            if (p.StartsWith(@"\\?\UNC\")) return @"\\" + p.Substring(8);
            if (p.StartsWith(@"\\?\")) return p.Substring(4);
            return p;
        }
        static string FinalDirPath(string dir) {
            uint a = Native.GetFileAttributesW(FS.Long(dir));
            if (a == 0xFFFFFFFF || (a & FS.ATTR_REPARSE) != 0 || (a & FS.ATTR_DIRECTORY) == 0) return null;
            IntPtr h = Native.CreateFileW(FS.Long(dir), READ_ATTR, SHARE_ALL, IntPtr.Zero, OPEN_EXISTING, FLAG_BACKUP | FLAG_OPEN_REPARSE, IntPtr.Zero);
            if (h == INVALID) return null;
            try { return FinalPath(h); } finally { Native.CloseHandle(h); }
        }
        static bool Under(string p, string root, bool recurse) {
            if (root == null || !p.StartsWith(root + "\\", StringComparison.OrdinalIgnoreCase)) return false;
            if (recurse) return true;
            return string.Equals(Path.GetDirectoryName(p).TrimEnd('\\'), root, StringComparison.OrdinalIgnoreCase);
        }
        bool UnderRoots(string p) {
            foreach (var r in _roots) if (Under(p, r.Path, r.Recurse)) return true;
            return false;
        }
        // File vua duoc ghi lai sau khi quet thi khong con "cu hon N gio" nua.
        bool OldEnough(string p, ref Native.WIN32_FIND_DATA d) {
            long w = FS.ToLong(d.ftWriteHigh, d.ftWriteLow);
            foreach (var r in _roots)
                if (Under(p, r.Path, r.Recurse) && (r.MinAgeHours <= 0 || w <= DateTime.UtcNow.AddHours(-r.MinAgeHours).ToFileTimeUtc())) return true;
            return false;
        }
        bool FinalUnderRoots(string p) {
            foreach (var r in _roots) if (Under(p, r.Final, r.Recurse)) return true;
            return false;
        }

        // Mo file (khong di theo reparse point o file cuoi), kiem tra duong dan that van nam trong
        // thu muc goc (chong doi thu muc cha thanh junction giua luc quet va luc xoa), roi xoa qua handle.
        bool SafeDelete(string lp, uint attrs) {
            uint access = DELETE | READ_ATTR | ((attrs & FS.ATTR_READONLY) != 0 ? WRITE_ATTR : 0);
            IntPtr h = Native.CreateFileW(lp, access, SHARE_ALL, IntPtr.Zero, OPEN_EXISTING, FLAG_OPEN_REPARSE, IntPtr.Zero);
            if (h == INVALID) return false;
            try {
                string fin = FinalPath(h);
                if (fin == null || !FinalUnderRoots(fin)) { OutsideRoots++; return false; }
                if ((attrs & FS.ATTR_READONLY) != 0) {
                    // FILE_BASIC_INFO: 4 moc thoi gian (0 = giu nguyen) + thuoc tinh
                    var basic = new byte[40];
                    uint na = attrs & ~FS.ATTR_READONLY & 0x7FFFu; if (na == 0) na = 0x80;
                    BitConverter.GetBytes(na).CopyTo(basic, 32);
                    Native.SetFileInformationByHandle(h, 0, basic, 40);
                }
                var disp = new byte[] { 1 };   // FILE_DISPOSITION_INFO.DeleteFile = TRUE
                return Native.SetFileInformationByHandle(h, 4, disp, 1);
            } finally { Native.CloseHandle(h); }
        }

        protected override void Run() {
            foreach (var r in _roots) {
                r.Final = FinalDirPath(r.Path);
                if (r.Recurse && r.Final != null) {
                    r.OldDirs = FS.CollectDirs(r.Path, r.MinAgeHours);
                    if (r.RemoveSelf) r.OldDirs.Add(r.Path);
                }
            }
            Total = Files.Count;
            foreach (var p in Files) {
                if (Cancel) break;
                Processed++;
                if (!UnderRoots(p)) { Failed++; OutsideRoots++; continue; }
                string lp = FS.Long(p);
                Native.WIN32_FIND_DATA d;
                IntPtr h = Native.FindFirstFileExW(lp, 1, out d, 0, IntPtr.Zero, 0);
                if (h == INVALID) continue; // da bien mat
                Native.FindClose(h);
                if ((d.dwFileAttributes & (FS.ATTR_REPARSE | FS.ATTR_DIRECTORY)) != 0) continue;
                if (!OldEnough(p, ref d)) continue;
                if (SafeDelete(lp, d.dwFileAttributes)) { Deleted++; Freed += FS.ToLong(d.nFileSizeHigh, d.nFileSizeLow); }
                else Failed++;
                if ((Processed & 255) == 0) Current = p;
            }
            if (!Cancel) { Phase = 1; foreach (var r in _roots) if (r.OldDirs != null) FS.RemoveDirs(r.OldDirs); }
        }
    }

    // Tinh dung luong cho tung duong dan (vd cac thu muc con cua mot thu muc).
    // Workers > 1: nhieu luong cung luc (chi nen dung cho o SSD; o HDD de 1 de dau doc khong phai nhay qua lai).
    public class SizeJob : Job {
        public string[] Paths = new string[0];
        public long[] Bytes; public long[] Counts;
        public int Index;
        public int Workers = 1;
        int _next = -1;
        void Worker() {
            while (!Cancel) {
                int i = Interlocked.Increment(ref _next);
                if (i >= Paths.Length) break;
                Index = i;
                long b = 0, c = 0;
                FS.Walk(Paths[i], true, null, this, delegate (string dir, ref Native.WIN32_FIND_DATA d) {
                    c++;
                    if ((d.dwFileAttributes & FS.CLOUD_MASK) == 0) b += FS.ToLong(d.nFileSizeHigh, d.nFileSizeLow); // chi co tren dam may: khong chiem o dia
                });
                Bytes[i] = b; Counts[i] = c;
                Interlocked.Increment(ref Processed);
            }
        }
        protected override void Run() {
            Bytes = new long[Paths.Length]; Counts = new long[Paths.Length];
            Total = Paths.Length;
            int n = Math.Max(1, Math.Min(Workers, Paths.Length));
            var threads = new List<Thread>();
            for (int k = 1; k < n; k++) {
                var t = new Thread(Worker); t.IsBackground = true; t.Priority = ThreadPriority.BelowNormal; t.Start(); threads.Add(t);
            }
            Worker();
            foreach (var t in threads) t.Join();
        }
        public static long[] Measure(string path) {
            var j = new SizeJob(); j.Paths = new[] { path }; j.Run();
            return new long[] { j.Bytes[0], j.Counts[0] };
        }
    }

    // Liet ke file (cho file lon / file trung): bo qua thu muc chi dinh va file chi co tren dam may.
    public class FileListJob : Job {
        public string[] Roots = new string[0];
        public string[] SkipPrefixes = new string[0];
        public string Pattern = "*";
        public long MinBytes;
        public bool Recurse = true;
        public int Top;          // > 0: chi giu Top file lon nhat
        public readonly List<FileEntry> Files = new List<FileEntry>();
        protected void Collect() {
            foreach (var r in Roots) {
                if (Cancel) break;
                FS.Walk(r, Recurse, SkipPrefixes, this, delegate (string dir, ref Native.WIN32_FIND_DATA d) {
                    long len = FS.ToLong(d.nFileSizeHigh, d.nFileSizeLow);
                    if (len < MinBytes) return;
                    if ((d.dwFileAttributes & FS.CLOUD_MASK) != 0) return;
                    if (!FS.Match(d.cFileName, Pattern)) return;
                    Files.Add(new FileEntry { FullName = dir + "\\" + d.cFileName, Length = len, Attributes = d.dwFileAttributes,
                        LastWriteTime = DateTime.FromFileTime(FS.ToLong(d.ftWriteHigh, d.ftWriteLow)) });
                    Processed++;
                });
            }
        }
        protected override void Run() {
            Collect();
            if (Top > 0) {
                Files.Sort(delegate (FileEntry a, FileEntry b) { return b.Length.CompareTo(a.Length); });
                if (Files.Count > Top) Files.RemoveRange(Top, Files.Count - Top);
            }
        }
        public static List<FileEntry> List(string root, string pattern, bool recurse) {
            var j = new FileListJob(); j.Roots = new[] { root }; j.Pattern = pattern; j.Recurse = recurse; j.Collect();
            return j.Files;
        }
    }

    public class DupGroup {
        public string Hash { get; set; }
        public long Size { get; set; }
        public List<FileEntry> Files { get; set; }
        public long Waste { get { return Size * (Files.Count - 1); } }
    }

    // Tim file trung: cung kich thuoc -> cung 64 KB dau -> cung SHA-256 toan bo.
    public class DupJob : FileListJob {
        public readonly List<DupGroup> Groups = new List<DupGroup>();
        protected override void Run() {
            Phase = 0;
            Collect();
            if (Cancel) return;
            var bySize = new Dictionary<long, List<FileEntry>>();
            foreach (var f in Files) {
                List<FileEntry> l;
                if (!bySize.TryGetValue(f.Length, out l)) { l = new List<FileEntry>(); bySize[f.Length] = l; }
                l.Add(f);
            }
            var cands = new List<List<FileEntry>>();
            long total = 0;
            foreach (var l in bySize.Values) if (l.Count > 1) { cands.Add(l); total += l.Count; }
            Phase = 1; Processed = 0; Total = total;
            foreach (var sg in cands) {
                if (Cancel) break;
                long size = sg[0].Length;
                var byPartial = new Dictionary<string, List<FileEntry>>();
                foreach (var f in sg) {
                    if (Cancel) break;
                    Current = f.FullName; Processed++;
                    string h = FS.Sha256(f.FullName, 65536);
                    if (h == null) continue;
                    List<FileEntry> l;
                    if (!byPartial.TryGetValue(h, out l)) { l = new List<FileEntry>(); byPartial[h] = l; }
                    l.Add(f);
                }
                foreach (var kv in byPartial) {
                    if (kv.Value.Count < 2) continue;
                    if (size <= 65536) { Groups.Add(new DupGroup { Hash = kv.Key, Size = size, Files = kv.Value }); continue; }
                    var byFull = new Dictionary<string, List<FileEntry>>();
                    foreach (var f in kv.Value) {
                        if (Cancel) break;
                        Phase = 2; Current = f.FullName;
                        string h = FS.Sha256(f.FullName, 0);
                        if (h == null) continue;
                        List<FileEntry> l;
                        if (!byFull.TryGetValue(h, out l)) { l = new List<FileEntry>(); byFull[h] = l; }
                        l.Add(f);
                    }
                    foreach (var fk in byFull) if (fk.Value.Count > 1) Groups.Add(new DupGroup { Hash = fk.Key, Size = size, Files = fk.Value });
                    Phase = 1;
                }
            }
            Groups.Sort(delegate (DupGroup a, DupGroup b) { return b.Waste.CompareTo(a.Waste); });
        }
    }

    // Tai du lieu qua HTTPS (kiem tra / tai ban cap nhat). OutFile rong -> ket qua o Text.
    public class HttpJob : Job {
        public string Url; public string OutFile; public string Text; public int TimeoutMs = 30000;
        public string Accept = "application/vnd.github+json";
        public string Body; public string ContentType = "application/json"; // Body khac null: gui POST
        protected override void Run() {
            ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; // TLS 1.2
            var req = (HttpWebRequest)WebRequest.Create(Url);
            req.UserAgent = "LAWindows-Updater";
            req.Accept = Accept;
            req.Timeout = TimeoutMs; req.ReadWriteTimeout = TimeoutMs;
            req.AllowAutoRedirect = true;
            if (Body != null) {
                var data = Encoding.UTF8.GetBytes(Body);
                req.Method = "POST"; req.ContentType = ContentType; req.ContentLength = data.Length;
                using (var rs = req.GetRequestStream()) rs.Write(data, 0, data.Length);
            }
            using (var resp = (HttpWebResponse)req.GetResponse())
            using (var s = resp.GetResponseStream()) {
                Total = resp.ContentLength > 0 ? resp.ContentLength : 0;
                Stream outS = string.IsNullOrEmpty(OutFile) ? (Stream)new MemoryStream() : new FileStream(OutFile, FileMode.Create, FileAccess.Write);
                try {
                    var buf = new byte[81920]; int r;
                    while ((r = s.Read(buf, 0, buf.Length)) > 0) {
                        if (Cancel) throw new OperationCanceledException();
                        outS.Write(buf, 0, r); Processed += r;
                    }
                    if (string.IsNullOrEmpty(OutFile)) Text = Encoding.UTF8.GetString(((MemoryStream)outS).ToArray());
                } finally { outS.Dispose(); }
            }
        }
    }

    // ---------- Tien trinh & bo nho ----------
    public class ProcInfo {
        public int Id; public string Name; public string Path; public string Description;
        public long WorkingSet; public double Cpu; public bool Hung; public int SessionId;
    }

    public static class Procs {
        [DllImport("kernel32.dll", SetLastError = true)] static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
        [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool QueryFullProcessImageName(IntPtr h, int flags, StringBuilder sb, ref int size);
        [DllImport("psapi.dll")] static extern bool EmptyWorkingSet(IntPtr h);
        [DllImport("user32.dll")] static extern bool IsHungAppWindow(IntPtr hwnd);
        [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd, out int pid);
        [StructLayout(LayoutKind.Sequential)]
        class MEMORYSTATUSEX {
            public uint dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX)); public uint dwMemoryLoad;
            public ulong ullTotalPhys, ullAvailPhys, ullTotalPageFile, ullAvailPageFile, ullTotalVirtual, ullAvailVirtual, ullAvailExtendedVirtual;
        }
        [DllImport("kernel32.dll", SetLastError = true)] static extern bool GlobalMemoryStatusEx([In, Out] MEMORYSTATUSEX m);
        const uint QUERY_LIMITED = 0x1000, SET_QUOTA = 0x0100;
        static readonly Dictionary<string, string> descCache = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);

        // % CPU giong Task Manager (Windows 8+): bo dem "% Processor Utility" tinh ca xung nhip thuc te.
        // Chi so thoi gian ban (GetSystemTimes) cao hon nhieu khi CPU ha xung (vd 0.8 GHz tren CPU 1.7 GHz).
        // Dung ten tieng Anh (PdhAddEnglishCounter) nen chay dung tren Windows moi ngon ngu.
        [StructLayout(LayoutKind.Sequential)] struct PDH_FMT_COUNTERVALUE { public uint CStatus; public double doubleValue; }
        [DllImport("pdh.dll", CharSet = CharSet.Unicode)] static extern uint PdhOpenQuery(string src, IntPtr user, out IntPtr query);
        [DllImport("pdh.dll", CharSet = CharSet.Unicode)] static extern uint PdhAddEnglishCounter(IntPtr query, string path, IntPtr user, out IntPtr counter);
        [DllImport("pdh.dll")] static extern uint PdhCollectQueryData(IntPtr query);
        [DllImport("pdh.dll")] static extern uint PdhGetFormattedCounterValue(IntPtr counter, uint fmt, IntPtr type, out PDH_FMT_COUNTERVALUE value);
        static IntPtr cpuQuery, cpuCounter; static bool cpuInit, cpuFailed;
        // Tra ve % CPU (0-100) tu lan goi truoc; -1 neu chua co so lieu hoac Windows khong co bo dem nay
        public static double CpuUtility() {
            lock (descCache) {
                if (cpuFailed) return -1;
                if (!cpuInit) {
                    cpuInit = true;
                    if (PdhOpenQuery(null, IntPtr.Zero, out cpuQuery) != 0 ||
                        PdhAddEnglishCounter(cpuQuery, @"\Processor Information(_Total)\% Processor Utility", IntPtr.Zero, out cpuCounter) != 0 ||
                        PdhCollectQueryData(cpuQuery) != 0) { cpuFailed = true; }
                    return -1;
                }
                if (PdhCollectQueryData(cpuQuery) != 0) return -1;
                PDH_FMT_COUNTERVALUE v;
                // PDH_FMT_DOUBLE | PDH_FMT_NOCAP100: bo dem co the > 100 khi CPU tang toc (turbo), Task Manager cat o 100
                if (PdhGetFormattedCounterValue(cpuCounter, 0x00000200 | 0x00008000, IntPtr.Zero, out v) != 0) return -1;
                return Math.Max(0.0, Math.Min(100.0, v.doubleValue));
            }
        }

        [DllImport("kernel32.dll")] static extern bool GetSystemTimes(out long idle, out long kernel, out long user);
        // [idle, kernel (gom ca idle), user] - lay hai lan roi tinh % CPU tu do chenh (khong phu thuoc ten bo dem hieu nang theo ngon ngu)
        public static long[] SystemTimes() {
            long i, k, u;
            if (!GetSystemTimes(out i, out k, out u)) return new long[] { 0, 0, 0 };
            return new long[] { i, k, u };
        }

        // [tong RAM, RAM con trong, % dang dung]
        public static long[] Memory() {
            var m = new MEMORYSTATUSEX();
            if (!GlobalMemoryStatusEx(m)) return new long[] { 0, 0, 0 };
            return new long[] { (long)m.ullTotalPhys, (long)m.ullAvailPhys, m.dwMemoryLoad };
        }

        public static string GetPath(int pid) {
            IntPtr h = OpenProcess(QUERY_LIMITED, false, pid);
            if (h == IntPtr.Zero) return null;
            try {
                var sb = new StringBuilder(1024); int n = sb.Capacity;
                return QueryFullProcessImageName(h, 0, sb, ref n) ? sb.ToString(0, n) : null;
            } finally { CloseHandle(h); }
        }

        static string Describe(string path) {
            string d;
            lock (descCache) { if (descCache.TryGetValue(path, out d)) return d; }
            try { d = FileVersionInfo.GetVersionInfo(path).FileDescription; } catch { d = null; }
            if (d != null) d = d.Trim();
            lock (descCache) { descCache[path] = d; }
            return d;
        }

        public static int ForegroundPid() {
            int pid = 0; IntPtr w = GetForegroundWindow();
            if (w != IntPtr.Zero) GetWindowThreadProcessId(w, out pid);
            return pid;
        }

        // Do CPU trong sampleMs mili giay (giong Task Manager: % tong so luong CPU).
        public static List<ProcInfo> Snapshot(int sampleMs) {
            var first = new Dictionary<int, long>();
            foreach (var p in Process.GetProcesses()) {
                try { if (p.Id != 0) first[p.Id] = p.TotalProcessorTime.Ticks; } catch { }
                p.Dispose();
            }
            var sw = Stopwatch.StartNew();
            Thread.Sleep(Math.Max(100, sampleMs));
            double el = sw.Elapsed.Ticks; int cpus = Environment.ProcessorCount;
            var list = new List<ProcInfo>();
            foreach (var p in Process.GetProcesses()) {
                try {
                    if (p.Id == 0) continue;
                    var i = new ProcInfo(); i.Id = p.Id; i.Name = p.ProcessName;
                    try { i.WorkingSet = p.WorkingSet64; } catch { }
                    try { i.SessionId = p.SessionId; } catch { }
                    long t0;
                    try { if (first.TryGetValue(p.Id, out t0)) i.Cpu = Math.Max(0, (p.TotalProcessorTime.Ticks - t0) * 100.0 / el / cpus); } catch { }
                    try { IntPtr w = p.MainWindowHandle; if (w != IntPtr.Zero) i.Hung = IsHungAppWindow(w); } catch { }
                    i.Path = GetPath(p.Id);
                    if (i.Path != null) i.Description = Describe(i.Path);
                    list.Add(i);
                } finally { p.Dispose(); }
            }
            return list;
        }

        // Thu gon bo nho cua cac tien trinh chay nen (bo qua cua so dang dung va danh sach skip). Tra ve so tien trinh da thu gon.
        public static int TrimWorkingSets(int[] skip) {
            var sk = new HashSet<int>(skip ?? new int[0]); sk.Add(ForegroundPid()); sk.Add(0); sk.Add(4);
            int n = 0;
            foreach (var p in Process.GetProcesses()) {
                try {
                    if (sk.Contains(p.Id)) continue;
                    IntPtr h = OpenProcess(QUERY_LIMITED | SET_QUOTA, false, p.Id);
                    if (h == IntPtr.Zero) continue;
                    try { if (EmptyWorkingSet(h)) n++; } finally { CloseHandle(h); }
                } catch { } finally { p.Dispose(); }
            }
            return n;
        }
    }
    // Do tien trinh o luong nen: khong phai tao runspace PowerShell moi lan lam moi danh sach
    public class ProcSnapshotJob : Job {
        public int SampleMs = 800; public List<ProcInfo> Result = new List<ProcInfo>();
        protected override void Run() { Result = Procs.Snapshot(SampleMs); }
    }

    // Thu muc build/thu vien cua du an lap trinh (node_modules, target, .venv...): tai lai / build lai duoc.
    public class ProjectHit {
        public string Artifact { get; set; }   // thu muc se xoa
        public string Project { get; set; }    // thu muc du an
        public string Kind { get; set; }
        public DateTime LastActivity { get; set; }
        public int IdleDays { get { return (int)Math.Max(0, (DateTime.Now - LastActivity).TotalDays); } }
    }

    // Duyet cay thu muc (khong doc tung file), nhan ra thu muc build nho file danh dau o thu muc du an
    // (vd node_modules can package.json canh ben). Khong di vao thu muc build, .git, junction/symlink.
    public class ProjectScanJob : Job {
        class Rule { public string Kind; public string[] Markers; public bool MarkerInside; }
        static readonly Dictionary<string, Rule[]> Rules = new Dictionary<string, Rule[]>(StringComparer.OrdinalIgnoreCase);
        static void Add(string name, string kind, bool inside, params string[] markers) {
            Rule[] cur; Rules.TryGetValue(name, out cur);
            var list = new List<Rule>(cur ?? new Rule[0]);
            list.Add(new Rule { Kind = kind, Markers = markers, MarkerInside = inside });
            Rules[name] = list.ToArray();
        }
        static ProjectScanJob() {
            Add("node_modules", "Node.js", false, "package.json");
            Add(".next", "Next.js", false, "package.json");
            Add(".nuxt", "Nuxt", false, "package.json");
            Add(".svelte-kit", "SvelteKit", false, "package.json");
            Add(".angular", "Angular", false, "angular.json");
            Add(".turbo", "Turborepo", false, "package.json");
            Add(".parcel-cache", "Parcel", false, "package.json");
            Add("target", "Rust", false, "Cargo.toml");
            Add("target", "Java (Maven)", false, "pom.xml");
            Add(".venv", "Python", true, "pyvenv.cfg");
            Add("venv", "Python", true, "pyvenv.cfg");
            Add("env", "Python", true, "pyvenv.cfg");
            Add("build", "Gradle", false, "build.gradle", "build.gradle.kts");
            Add("build", "Flutter", false, "pubspec.yaml");
            Add(".gradle", "Gradle", false, "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts");
            Add(".dart_tool", "Flutter", false, "pubspec.yaml");
            Add("bin", ".NET", false, "*.csproj", "*.fsproj", "*.vbproj");
            Add("obj", ".NET", false, "*.csproj", "*.fsproj", "*.vbproj");
        }
        public static bool IsArtifactName(string name) { return Rules.ContainsKey(name); }

        public string Root = "";
        public string[] SkipPrefixes = new string[0];
        public readonly List<ProjectHit> Hits = new List<ProjectHit>();

        static bool HasMarker(string dir, string marker) {
            if (marker.IndexOf('*') >= 0) {
                try { using (var e = Directory.EnumerateFiles(dir, marker).GetEnumerator()) return e.MoveNext(); } catch { return false; }
            }
            return File.Exists(Path.Combine(dir, marker));
        }
        static string Match(string parent, string name, string full) {
            Rule[] rules;
            if (!Rules.TryGetValue(name, out rules)) return null;
            foreach (var r in rules)
                foreach (var m in r.Markers)
                    if (HasMarker(r.MarkerInside ? full : parent, m)) return r.Kind;
            return null;
        }

        // Lan sua gan nhat cua du an: file o thu muc du an va thu muc con cap 1-2 (bo qua thu muc build),
        // cong them .git\index / .git\HEAD (lan commit, checkout).
        public static DateTime LastActivity(string project) {
            long best = 0;
            var stack = new Stack<KeyValuePair<string, int>>();
            stack.Push(new KeyValuePair<string, int>(project.TrimEnd('\\'), 0));
            int visited = 0;
            while (stack.Count > 0 && visited < 400) {
                var cur = stack.Pop(); visited++;
                Native.WIN32_FIND_DATA d;
                IntPtr h = Native.FindFirstFileExW(FS.Long(cur.Key + "\\*"), 1, out d, 0, IntPtr.Zero, 2);
                if (h == new IntPtr(-1)) continue;
                try {
                    do {
                        string n = d.cFileName;
                        if (n == "." || n == "..") continue;
                        bool isDir = (d.dwFileAttributes & FS.ATTR_DIRECTORY) != 0;
                        if (isDir) {
                            if ((d.dwFileAttributes & FS.ATTR_REPARSE) != 0 || IsArtifactName(n)) continue;
                            if (string.Equals(n, ".git", StringComparison.OrdinalIgnoreCase)) {
                                foreach (var g in new[] { "index", "HEAD", "FETCH_HEAD" }) {
                                    try { var fi = new FileInfo(cur.Key + "\\.git\\" + g); if (fi.Exists) best = Math.Max(best, fi.LastWriteTimeUtc.ToFileTimeUtc()); } catch { }
                                }
                                continue;
                            }
                            if (cur.Value < 2 && !n.StartsWith(".")) stack.Push(new KeyValuePair<string, int>(cur.Key + "\\" + n, cur.Value + 1));
                        } else {
                            best = Math.Max(best, FS.ToLong(d.ftWriteHigh, d.ftWriteLow));
                        }
                    } while (Native.FindNextFileW(h, out d));
                } finally { Native.FindClose(h); }
            }
            return best > 0 ? DateTime.FromFileTimeUtc(best).ToLocalTime() : DateTime.Now;
        }

        protected override void Run() {
            var stack = new Stack<string>();
            stack.Push(Root.TrimEnd('\\'));
            while (stack.Count > 0) {
                if (Cancel) break;
                string dir = stack.Pop();
                Processed++;
                if ((Processed & 63) == 0) Current = dir;
                Native.WIN32_FIND_DATA d;
                IntPtr h = Native.FindFirstFileExW(FS.Long(dir + "\\*"), 1, out d, 0, IntPtr.Zero, 2);
                if (h == new IntPtr(-1)) continue;
                var subs = new List<string>();
                try {
                    do {
                        string n = d.cFileName;
                        if (n == "." || n == "..") continue;
                        if ((d.dwFileAttributes & FS.ATTR_DIRECTORY) == 0 || (d.dwFileAttributes & FS.ATTR_REPARSE) != 0) continue;
                        if (string.Equals(n, ".git", StringComparison.OrdinalIgnoreCase) || n == "$Recycle.Bin") continue;
                        if (string.Equals(n, "site-packages", StringComparison.OrdinalIgnoreCase)) continue;
                        // Thu muc an kieu .cache, .vscode, .nuget: thuong la du lieu cua cong cu, khong phai du an cua nguoi dung
                        if (n.StartsWith(".") && !IsArtifactName(n)) continue;
                        subs.Add(n);
                    } while (Native.FindNextFileW(h, out d));
                } finally { Native.FindClose(h); }
                foreach (var n in subs) {
                    string full = dir + "\\" + n;
                    bool skip = false;
                    foreach (var p in SkipPrefixes) if ((full + "\\").StartsWith(p, StringComparison.OrdinalIgnoreCase)) { skip = true; break; }
                    if (skip) continue;
                    if (IsArtifactName(n)) {
                        string kind = Match(dir, n, full);
                        if (kind != null) {
                            Hits.Add(new ProjectHit { Artifact = full, Project = dir, Kind = kind, LastActivity = LastActivity(dir) });
                            continue;   // khong di vao trong thu muc build
                        }
                        if (string.Equals(n, "node_modules", StringComparison.OrdinalIgnoreCase)) continue; // node_modules mo coi: khong dao sau
                    }
                    stack.Push(full);
                }
            }
        }
    }
}
