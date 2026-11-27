Small experiments and toys built with WASM. A bunch of the code is just
copied from my other projects, most notably
http://github.com/boomlinde/music.

These could serve as minimal WASM examples. Some of them also use the web
audio API. They use a bunch of different strategies for communicating and
sharing data.

* **kaos** - parameterized chaos fractals
* **lsystem** - parameterized L-system fractals
* **vaxt** - plant generator
* **vind** - wind synthesizer
* **snipping** - crab rhythm sequencer
* **rain** - rain-on-tent-canvas simulator

Build with Zig 0.14.1 except **rain**, which uses 0.15.2.
YMMV with newer versions of Zig.
