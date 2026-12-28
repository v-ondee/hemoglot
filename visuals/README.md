# Visuals

`hemoglot.webp` is a 15.5 s animation made with
[Bloodshot](https://github.com/anomalyco/bloodshot).

It and the banner follow the look of [blood-lang.org](https://blood-lang.org/):
`hemoglot_style.blood` holds the colors, the faces (Anton and OpenMono, which
Bloodshot ships), the torn red stamps and the blocks made of tiny letters. Set
`LETTERS` to `false` there for an ordered dither instead.

To rebuild, copy `hemoglot.blood` and `hemoglot_style.blood` into a Bloodshot
checkout under `src/examples/flagship/`, then run these there (they also need `ffmpeg` and `img2webp` from libwebp):

```sh
./scripts/bloodshot render hemoglot target/hemoglot.mp4
mkdir -p target/hemoglot_frames
ffmpeg -i target/hemoglot.mp4 -vf "fps=25,scale=1440:-1:flags=lanczos" target/hemoglot_frames/%04d.png
img2webp -loop 0 -d 40 -lossy -q 82 -m 4 target/hemoglot_frames/*.png -o hemoglot.webp
```

The strings in the film were formatted by Hemoglot and pasted in, so check them
again if formatting changes.

`banner.png` (1920 x 640) comes from `hemoglot_banner.blood`, built the same way (it needs
`hemoglot_style.blood` too):

```sh
./scripts/bloodshot verify hemoglot_banner
./target/hemoglot_banner --size 1920x640 --scale 2 --still banner.png --at f0
```
