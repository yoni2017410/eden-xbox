# Eglantine (Switch 2) → Xbox merge: status

Work branch: `nx2-merge-wip`. It holds an **unfinished** merge of `Djihads80/Eglantine` branch
`nx2` (7c288d1f37) into `nx2-xbox`. Files listed below still contain conflict markers
(`<<<<<<<` / `=======` / `>>>>>>>`). This branch does not build; CI only builds `xbox-base` and
`nx2-xbox`.

## History of the branches
- `xbox-base`: JulianDr14/eden-xbox `main` (bf5a387f06), plus CI that builds on push and signs with
  a cached self-signed test certificate when the project secrets are absent.
- `nx2-xbox`: `xbox-base` + Eden 26a03d247 (2026-10-26), the Eden commit Eglantine's nx2 is based
  on. 32 conflicts resolved (see that merge commit's message).
- `nx2-merge-wip`: `nx2-xbox` + Eglantine nx2, in progress.

## Rules used so far
- Docs, `.github`, tests: Xbox side. Eglantine's extra workflows (Linux/macOS/Windows/Nix builds,
  dependabot) and its `.claude/skills` were removed so they don't run on this fork.
- Network (sockets, ssl, internal_network): Xbox side. Eglantine's changes there are multiplayer
  room and SSL fixes, not Switch 2 support.
- `src/yuzu_cmd`: Eglantine side (desktop only, not built for UWP).
- Additive conflicts (both sides added fields, files, functions): both.
- Where the Xbox port reworked a subsystem for the UWP sandbox (demand-committed DRAM backing,
  fibers, D3D12-specific caches) keep the Xbox implementation and add Eglantine's API on top, so
  Eglantine's Switch 2 code still compiles and calls something sensible.

## Done in session 2
- `src/common` (host memory: Xbox demand-commit kept, Eglantine cold hints added and a no-op on UWP;
  fibers and event waits: Xbox), all of `src/core` (Switch 2 SVC 0x80, swkbd 1310736/1441810,
  Switch 2 fonts, nvdrv prof-gpu and syncpoint shim, FS read speed for Switch 2, audio renderer
  shared manager, CNTPCT polling pause). Core memory keeps the Xbox page table and JIT read
  table; Eglantine's block-id spans and read traps are kept as code but not wired in.

## Next steps for the hard files
- `src/common/host_memory.{h,cpp}`: Xbox demand-commit + decommit clears must stay (Game-mode
  5 GiB budget). Add Eglantine's `HintCold`, `MarkUsed`, `MarkDirty`, `ForgetContents`,
  `ColdHintModeInEffect`, `OverrideColdHintMode`, `MemoryIsLow` on top; `HintCold` can be a
  no-op on UWP at first.
- `src/common/fiber.cpp`: keep Xbox `FiberStack`; Eglantine's change only avoids zero-filling
  stacks, which `FiberStack` may already do.
- `src/video_core/buffer_cache/*`, `texture_cache/*`: largest (33 and 31 hunks). Keep the Xbox
  caches and bring in Eglantine's Ampere/NX2 paths (`g_nx2_ampere`, `Nx2GpuMemoryRegistry`).
- `src/core/memory.cpp`, `device_memory_manager.inc`, `hle/kernel/*`: 12 GB layout
  (`memory_layout_mode=4`) and 6 cores; check against the Xbox memory guard.
- `src/dynarmic/*`: ARMv8.1–8.5 decoder additions vs the Xbox W^X JIT.
- `src/shader_recompiler/*`: Ampere SM86 lowering vs the Xbox D3D12 profile.

## Done in session 3
All conflict markers are resolved (shader_recompiler, video_core, then a merge of `nx2-xbox` for the
Berry branding and upstream fixes). Jadyx stays the base; Eglantine's Switch 2 work is merged in.
Main choices:
- Global memory (SPIR-V): Eglantine's routing; Xbox word-at-a-time path kept when descriptor
  aliasing is off (D3D12).
- Native tiling (Switch 2 GOBs): CPU swizzles take `native_tiling` plus the Xbox `linear_pitch` /
  `origin_z`; the D3D12 ASTC, BCn and block-linear unswizzle shaders take it too.
- DMA pusher, GPU thread: Eglantine (GPU split, front runs); Xbox register/cbuf runs kept for
  Switch 1 work, Xbox exception observer and Permafrost memory thread kept.
- Fence manager: Eglantine batching and skipped empty fences, Xbox early syncpoints, strict
  semaphore order and guest-visible counts.
- Buffer cache: Eglantine downloads (pending_download_ranges), read traps, bind memo; Xbox CPU
  write tracking (MarkCpuWritten), checkpoint readback, request limit, GpuWrittenPages.
- Texture cache: Xbox GC (backend policy), checkpoint, render target inheritance, upload row
  layout; Eglantine sparse/layer uploads, batched downloads, clear-overwritten targets.

## Next
- Build on CI (`nx2-merge-wip` now builds on push, with `-k 0` to list every error).
- D3D12 runtime: Eglantine handle programs (textures read from storage buffers) and task/mesh
  shaders have no D3D12 path yet.
