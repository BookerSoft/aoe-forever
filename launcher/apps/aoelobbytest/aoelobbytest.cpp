// aoelobbytest: launch Age of Empires or The Rise of Rome through the DirectPlay lobby API,
// with no lobby server involved. Used to check that lobby launch works on a machine
// (Windows or Wine) before testing the full launcher.
//
//   aoelobbytest --gamemod ROR --host [--name Alice]
//   aoelobbytest --gamemod ROR --join 192.168.1.20 [--name Bob]
//
// A working host launch drops the game straight into the multiplayer setup screen.
// The DirectPlay log is written to aoelobbytest-jdplay.log in the current folder.
// The tool stays running until the game exits.

#include <iostream>
#include <windows.h>
#include <string>

#include "aoeprofile/GameProfile.h"
#include "JDPlay.h"

static void usage()
{
    std::cerr << "usage: aoelobbytest [--gamemod AOE|ROR] (--host | --join <host-ip>) [--name <player>]\n";
}

int main(int argc, char* argv[])
{
    std::string gameMod = aoeprofile::DEFAULT_PROFILE;
    std::string name = "Player";
    std::string hostIp;
    bool isHost = false;
    bool isJoin = false;

    for (int i = 1; i < argc; ++i)
    {
        const std::string arg = argv[i];
        if (arg == "--host") isHost = true;
        else if (arg == "--join" && i + 1 < argc) { isJoin = true; hostIp = argv[++i]; }
        else if (arg == "--gamemod" && i + 1 < argc) gameMod = argv[++i];
        else if (arg == "--name" && i + 1 < argc) name = argv[++i];
        else { usage(); return 2; }
    }
    if (isHost == isJoin) { usage(); return 2; }

    const aoeprofile::GameProfile profile = aoeprofile::getProfile(QString::fromStdString(gameMod));
    if (!profile.isValid())
    {
        std::cerr << "unknown game '" << gameMod << "', expected AOE or ROR\n";
        return 2;
    }
    const std::string guid = profile.dplayGuid().toStdString();
    std::cout << "game: " << profile.displayName.toStdString() << " guid: " << guid
              << (isHost ? " mode: host" : " mode: join " + hostIp) << std::endl;

    jdplay::JDPlay jd(name.c_str(), 0, "aoelobbytest-jdplay.log");
    if (!jd.initialize(guid.c_str(), isHost ? "" : hostIp.c_str(), isHost, 8))
    {
        std::cerr << "initialize failed: " << jd.getLastError() << std::endl;
        return 1;
    }
    std::cout << "DirectPlay initialised" << std::endl;

    if (isJoin)
    {
        bool found = false;
        for (int attempt = 0; attempt < 5 && !found; ++attempt)
        {
            std::cout << "searching for host session (" << attempt + 1 << "/5)" << std::endl;
            found = jd.searchOnce();
        }
        if (!found)
        {
            std::cerr << "no session found at " << hostIp << ": " << jd.getLastError() << std::endl;
            return 1;
        }
    }

    std::cout << "launching game" << std::endl;
    if (!jd.launch(true))
    {
        std::cerr << "launch failed: " << jd.getLastError() << std::endl;
        return 1;
    }

    // JDPlay::launch returns as soon as the game process starts. The lobby object must stay
    // alive until the game has read its connection settings, so wait for the game to exit
    // (talauncher does the same with a polling timer).
    std::cout << "game started; waiting for it to exit" << std::endl;
    DWORD exitCode = 0;
    while (jd.pollStillActive(exitCode))
    {
        Sleep(500);
    }
    std::cout << "game exited with code " << exitCode << std::endl;
    return 0;
}
