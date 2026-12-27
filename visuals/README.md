# Visuals

`hemoglot.gif` is a 15.5 s animation made with
[Bloodshot](https://github.com/anomalyco/bloodshot).

To rebuild, copy `hemoglot.blood` into a Bloodshot checkout under
`src/examples/flagship/`, then run these there (the second needs `ffmpeg`):

```sh
./scripts/bloodshot render hemoglot target/hemoglot.mp4
ffmpeg -i target/hemoglot.mp4 -vf "fps=25,scale=960:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=96[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" hemoglot.gif
```

The strings in the film were formatted by Hemoglot and pasted in, so check them
again if formatting changes.

`banner.png` (1920 x 640) comes from `hemoglot_banner.blood`, built the same way:

```sh
./scripts/bloodshot verify hemoglot_banner
./target/hemoglot_banner --size 1920x640 --scale 2 --still banner.png --at f0
```
