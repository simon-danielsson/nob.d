module env;

import std.stdio, std.string;

string envName = import("_env_projName.txt").strip();
string envGitHash = import("_env_gitHash.txt").strip();
string envGitTag = import("_env_gitTag.txt").strip();
string envBuildType = import("_env_buildType.txt").strip();

static string envInfo() {
    return format("%s [%s] %s (commit %s)", envName, envBuildType, envGitTag,
        envGitHash);
}
