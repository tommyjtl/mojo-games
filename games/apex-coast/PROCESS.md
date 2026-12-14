# Apex Coast · Development notebook

Reconstructed December 13, 2026 from the December 12 experiment record,
the source introduced in `50333e8` and the saved bridge frame. The initial
request, exact order of early edits, builder and reviewer model IDs,
effort and development cost are unknown.

## Question and setup

Could the same Mojo game simulate and draw a 2.4 km time trial on an
Apple silicon Mac and a physical UNO Q? A repeatable lap would let us
compare the two machines at the same points on the circuit.
[Experiment record](RESULTS.md)

## Development log

### Native launch

Mojo 1.2.0 rejected the exported C-style main returning a status. The
working build starts in C and calls Mojo's exported `play`. SDL handles
window events, presentation and the audio queue. Mojo owns the simulation,
the automatic driver and the drawing decisions. Both linkers accepted
this boundary. [Implementation notes](RESULTS.md#mojo-implementation)

### Frame pacing

The initial Mac CPU run averaged 52.92 FPS. Scheduling against elapsed
time kept small sleep delays from accumulating. The final CPU result
was 60.03 FPS. An interrupted Metal run was excluded and a complete
lap was recorded. [Timing table](RESULTS.md#measurement) · [Scheduler](src/game.mojo)

### Controls and replay

Independent review found that Start did nothing on the title screen
and that the countdown advanced after focus loss. After the fixes, a
virtual controller exercised those transitions and the paused captures
matched. The pilot finished in 4,802 racing ticks with zero contacts on
both machines. [Checks](RESULTS.md#checks-and-open-questions)

## Asset creation

The [reference comparison](REFERENCES.md) and [asset credits](CREDITS.md)
were added on December 13. A fresh Mac CPU capture at tick 2,770 matched
the saved bridge BMP checksum. [Recorded hashes](RESULTS.md#sha-256-receipts)

The chase camera sees the Kestrel from behind. The drawing routine builds
its body, tires and wing from colored polygons around the rear axle.
Steering skews the model and distance moves the tire highlights. The road
projects 86 sections four metres apart, with curves and height supplied
by the course functions. Repeated shapes form palms and bridge towers.
[Car](src/car.mojo) · [Road](src/road.mojo) · [Scenery](src/scenery.mojo)

The game draws lettering from seven-row glyphs and synthesizes the engine,
tire noise and finish tones at 48 kHz. [Lettering](src/typeface.mojo) ·
[Sound](src/sound.mojo)

## Review and evidence

The software captures at step 2,770 matched across machines. The UNO Q
OpenGL capture differed at seven pixels. The results include checksums.
[Bridge frame](coast.png) · [Reproduction commands](README.md#try-the-experiment) ·
[Results](RESULTS.md)

## Lessons

### Frame pacing under a cap

When a paced game falls short of 60 FPS, compare elapsed time with the
next presentation deadline. Replay the same lap and inspect p95 and the
worst interval alongside the mean. The final Mac Metal run averaged
60.02 FPS but still had a 47.59 ms interval. The cap leaves peak throughput
unknown. [Measurements](RESULTS.md#measurement)

### Input transitions

Include the title and countdown in controller tests. Lose focus during
the countdown, compare frozen frames, resume and restart. Later tests
in Floodline exercised focus loss during flight too.
[Apex Coast checks](RESULTS.md#checks-and-open-questions) · [Floodline controller test](../floodline/tests/controller.c)

## Open questions

Physical controller feel, audible quality through the finish, panel
legibility and enjoyment still need a player. Live handoff from the demo
remains a proposal. [Player and auto modes](PLAY-MODES.md)
