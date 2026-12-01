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
    
See the [examples](./examples/) for a practical walkthrough.
   
### 1. Clone [nob.d](./nob.d) into your projects root folder.
     
### 2. Write your build script inside its `main()` function.
       
``` d
/*
   imports go here
   ...
*/

int main() {
    rebuildSelf(CompilerKind.LDC);

    const string prgName = "my_program";

    NobCmd cmd = new NobCmd();

    cmd.append("ldc2");
    cmd.append(format("--of=%s", prgName));
    cmd.append("-w");
    cmd.append("main.d");

    return cmd.run();
}

/*
   rest of nob.d goes here
   ...
*/
```
    
### 3. Bootstrap nob and run it for the first time.
   
``` bash
ldc2 --of=nob nob.d && rm *.o && ./nob
```
   
### 4. Study the source-code if you're ever feeling stuck.
   
### 5. Success!

---
<div id="license"></div>
  
## License
  
This project is licensed under the [MIT License](./LICENSE).  
