import std.stdio, std.string, std.process, std.file, std.algorithm;
import std.datetime : abs, SysTime;

bool NOB_LOG = false; // enable/disable nob log messages

int main() {
    const string projName = getcwd().split('/')[$ - 1]; // derive from root
    const string dirBin = "bin";

    // init -------------------------------------------------------------------

    string gitHash, gitTag, pathExe;
    string stdoutBuf, stderrBuf;

    rebuildSelf(CompilerKind.LDC);

    NobCmd cmd = new NobCmd();

    // fetch version details --------------------------------------------------

    cmd.append(["git", "rev-parse", "--short=7", "HEAD"]);
    if (cmd.run(stdoutBuf, stderrBuf) != 0) {
        nobLog(LogLevel.Error, "failed to fetch git version details");
        return 1;
    }
    gitHash = stdoutBuf.strip();

    cmd.reset(), cmd.append(["git", "describe", "--tags", "--abbrev=0"]);
    if (cmd.run(stdoutBuf, stderrBuf) != 0) {
        nobLog(LogLevel.Error, "failed to fetch git version details");
        return 1;
    }
    gitTag = stdoutBuf.strip();

    // compile ----------------------------------------------------------------

    cmd.reset(CompilerKind.LDC);

    if (!cmd.mkDirIfNotExists(dirBin)) {
        stderr.writeln("Error: failed to create build directory");
        return 1;
    }

    pathExe = format("./%s/%s-%s-%s", dirBin, projName, gitTag, gitHash);
    cmd.appendDest(pathExe);
    cmd.appendDefaultFlags();
    cmd.appendSourceDir("src", "*.d");

    if (cmd.run() != 0)
        return 1;

    // run --------------------------------------------------------------------

    cmd.reset();
    cmd.append(pathExe);
    return cmd.run();
}

/*
===============================================================================
===============================================================================

   nob.d: Single-file solution for writing build recipes in D.

   Author: Simon Danielsson <contact@simondanielsson.se>
   Mirror: https://github.com/simon-danielsson/nob.d
   Written: 2026
   License: MIT

   A rudimentary version of `nob.h` for the D programming language.
   Usage should be self-explanatory.

   Original project: https://github.com/tsoding/nob.h

*/

enum CompilerKind {
    DMD,
    GDC,
    LDC,
    None,
}

class Compiler {

    private {
        CompilerKind _kind;
    }

    this(CompilerKind kind) {
        _kind = kind;
    }

public:

    string[] defaultFlags() const {
        switch (_kind) {
        case CompilerKind.DMD:
            return ["-O", "-g", "-w"];
        case CompilerKind.GDC:
            return ["-g", "-O2", "-Wall", "-Wextra"];
        case CompilerKind.LDC:
            return ["--O2", "-g", "-w"];
        default:
            throw new NobCmdException("You forgot to specify the compiler! :(");
        }
    }

    string outputFileFlag() const {
        switch (_kind) {
        case CompilerKind.DMD:
            return "--of=";
        case CompilerKind.GDC:
            throw new NobCmdException("Not implemented yet");
        case CompilerKind.LDC:
            return "--of=";
        default:
            throw new NobCmdException("You forgot to specify the compiler! :(");
        }

    }

    string name() const {
        switch (_kind) {
        case CompilerKind.DMD:
            return "dmd";
        case CompilerKind.GDC:
            return "gdc";
        case CompilerKind.LDC:
            return "ldc2";
        default:
            throw new NobCmdException("You forgot to specify the compiler! :(");
        }
    }
}

final class NobCmd {
    private {
        string[] _cmdBuf;
        Compiler _compiler;
    }

    this(CompilerKind kind = CompilerKind.None) {
        _compiler = new Compiler(kind);
        if (kind != CompilerKind.None)
            append(_compiler.name());
        cdIntoCurrentDirectory();
    }

    void cdIntoCurrentDirectory() {
        chdir(getcwd());
    }

public:

    void reset(CompilerKind kind = CompilerKind.None) {
        _cmdBuf = [];
        _compiler = new Compiler(kind);
        if (kind != CompilerKind.None)
            append(_compiler.name());
        cdIntoCurrentDirectory();
    }

    /// Appends default compile flags depending on chosen compiler.
    void appendDefaultFlags() {
        append(_compiler.defaultFlags());
    }

    /// Returns exit-code
    int run(bool printOutput = true) {
        nobLog(LogLevel.Info, format("running '%s'...", this.asString()));
        Pid pid;
        if (printOutput)
            pid = spawnProcess(_cmdBuf,
                std.stdio.stdin,
                std.stdio.stdout,
            );
        else
            pid = spawnProcess(_cmdBuf,);
        return wait(pid);
    }

    // Overload to redirect stdout/err
    int run(ref string stdoutBuf, ref string stderrBuf) {
        stdoutBuf = "", stderrBuf = "";
        nobLog(LogLevel.Info, format("running '%s'...", this.asString()));
        auto pipe = pipeProcess(_cmdBuf,
            Redirect.stdout | Redirect.stderr
        );
        foreach (line; pipe.stdout.byLine)
            stdoutBuf ~= line.idup;
        foreach (line; pipe.stderr.byLine)
            stderrBuf ~= line.idup;
        return wait(pipe.pid);
    }

    /// Abstracts away input file flag from chosen compiler (if any).
    void appendSource(string file) {
        nobLog(LogLevel.Info, format("appended source '%s'.", file));
        append(file);
    }

    void appendSource(string[] files) {
        nobLog(LogLevel.Info, format("appended sources %s.", files));
        append(files);
    }

    /** Recursively collects the paths of all files with extension `ext`
      within directory `dir`, and appends them to the command buffer.*/
    void appendSourceDir(string dir, string ext) {
        string[] files;
        auto dFiles = dirEntries(dir, SpanMode.depth).filter!(f =>
                !f.name.endsWith(ext));
        foreach (d; dFiles) {
            if (!d.isDir())
                appendSource(d.name), files ~= d.name;
        }
        nobLog(LogLevel.Info, format("collected and appended files %s with extension '%s' from directory '%s'.", files, ext, dir));
    }

    /// Abstracts away the output file flag from chosen compiler.
    void appendDest(string dest) {
        append(format("%s%s", _compiler.outputFileFlag(), dest.strip()));
        nobLog(LogLevel.Info, format("defined output destination '%s'.",
                dest));
    }

    void output(string _) {
        throw new NotImplementedException("output");
    }

    void append(string cmd) {
        _cmdBuf ~= cmd;
    }

    void append(string[] cmd) {
        _cmdBuf ~= cmd;
    }

    bool mkDirIfNotExists(string dir) {
        if (!exists(dir)) {
            try {
                mkdir(dir);
                nobLog(LogLevel.Info, format("new directory '%s' was created.",
                        dir));
            } catch (Exception e) {
                return false;
            }
        }
        return true;
    }

    string asString() const {
        string op;
        foreach (string s; _cmdBuf)
            op ~= format("%s ", s);
        return op.strip();
    }

    // public void goRebuildYourself() {
    // }
}

class NotImplementedException : Exception {
    this(string msg, string file = __FILE__, size_t line = __LINE__) {
        super(msg, file, line);
    }
}

class NobCmdException : Exception {
    this(string msg, string file = __FILE__, size_t line = __LINE__) {
        super(msg, file, line);
    }
}

enum LogLevel {
    Error,
    Warning,
    Info,
}

void nobLog(LogLevel lvl, string msg) {
    if (!NOB_LOG)
        return;
    string lvlStr = format("%s", lvl).toLower();
    stderr.writefln("nob-%s: %s", lvlStr, msg);
}

/// Enables automatic rebuild of `./nob` binary. It detects if nob.d was
/// updated, auto rebuilds it, then runs it again.
void rebuildSelf(CompilerKind kind) {
    SysTime nobExeModTime, nobExeAccTime, nobBuildModTime, nobBuildAccTime;
    getTimes("nob", nobExeAccTime, nobExeModTime);
    getTimes("nob.d", nobBuildAccTime, nobBuildModTime);

    if (nobBuildModTime >= nobExeModTime) {
        // explicit overrides for NOB_LOG here
        bool nobLogOld = NOB_LOG;
        NOB_LOG = true;
        nobLog(LogLevel.Info, "rebuilding...");
        NOB_LOG = false;
        NobCmd compile = new NobCmd(kind);
        compile.appendDefaultFlags();
        compile.appendDest("nob");
        compile.appendSource("nob.d");
        compile.run();

        import std.file : remove;

        try {
            remove("./nob.o");
        } catch (Exception e) {

        }
        NOB_LOG = nobLogOld;
    }
}
