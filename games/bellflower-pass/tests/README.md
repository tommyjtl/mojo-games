# Reproduction notes

Run the commands in the [game README](../README.md) from the repository root. The tests are local. `verify.sh` refreshes evidence files of the same names and runs a windowed safe replay with sound before cross-linking. The additional Auto timing log uses `./build/host/bellflower-pass --demo --line auto` from the root. `capture.sh` uses the three saved files, [frames.tsv](frames.tsv) and the native offline mixer. It writes the frames and movie to evidence and intermediate raw streams to ignored build paths.

The finite pad harness advances a synthetic clock by one tick on each iteration and replaces the sleep and display callbacks. The actual SDL event adapter, controls, game and drawing run for all 30,825 input samples. This test has no pacing significance. The paced binary uses the real clock and SDL audio. The keyboard test sends only to its own Cocoa event queue. No keyboard accessibility permission is needed.

The menu harness selects Auto and confirms it, pauses, resumes and returns with B. It then selects Timed and Relaxed separately. The 192-tick camera move is additional to the 120 ticks of selection time and one confirmation tick in the opening trace.

The three end ticks in [pad.sh](pad.sh) and frame samples are regression fixtures for these physics settings. After a deliberate change, check the event log and compare both sides of each transition before moving any fixture.

## Manual retest

- Before explaining the route, show a new player the fork approach. Ask them to point out both exits and where the tires should touch.
- Have them coast, brake before the long turn, then repeat on the slab. Ask what told them to brake and whether they wanted another try. Try the eight-way hat separately.
- Hold sprint into a fall. Confirm the prompt waits through the hold. Release, tap once, keep holding on the new attempt and confirm a full meter until another press. Check that the split restarts and the crash remains.
- Listen for pedaling becoming freewheel, different tires on turf and rock, skid, the impact, a quiet gap, birds and water. Check muted play. Repeat with physical controls and a real display before scoring feel.
- On an authorized board run, compare the saved inputs and event ticks before comparing the same captured frames. Record actual output size and presentation backend, then measure the full safe replay with audio, including tail stalls and interruptions.
