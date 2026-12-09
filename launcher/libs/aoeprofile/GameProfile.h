#pragma once

// Game profiles for Age of Empires (1997), The Rise of Rome (1998), Age of Empires II: The Age of Kings (1999)
// and The Conquerors (2000).
//
// Each profile uses the game's own DirectPlay registration (GUID and registry key name), as
// written by the retail installers. Values confirmed from a real install on 2026-12-05
// (AoE 1.0b, RoR with UPatch HD, under Wine):
//   HKLM\SOFTWARE\Wow6432Node\Microsoft\DirectPlay\Applications\Age of Empires
//   HKLM\SOFTWARE\Wow6432Node\Microsoft\DirectPlay\Applications\Age of Empires Expansion
// AoK and AoC: as their retail installers write them (not yet checked against an install here):
//   ...\DirectPlay\Applications\Age of Empires II                                 (Path = game folder)
//   ...\DirectPlay\Applications\Age of Empires II - The Conquerors Expansion      (Path = game folder\age2_x1)
// Registering under the same key name updates the game's entry instead of adding a second
// entry with the same GUID. If `realGuid` is empty, a UUIDv5 GUID is derived instead
// (TAForever's approach), for variants that need their own registration.

#include <QtCore/qstring.h>
#include <QtCore/quuid.h>

namespace aoeprofile
{
    // Namespace for aoe-forever DirectPlay registrations. Never change it: doing so
    // changes every registered GUID.
    static const char* const DPLAY_GUID_NAMESPACE = "{409603a6-8641-4013-aad1-4990370d2421}";

    struct GameProfile
    {
        QString key;          // value of --gamemod, e.g. "ROR"
        QString displayName;  // shown in DirectPlay registration and messages
        QString exe;          // game executable inside the game folder
        QString defaultPath;  // default install folder
        QString gameArgs;     // command line the game expects when lobby-launched
        QString realGuid;     // game's own DirectPlay GUID
        QString registryName; // key name under DirectPlay\Applications

        bool isValid() const { return !key.isEmpty(); }

        QString dplayGuid() const
        {
            if (!realGuid.isEmpty())
            {
                return realGuid;
            }
            return QUuid::createUuidV5(QUuid(DPLAY_GUID_NAMESPACE), key.toUpper()).toString();
        }

        QString dplayAppName() const
        {
            if (!registryName.isEmpty())
            {
                return registryName;
            }
            return "Age of Empires Forever (" + key.toUpper() + ")";
        }
    };

    inline GameProfile getProfile(const QString& key)
    {
        static const QString DEFAULT_PATH = "C:\\Program Files (x86)\\Microsoft Games\\Age of Empires";
        static const QString AOE2_PATH = "C:\\Program Files (x86)\\Microsoft Games\\Age of Empires II";
        const QString k = key.toUpper();
        if (k == "AOE")
        {
            return { "AOE", "Age of Empires", "Empires.exe", DEFAULT_PATH, "lobby",
                "{3422E982-1A89-11d1-B093-00A024C74776}", "Age of Empires" };
        }
        if (k == "ROR")
        {
            return { "ROR", "Age of Empires: The Rise of Rome", "EmpiresX.exe", DEFAULT_PATH, "lobby",
                "{8701C5C1-337B-11d2-839B-00609707F508}", "Age of Empires Expansion" };
        }
        if (k == "AOK")
        {
            return { "AOK", "Age of Empires II: The Age of Kings", "Empires2.exe", AOE2_PATH, "lobby",
                "{FB69A260-5031-11d3-A2D4-006097BA6550}", "Age of Empires II" };
        }
        if (k == "AOC")
        {
            return { "AOC", "Age of Empires II: The Conquerors", "age2_x1.exe", AOE2_PATH + "\\age2_x1", "lobby",
                "{5DE93F3F-FC90-4ee1-AE5A-63DAFA055950}", "Age of Empires II - The Conquerors Expansion" };
        }
        return {};
    }

    static const char* const DEFAULT_PROFILE = "ROR";
}
