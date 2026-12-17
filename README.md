# Side By Side

Work in progress game for taiyaki mini gamejam. 

## Dependencies

**raylib + raygui** - https://www.raylib.com

Im using raylib submodule, cause compiling had some issues on my machine. 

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

## Licence

MIT except for all files derivated from karl-zylinski/odin-raylib-web

Check out [LICENCE](./LICENCE)


## Credits
- Music made by: [Maty Libo](https://www.instagram.com/libo.matyas/)
- Font used: [tiny5](https://fonts.google.com/specimen/Tiny5)
- Starting template: [github.com/karl-zylinski/odin-raylib-web](https://github.com/karl-zylinski/odin-raylib-web)