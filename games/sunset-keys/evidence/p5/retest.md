# Sunset Keys · Independent Mac retest, 15 December 2026

**All three reported defects pass on the clean build.** Original verdict and scores unchanged. Tested only these sequences with `--replay` and `--frames` on the M3 Max at 640 × 480. Binary `build/keys/p5/clean/build/host/sunset-keys`, SHA-256 `05dc63cd4a8c23f7b541081234409ad85e56886acb8e7ef6a6f23967f43b7f1b`. Native PNGs, contact sheets, logs and input variants are in `fixed/`.

- **Pass · Ferry.** In `window-turn.keys` the view is still steeply overhead at 620 and 750, but the courier and pickup cue remain visible. The reel is accepted at 750. The courier stays visible through the full `booth.keys` orbit and its reverse, sampled every four ticks from 280 through 712, with native checks at 405, 440 and 515. The new stopping point is 0.46 m farther from the kiosk.
- **Pass · Cinema.** Checked P4 `deliver.keys` at 5360–5560 every four ticks and every tick at 5428–5432. The marquee stays above the open door and courier throughout the former obstruction. Braking six ticks earlier shifts parking by 0.80 m and also preserves the view.
- **Pass · Exit cue.** On `probe.keys`, STOP TO EXIT at 1160 changes to E EXIT / W DRIVE by 1168 and remains correct at 1240. E at 1242 starts the exit, completed by 1441 without moving the wagon. Pressing E 16 ticks earlier gives the same correct recovery.
