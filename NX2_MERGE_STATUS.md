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

## Remaining files
- [ ] `src/common/CMakeLists.txt` (3 hunks)
- [ ] `src/common/fiber.cpp` (3 hunks)
- [ ] `src/common/host_memory.cpp` (3 hunks)
- [ ] `src/common/host_memory.h` (2 hunks)
- [ ] `src/common/thread.cpp` (6 hunks)
- [ ] `src/core/arm/dynarmic/arm_dynarmic_64.cpp` (4 hunks)
- [ ] `src/core/core_timing.cpp` (2 hunks)
- [ ] `src/core/device_memory_manager.h` (2 hunks)
- [ ] `src/core/device_memory_manager.inc` (8 hunks)
- [ ] `src/core/file_sys/patch_manager.cpp` (1 hunks)
- [ ] `src/core/file_sys/vfs/vfs_real.cpp` (1 hunks)
- [ ] `src/core/hle/kernel/k_memory_manager.cpp` (1 hunks)
- [ ] `src/core/hle/kernel/physical_core.cpp` (2 hunks)
- [ ] `src/core/hle/kernel/physical_core.h` (2 hunks)
- [ ] `src/core/hle/kernel/svc.cpp` (3 hunks)
- [ ] `src/core/hle/service/am/frontend/applet_software_keyboard.cpp` (1 hunks)
- [ ] `src/core/hle/service/am/service/display_controller.cpp` (1 hunks)
- [ ] `src/core/hle/service/audio/audio_device.cpp` (1 hunks)
- [ ] `src/core/hle/service/audio/audio_device.h` (1 hunks)
- [ ] `src/core/hle/service/audio/audio_renderer.cpp` (1 hunks)
- [ ] `src/core/hle/service/audio/hardware_opus_decoder_manager.cpp` (1 hunks)
- [ ] `src/core/hle/service/filesystem/fsp/fs_i_storage.cpp` (1 hunks)
- [ ] `src/core/hle/service/kernel_helpers.cpp` (3 hunks)
- [ ] `src/core/hle/service/kernel_helpers.h` (1 hunks)
- [ ] `src/core/hle/service/ns/platform_service_manager.cpp` (2 hunks)
- [ ] `src/core/hle/service/nvdrv/devices/nvhost_as_gpu.cpp` (1 hunks)
- [ ] `src/core/hle/service/nvdrv/devices/nvhost_ctrl.cpp` (2 hunks)
- [ ] `src/core/hle/service/nvdrv/nvdrv_interface.cpp` (2 hunks)
- [ ] `src/core/hle/service/nvdrv/nvdrv_interface.h` (1 hunks)
- [ ] `src/core/hle/service/server_manager.cpp` (2 hunks)
- [ ] `src/core/hle/service/service.cpp` (4 hunks)
- [ ] `src/core/hle/service/service.h` (1 hunks)
- [ ] `src/core/memory.cpp` (10 hunks)
- [ ] `src/core/memory.h` (1 hunks)
- [ ] `src/dynarmic/src/dynarmic/CMakeLists.txt` (1 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/block_range_information.cpp` (3 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/block_range_information.h` (2 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/a32_emit_x64.cpp` (3 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/a64_emit_x64.cpp` (2 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/a64_emit_x64.h` (1 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/a64_emit_x64_memory.cpp` (1 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/a64_interface.cpp` (3 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/block_of_code.cpp` (2 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/emit_x64.cpp` (2 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/emit_x64.h` (1 hunks)
- [ ] `src/dynarmic/src/dynarmic/backend/x64/emit_x64_vector.cpp` (1 hunks)
- [ ] `src/dynarmic/src/dynarmic/interface/exclusive_monitor.h` (1 hunks)
- [ ] `src/shader_recompiler/CMakeLists.txt` (1 hunks)
- [ ] `src/shader_recompiler/backend/glasm/emit_glasm_memory.cpp` (1 hunks)
- [ ] `src/shader_recompiler/backend/glsl/emit_glsl_atomic.cpp` (1 hunks)
- [ ] `src/shader_recompiler/backend/glsl/emit_glsl_instructions.h` (1 hunks)
- [ ] `src/shader_recompiler/backend/spirv/emit_spirv_atomic.cpp` (2 hunks)
- [ ] `src/shader_recompiler/backend/spirv/emit_spirv_instructions.h` (2 hunks)
- [ ] `src/shader_recompiler/backend/spirv/emit_spirv_special.cpp` (3 hunks)
- [ ] `src/shader_recompiler/backend/spirv/emit_spirv_undefined.cpp` (2 hunks)
- [ ] `src/shader_recompiler/backend/spirv/emit_spirv_warp.cpp` (1 hunks)
- [ ] `src/shader_recompiler/backend/spirv/spirv_emit_context.cpp` (11 hunks)
- [ ] `src/shader_recompiler/backend/spirv/spirv_emit_context.h` (3 hunks)
- [ ] `src/shader_recompiler/environment.h` (2 hunks)
- [ ] `src/shader_recompiler/frontend/ir/ir_emitter.cpp` (1 hunks)
- [ ] `src/shader_recompiler/frontend/ir/ir_emitter.h` (1 hunks)
- [ ] `src/shader_recompiler/frontend/ir/opcodes.cpp` (2 hunks)
- [ ] `src/shader_recompiler/frontend/ir/opcodes.h` (2 hunks)
- [ ] `src/shader_recompiler/frontend/ir/program.h` (1 hunks)
- [ ] `src/shader_recompiler/frontend/maxwell/translate/impl/atomic_operations_global_memory.cpp` (2 hunks)
- [ ] `src/shader_recompiler/frontend/maxwell/translate_program.cpp` (1 hunks)
- [ ] `src/shader_recompiler/ir_opt/global_memory_to_storage_buffer_pass.cpp` (2 hunks)
- [ ] `src/shader_recompiler/ir_opt/passes.h` (1 hunks)
- [ ] `src/shader_recompiler/ir_opt/texture_pass.cpp` (10 hunks)
- [ ] `src/shader_recompiler/shader_info.h` (5 hunks)
- [ ] `src/video_core/CMakeLists.txt` (1 hunks)
- [ ] `src/video_core/buffer_cache/buffer_cache.h` (33 hunks)
- [ ] `src/video_core/buffer_cache/buffer_cache_base.h` (6 hunks)
- [ ] `src/video_core/dma_pusher.cpp` (10 hunks)
- [ ] `src/video_core/dma_pusher.h` (1 hunks)
- [ ] `src/video_core/engines/engine_upload.h` (1 hunks)
- [ ] `src/video_core/engines/fermi_2d.cpp` (1 hunks)
- [ ] `src/video_core/engines/kepler_compute.cpp` (2 hunks)
- [ ] `src/video_core/engines/maxwell_3d.cpp` (6 hunks)
- [ ] `src/video_core/engines/maxwell_3d.h` (2 hunks)
- [ ] `src/video_core/engines/maxwell_dma.cpp` (3 hunks)
- [ ] `src/video_core/engines/puller.cpp` (1 hunks)
- [ ] `src/video_core/fence_manager.h` (5 hunks)
- [ ] `src/video_core/gpu.cpp` (4 hunks)
- [ ] `src/video_core/gpu_thread.cpp` (5 hunks)
- [ ] `src/video_core/host1x/gpu_device_memory_manager.cpp` (1 hunks)
- [ ] `src/video_core/host1x/syncpoint_manager.cpp` (1 hunks)
- [ ] `src/video_core/host_shaders/CMakeLists.txt` (1 hunks)
- [ ] `src/video_core/host_shaders/astc_decoder.comp` (1 hunks)
- [ ] `src/video_core/macro.cpp` (2 hunks)
- [ ] `src/video_core/memory_manager.cpp` (6 hunks)
- [ ] `src/video_core/query_cache/query_cache.h` (2 hunks)
- [ ] `src/video_core/query_cache/query_cache_base.h` (1 hunks)
- [ ] `src/video_core/shader_cache.cpp` (2 hunks)
- [ ] `src/video_core/shader_cache.h` (1 hunks)
- [ ] `src/video_core/shader_environment.cpp` (5 hunks)
- [ ] `src/video_core/shader_environment.h` (2 hunks)
- [ ] `src/video_core/shader_notify.h` (1 hunks)
- [ ] `src/video_core/texture_cache/descriptor_table.h` (1 hunks)
- [ ] `src/video_core/texture_cache/image_info.h` (2 hunks)
- [ ] `src/video_core/texture_cache/image_view_base.cpp` (1 hunks)
- [ ] `src/video_core/texture_cache/texture_cache.h` (31 hunks)
- [ ] `src/video_core/texture_cache/util.cpp` (8 hunks)
- [ ] `src/video_core/texture_cache/util.h` (1 hunks)
- [ ] `src/video_core/textures/astc.h` (1 hunks)
- [ ] `src/video_core/textures/decoders.cpp` (11 hunks)
- [ ] `src/video_core/textures/decoders.h` (2 hunks)
