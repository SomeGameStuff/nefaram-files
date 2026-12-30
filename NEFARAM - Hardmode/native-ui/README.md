# Runtime menu API integration

Original AHM C++ logic uses the installed movie's Scaleform objects; no source or
compiled movie from SkyUI, Dear Diary or a UI patch is shipped. It uses a tiny
invisible callback clip on supported menus, with a bounded recursive field walk
and Magic-specific list filtering. The callback holds only its menu name, never
an engine/movie pointer beyond the current call. Work is on the UI task/movie
thread. No task self-requeues into the queue being drained. The movie owns the
callback lifetime. Spell identifiers retained in list entries are unchanged.

CommonLibSSE-NG v4.39.3, commit 635c416802c801c2f9b6ca37dabf9682f852f763,
is used under MIT. Exact grants and linked-binary hashes are in the repository
ownership-policy. Full dependency notices ship under Docs/ActuallyHardMode/Licenses.
Later upstream releases are not covered by this review. Original logic in this
directory is MIT; this does not relicense unrelated repository projects.

Build with Visual Studio 2022 C++23, CMake and the repository vcpkg toolchain.
Set AHM_COMMONLIB_ROOT to that pinned source checkout; dependencies are resolved
by the pinned native-ui/vcpkg.json baseline. Output is the public module DLL.
The original core test exercises menu/field selection, reverse filtering,
identifier preservation, nonfinite values and bounds without loading the game.
Compilation and core tests cannot establish the DLL loads or that the installed
movie exposes all expected fields. First-frame rendering, menu reopening,
search/All, input and controller acceptance remain mandatory copied-save tests.
Only Skyrim 1.6.1170 is declared supported; incompatible runtimes are refused.
