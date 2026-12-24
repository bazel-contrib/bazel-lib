package common

import (
	"os"
	"path/filepath"
	"runtime"
	"testing"
)

func TestCopyPreservesPermissionBits(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("Windows has no POSIX permission bits; os.Chmod only toggles read-only")
	}
	dir := t.TempDir()
	for _, mode := range []os.FileMode{0o755, 0o644, 0o555, 0o444} {
		src := filepath.Join(dir, "src-"+mode.String())
		if err := os.WriteFile(src, []byte("x"), 0o600); err != nil {
			t.Fatal(err)
		}
		if err := os.Chmod(src, mode); err != nil {
			t.Fatal(err)
		}
		// A link to the source, as Bazel stages inputs in a sandbox.
		link := filepath.Join(dir, "link-"+mode.String())
		if err := os.Symlink(src, link); err != nil {
			t.Fatal(err)
		}
		info, err := os.Stat(link)
		if err != nil {
			t.Fatal(err)
		}
		dst := filepath.Join(dir, "dst-"+mode.String())
		Copy(NewCopyOpts(link, dst, info, false, false, false))
		got, err := os.Lstat(dst)
		if err != nil {
			t.Fatal(err)
		}
		if !got.Mode().IsRegular() || got.Mode().Perm() != mode {
			t.Errorf("copy of a %v file: got %v, want a regular file with %v", mode, got.Mode(), mode)
		}
	}
}
