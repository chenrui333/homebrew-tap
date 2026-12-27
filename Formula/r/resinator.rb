class Resinator < Formula
  desc "Windows resource-definition script (.rc) to resource file (.res) compiler"
  homepage "https://github.com/squeek502/resinator"
  url "https://github.com/squeek502/resinator/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "0f3d5202598dedbd72248adea45a8a85d418e8efedf16e4f4e8fa8507af96f2f"
  license "0BSD"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7b9d5395643586d7972c5055d34773fd60b99e9ef55a43c4ec8257052d75d389"
  end

  depends_on "zig" => :build

  # Build with the final Zig 0.17 release: signed COFF section numbers and the matching arocc
  # revision, from upstream commits 6100fa0 and bee0783.
  patch :DATA

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch"
  end

  def install
    system "zig", "build", *std_zig_args(release_mode: :safe)
  end

  test do
    (testpath/"test.rc").write <<~EOS
      #include <winver.h>

      // The numeric portion here is a "Version resource" with
      // typical fields like FileVersion, ProductVersion, etc.
      1 VERSIONINFO
      FILEVERSION 1,0,0,0
      PRODUCTVERSION 1,0,0,0
      FILEFLAGSMASK 0x3fL
      #ifdef _DEBUG
      FILEFLAGS 0x1L
      #else
      FILEFLAGS 0x0L
      #endif
      FILEOS 0x40004L
      FILETYPE 0x1L
      {
          BLOCK "StringFileInfo"
          {
              BLOCK "040904b0"
              {
                  VALUE "FileDescription", "Test Program\\0"
                  VALUE "FileVersion", "1.0.0.0\\0"
              }
          }
          BLOCK "VarFileInfo"
          {
              VALUE "Translation", 0x409, 1200
          }
      }

      // A simple string resource in string table block 1
      // Each block has up to 16 strings, so ID 1 is string #1 in block 1
      STRINGTABLE
      BEGIN
          1, "Hello from resource string 1"
          2, "Another test string"
      END
    EOS

    system bin/"resinator", "/fo", "test.res", "test.rc"
    assert_path_exists testpath/"test.res"
  end
end

__END__
--- a/build.zig.zon
+++ b/build.zig.zon
@@ -4,8 +4,8 @@
     .fingerprint = 0xf8223bb821ba5ab2,
     .dependencies = .{
         .aro = .{
-            .url = "https://github.com/Vexu/arocc/archive/28502dfbe55fe83781dd8b93f13cffdd6e6c646c.tar.gz",
-            .hash = "aro-0.0.0-JSD1QkLlOQAV8lE0F2NNeGuf4zmZDP562PrThAuC13RA",
+            .url = "https://github.com/Vexu/arocc/archive/393207386481be2d6319ddaea5b111d1a09894c2.tar.gz",
+            .hash = "aro-0.0.0-JSD1QpWCNwAHCON1wfPICSR2IgJ1mzXc31TuEvEcZPc9",
         },
         .compressed_mingw_includes = .{
             .url = "https://github.com/squeek502/compressed_mingw_includes/releases/download/1.0.3/compressed_mingw_includes.tar",
--- a/src/cvtres.zig
+++ b/src/cvtres.zig
@@ -383,7 +383,7 @@
 fn writeSymbol(writer: *std.Io.Writer, symbol: std.coff.Symbol) !void {
     try writer.writeAll(&symbol.name);
     try writer.writeInt(u32, symbol.value, .little);
-    try writer.writeInt(u16, @intFromEnum(symbol.section_number), .little);
+    try writer.writeInt(i16, @intFromEnum(symbol.section_number), .little);
     try writer.writeInt(u8, @intFromEnum(symbol.type.base_type), .little);
     try writer.writeInt(u8, @intFromEnum(symbol.type.complex_type), .little);
     try writer.writeInt(u8, @intFromEnum(symbol.storage_class), .little);
