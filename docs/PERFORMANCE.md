# Territory update benchmark — v0.4.4

This is a repeatable, synthetic **CPU-side** comparison, not a Windows GPU FPS claim. At the same six-faction test scenario (50 active spreading pulses, 9 maximum captures per front per pulse, equal soldier commitments), measure the simulation step plus the map's CPU texture/border update. The old version executes its original complete resize/contour rebuild; the newer version executes the incremental update. Headless rendering uses a dummy renderer, so GPU upload/rasterization, driver overhead, OS scheduling, and actual player input latency on Windows are not measured.

| Metric | v0.4.3 | v0.4.4 |
|---|---:|---:|
| Ownership points | 5,760 | 12,960 |
| Changed points over benchmark | 2,626 | 2,697 |
| Median CPU update time | 40.62 ms | 1.44 ms |
| 95th percentile CPU update time | 44.50 ms | 1.72 ms |

Measured in the Linux development environment on 2026-12-17 with Godot 4.8. The v0.4.4 update also runs more frequently (75 ms instead of 180 ms at 1× speed) and interpolates its territory texture on the GPU. Actual FPS and feel still need Ali's PC playtest.

## Reproduce

Create a temporary checkout of each released tag, copy [bench_wave.gd](bench_wave.gd) into its `godot/tests/` directory (do not modify the releases), then run:

```bash
godot --headless --path godot --script res://tests/bench.gd
```

Use the filename `bench.gd` for the copied benchmark script. For actual graphics checks use `godot --path godot --script res://tests/visual_check.gd` on v0.4.4+, with a working OpenGL display. The final version passed local graphical checks at 1920×1080 and 1440×900 on Mesa software OpenGL and the automated Windows installer/release/download checks on GitHub Actions.
