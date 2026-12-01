<h1 align="center">nob.d</h1>
  
<p align="center">
  <em>Single-file solution for writing build recipes in D.</em>
</p>

<p align="center">
    <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" alt="MIT License" />
  <img src="https://img.shields.io/github/last-commit/simon-danielsson/nob.d/main?style=flat-square&color=blue" alt="Last commit" />
</p>
  
<p align="center">
  <a href="#info">Info</a> •
  <a href="#usage">Usage</a> •
  <a href="#license">License</a>
</p>  
  
---
<div id="info"></div>

## Info
  
**nob.d** (abbreviation for "nobuild") is a build-system written in order to avoid third-party build-systems. 
Note that this wasn't my idea. **nob.d** is my own rudimentary version of [nob.h](https://github.com/tsoding/nob.h) for the D programming language.

Here's a quote from the original `nob.h` repo (taken 2026-12-01): "The idea is that you should not need anything but a C compiler to build a C project. No make, no cmake, no shell, no cmd, no PowerShell etc. Only a C compiler. So with the C compiler you bootstrap your build system and then you use the build system to build everything else".
  
---
<div id="usage"></div>
  
## Usage
   
### 1. Clone [nob.d](./nob.d) into your projects root folder.
     
### 2. Write your build script inside its `main()` function
       
``` d
...

int main() {
    // rebuild nob binary automatically if changes are detected
    rebuildSelf(CompilerKind.LDC);

    // compile program

    NobCmd compile = new NobCmd(CompilerKind.LDC);

    compile.appendDefaultFlags();

    if (!compile.mkDirIfNotExists("bin")) {
        stderr.writeln("Error: failed to create build directory");
        return 1;
    }

    compile.appendDest("bin/program");

    compile.appendSourceDir("src", "*.d");

    if (compile.run() != 0)
        return 1;

    // run program

    NobCmd runBin = new NobCmd();
    runBin.append("./bin/program");
    return runBin.run();
}

...
```
    
### 3. Study the source-code if you're ever feeling stuck
   
### 4. Success

---
<div id="license"></div>
  
## License
  
This project is licensed under the [MIT License](./LICENSE).  
