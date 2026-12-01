// nob.d (example 1: basic)

import std.stdio, std.string, std.process, std.file, std.algorithm;
import std.datetime : abs, SysTime;

bool NOB_LOG = false;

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
