# Side By Side

Really goofy game for taiyaki mini game jam with *interesting* graphics.

You need to solve puzzles in coop with friend. You both see different part of the level, so you need to communicate.

---

Its playable only in online mode, so you actually need someone to play with. Or you can open it in other tab and play alone, if you are lonely :(.

## Inspiration

I got really inspired by old minecraft coop adventure maps. *Diversity 2 my beloved*

I wanted to make more levels, but its kinda hard to design them. *just skill issue ig*

The bad graphics looks quite interesting, it gives it a bit of charm. Its probably just me idk

## How to play

1. First you need to connect to your friend. One of you must host it and give the other 4 digit number.

2. After connecting you just move using `WSAD`

3. You are either red or blue smiling box.

4. You can push boxes around. Box can activate trigger with the same color. Except brown box, it can activate any.

5. To complete level both players need to be standing their specific marked spots. They have same color as you

6. If you are stuck, think harder. Its not that hard *skill issue??*

## Screenshots

<p align="center">
  <img src="publish/1.png" width="24%" alt="Image 1" />
  <img src="publish/2.png" width="24%" alt="Image 2" />
  <img src="publish/3.png" width="24%" alt="Image 3" />
  <img src="publish/4.png" width="24%" alt="Image 4" />
  <img src="publish/5.png" width="24%" alt="Image 5" />
  <img src="publish/6.png" width="24%" alt="Image 6" />
  <img src="publish/7.png" width="24%" alt="Image 7" />
</p>

## Server

By default its connecting to `dev.kersonik.me:4644` for tcp and `dev.kersonik.me:4645` for web sockets. 

Its hosted by friend, so no need to worry. 

If you want to host it yourself, just clone the repo, navigate to server folder and run `uv run server` (you need python btw)

## Dependencies

**raylib + raygui** - https://www.raylib.com

## How to build

You need [odin](https://odin-lang.org/) compiler installed. (Working version [dev-2026-12](https://github.com/odin-lang/Odin/releases/tag/dev-2026-12))

1. Clone the repo
```bash
git clone --recurse-submodules --shallow-submodules https://github.com/AdamBurdik/side-by-side.git && cd side-by-side
```

2. Build for desktop (linux/macos)
```bash
./build_desktop.sh
```

2. Build for desktop (windows)
```bash
./build_desktop.bat
```

Executable will be located in build/desktop/side_by_side

3. Build for web (linux/macos)
```bash
./build_web.sh
```

3. Build for web (windows)
```bash
./build_web.bat
```

Web files will be located in build/web/

## AI Usage

I used it mainly as faster replacement for search engine. Also a bit for debugging, some wierd desync bugs were hard to track.

## Licence

MIT except for all files derivated from karl-zylinski/odin-raylib-web

Check out [LICENCE](./LICENCE)

## Credits
- Music made by: [Maty Libo](https://www.instagram.com/libo.matyas/)
- Font used: [tiny5](https://fonts.google.com/specimen/Tiny5)
- Starting template: [github.com/karl-zylinski/odin-raylib-web](https://github.com/karl-zylinski/odin-raylib-web)