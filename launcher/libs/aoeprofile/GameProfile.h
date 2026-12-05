#pragma once

// Game profiles for Age of Empires (1997) and The Rise of Rome (1998).
//
// The launcher registers its own DirectPlay lobbyable application per profile, the same
// way TAForever does for Total Annihilation: the GUID is a UUIDv5 derived from a fixed
// namespace and the profile key, so it never collides with the game's own registration.
// Whether AoE/RoR accept a lobby launch under a GUID other than their own is still to be
// verified on real installs (docs/PLAN.md, milestone 1b). If they do not, set
// `realGuid` below from the game's own HKLM\SOFTWARE\Microsoft\DirectPlay\Applications entry.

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
        QString realGuid;     // game's own DirectPlay GUID, empty until verified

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
            return "Age of Empires Forever (" + key.toUpper() + ")";
        }
    };

    inline GameProfile getProfile(const QString& key)
    {
        static const QString DEFAULT_PATH = "C:\\Program Files (x86)\\Microsoft Games\\Age of Empires";
        const QString k = key.toUpper();
        if (k == "AOE")
        {
            return { "AOE", "Age of Empires", "empires.exe", DEFAULT_PATH, "lobby", "" };
        }
        if (k == "ROR")
        {
            return { "ROR", "Age of Empires: The Rise of Rome", "empiresx.exe", DEFAULT_PATH, "lobby", "" };
        }
        return {};
    }

    static const char* const DEFAULT_PROFILE = "ROR";
}
