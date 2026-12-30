using System;
using System.IO;
using System.Windows;
using QuickLook.Common.Plugin;

namespace QuickLook.Plugin.PagViewer
{
    internal sealed class Format : MotionCore.IFormat
    {
        public bool SupportsPath(string path) =>
            path.EndsWith(".pag", StringComparison.OrdinalIgnoreCase);

        public bool CanHandle(string path)
        {
            if (Directory.Exists(path)) return false;

            try
            {
                using (var fs = File.OpenRead(path))
                {
                    if (fs.Length < 4) return false;
                    var header = new byte[3];
                    fs.Read(header, 0, 3);
                    return header[0] == 'P' && header[1] == 'A' && header[2] == 'G';
                }
            }
            catch
            {
                return false;
            }
        }

        public string TitleSuffix => "";
        public MotionCore.MotionShell Create(string path)
        {
            var panel = new PagViewerPanel();
            return panel;
        }
    }

#if !MOTION_BUNDLE
    public sealed class Plugin : MotionCore.Viewer
    {
        private static readonly Format Module = new Format();
        public Plugin() : base(600, 440) { }
        public override int Priority => 0;
        internal override MotionCore.IFormat Candidate(string path) => Module.SupportsPath(path) ? Module : null;
    }
#endif
}
