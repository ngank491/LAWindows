// LAWindows Core - phan loi chay nhanh (duyet file, xoa, tinh dung luong, tim file trung, tai ve).
// Viet theo cu phap C# 5 de bien dich duoc bang csc co san trong Windows (.NET Framework 4.x).
// Moi tac vu nang chay tren luong nen (do uu tien thap hon binh thuong) de giao dien khong bi do va may yeu van dung duoc.
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.IO;
using System.Net;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Threading;

namespace LAWindows {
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
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct SHFILEOPSTRUCT {
            public IntPtr hwnd; public uint wFunc;
            [MarshalAs(UnmanagedType.LPWStr)] public string pFrom;
            [MarshalAs(UnmanagedType.LPWStr)] public string pTo;
            public ushort fFlags; public bool fAnyOperationsAborted; public IntPtr hNameMappings;
            [MarshalAs(UnmanagedType.LPWStr)] public string lpszProgressTitle;
        }
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHFileOperation(ref SHFILEOPSTRUCT op);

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
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHQueryRecycleBin(string root, ref SHQUERYRBINFO info);
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHEmptyRecycleBin(IntPtr hwnd, string root, uint flags);

        public static long[] QueryRecycleBin() {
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
                            if (!recurse || (d.dwFileAttributes & ATTR_REPARSE) != 0) continue;
                            string sub = dir + "\\" + n;
                            if (skipPrefixes != null && skipPrefixes.Length > 0) {
                                string subSlash = sub + "\\";
                                bool skip = false;
                                foreach (var sp in skipPrefixes) { if (subSlash.StartsWith(sp, StringComparison.OrdinalIgnoreCase)) { skip = true; break; } }
                                if (skip) continue;
                            }
                            stack.Push(sub);
                        } else {
                            if ((d.dwFileAttributes & ATTR_REPARSE) != 0) continue;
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
                using (var fs = new FileStream(Long(path), FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, 1 << 20, FileOptions.SequentialScan)) {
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
        public static int RemoveEmptyDirs(string root) {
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
                            string sub = dir + "\\" + d.cFileName; all.Add(sub); stack.Push(sub);
                        }
                    } while (Native.FindNextFileW(h, out d));
                } finally { Native.FindClose(h); }
            }
            all.Sort(delegate (string a, string b) { return b.Length.CompareTo(a.Length); });
            int removed = 0;
            foreach (var dir in all) if (Native.RemoveDirectoryW(Long(dir))) removed++;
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
                    if (!FS.Match(d.cFileName, pat)) return;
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
        class Root { public string Path; public bool Recurse; }
        readonly List<Root> _roots = new List<Root>();
        public List<string> Files = new List<string>();
        public long Freed; public int Deleted; public int Failed; public int OutsideRoots;
        public void AddRoot(string path, bool recurse) { _roots.Add(new Root { Path = path.TrimEnd('\\'), Recurse = recurse }); }
        bool UnderRoots(string p) {
            foreach (var r in _roots) {
                if (p.StartsWith(r.Path + "\\", StringComparison.OrdinalIgnoreCase)) {
                    if (r.Recurse) return true;
                    if (string.Equals(Path.GetDirectoryName(p).TrimEnd('\\'), r.Path, StringComparison.OrdinalIgnoreCase)) return true;
                }
            }
            return false;
        }
        protected override void Run() {
            Total = Files.Count;
            foreach (var p in Files) {
                if (Cancel) break;
                Processed++;
                if (!UnderRoots(p)) { Failed++; OutsideRoots++; continue; }
                string lp = FS.Long(p);
                Native.WIN32_FIND_DATA d;
                IntPtr h = Native.FindFirstFileExW(lp, 1, out d, 0, IntPtr.Zero, 0);
                if (h == new IntPtr(-1)) continue; // da bien mat
                Native.FindClose(h);
                if ((d.dwFileAttributes & (FS.ATTR_REPARSE | FS.ATTR_DIRECTORY)) != 0) continue;
                if ((d.dwFileAttributes & FS.ATTR_READONLY) != 0) Native.SetFileAttributesW(lp, d.dwFileAttributes & ~FS.ATTR_READONLY);
                if (Native.DeleteFileW(lp)) { Deleted++; Freed += FS.ToLong(d.nFileSizeHigh, d.nFileSizeLow); }
                else Failed++;
                if ((Processed & 255) == 0) Current = p;
            }
            if (!Cancel) { Phase = 1; foreach (var r in _roots) if (r.Recurse) FS.RemoveEmptyDirs(r.Path); }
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
                    b += FS.ToLong(d.nFileSizeHigh, d.nFileSizeLow); c++;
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
        protected override void Run() {
            ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; // TLS 1.2
            var req = (HttpWebRequest)WebRequest.Create(Url);
            req.UserAgent = "LAWindows-Updater";
            req.Accept = Accept;
            req.Timeout = TimeoutMs; req.ReadWriteTimeout = TimeoutMs;
            req.AllowAutoRedirect = true;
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
}
