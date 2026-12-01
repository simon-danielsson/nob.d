/*
   imports go here
   ...
*/

bool NOB_LOG = false; // enable/disable nob log messages

bool RUN = true;

string[] programArguments = [];

struct BuildType {
    string name;
    string[] compilationFlags;
}

int main(string[] args) {
    rebuildSelf(CompilerKind.LDC);

    string[] compilationFlagsConstant = ["-Jembedded", "-w"];

    enum BuildType typeDebug = BuildType(name: "debug", compilationFlags: [
        "-d-debug", "-fsanitize=address", "--d-version=debug"
    ]);
    enum BuildType typeRelease = BuildType(name: "release", compilationFlags: [
        "-O3", "--release", "--d-version=release",
    ]);
    enum BuildType typeTest = BuildType(name: "test", compilationFlags: [
        "--unittest", "--main", "-fsanitize=address", "--d-version=test",
    ]);

    BuildType typeBuild;

    // arg parsing ------------------------------------------------------------

    if (args.length < 2) {
        typeBuild = typeDebug;
    } else {
        bool captureProgramArguments = false;
        foreach (string arg; args) {
            if (arg == "--") {
                captureProgramArguments = true;
                continue;
            }
            if (captureProgramArguments) {
                programArguments ~= arg.strip();
                continue;
            }
            switch (arg) {
            case "-n", "--no-run":
                RUN = false;
                break;
            case "-v", "--verbose":
                NOB_LOG = true;
                break;
            case "help", "-h", "--help":
                printHelp();
                return 0;
            case typeRelease.name:
                typeBuild = typeRelease;
                break;
            case typeTest.name:
                typeBuild = typeTest;
                break;
            case typeDebug.name:
            default:
                typeBuild = typeDebug;
                break;
            }
        }
    }

    // init -------------------------------------------------------------------

    const string projName = getcwd().split('/')[$ - 1]; // derive from root
    const string dirBin = "bin";

    string pathExe;

    NobCmd cmd = new NobCmd();

    string gitHash, gitTag;
    if (!getGitHash(cmd, gitHash))
        return 1;
    if (!getGitTag(cmd, gitTag))
        return 1;

    pathExe = format("./%s/%s-%s-%s-%s", dirBin, projName, typeBuild.name, gitTag, gitHash);

    // embedded files -----------------------------------------------------------

    if (!cmd.mkDirIfNotExists("embedded")) {
        nobLog(LogLevel.Error, "failed to create directory");
        return 1;
    }

    {
        File f = File("embedded/_env_buildType.txt", "w");
        f.write(typeBuild.name);
    }
    {
        File f = File("embedded/_env_gitHash.txt", "w");
        f.write(gitHash);
    }
    {
        File f = File("embedded/_env_gitTag.txt", "w");
        f.write(gitTag);
    }
    {
        File f = File("embedded/_env_projName.txt", "w");
        f.write(projName);
    }

    // compile ----------------------------------------------------------------

    cmd.reset(CompilerKind.LDC);

    if (!cmd.mkDirIfNotExists(dirBin)) {
        nobLog(LogLevel.Error, "failed to create directory");
        return 1;
    }

    cmd.appendDest(pathExe);
    cmd.append(compilationFlagsConstant);
    cmd.append(typeBuild.compilationFlags);
    cmd.appendSourceDir("src", "*.d");

    if (cmd.run() != 0)
        return 1;
    nobLog(LogLevel.Info, "compilation completed!");

    // run --------------------------------------------------------------------

    if (RUN) {
        cmd.reset();
        cmd.append(pathExe);
        cmd.append(programArguments);
        return cmd.run();
    }
    return 0;
}

bool getGitHash(ref NobCmd cmd, ref string buf) {
    string stderrBuf;
    cmd.reset(), cmd.append(["git", "rev-parse", "--short=7", "HEAD"]);
    if (cmd.run(buf, stderrBuf) != 0) {
        nobLog(LogLevel.Error, "failed to fetch git version details");
        return false;
    }
    buf = buf.strip();
    return true;
}

bool getGitTag(ref NobCmd cmd, ref string buf) {
    string stderrBuf;
    cmd.reset(), cmd.append(["git", "describe", "--tags", "--abbrev=0"]);
    if (cmd.run(buf, stderrBuf) != 0) {
        nobLog(LogLevel.Error, "failed to fetch git version details");
        return false;
    }
    buf = buf.strip();
    return true;
}

void printHelp() {
    writeln("Usage: ./nob [options|commands]");
    writeln("Execute without options to compile and run a standard build.");
    writeln("Program arguments are passed after a divider '--'.");
    writeln("Commands:");
    writeln("(none)               Build with standard+debug flags.");
    writeln("release              Build with standard+release flags.");
    writeln("test                 Build with standard+test flags (--unittest).");
    writeln("Options:");
    writeln("-n, --no-run         Don't run program after build.");
    writeln("-v, --verbose        Enable verbose build details.");
    writeln("-h, --help           Display help.");
}

/*
   rest of nob.d goes here
   ...
*/
