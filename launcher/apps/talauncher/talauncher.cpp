#include <QtCore/qcoreapplication.h>
#include <QtCore/qcommandlineparser.h>
#include <QtCore/qsettings.h>
#include <QtCore/qdir.h>
#include <QtCore/quuid.h>

#include "dplayreg/DPlayReg.h"
#include "aoeprofile/GameProfile.h"
#include "taflib/Logger.h"
#include "taflib/MessageBoxThread.h"
#include "talaunch/LaunchServer.h"
#include "VersionString.h"

#include <iostream>

void RunAs(QString cmd, QStringList args, QString verb = "runas")
{
    cmd = '"' + cmd + '"';
    std::transform(args.begin(), args.end(), args.begin(), [](QString arg) -> QString { return '"' + arg + '"'; });
    QString joinedArgs = args.join(' ');

    std::string _cmd = cmd.toStdString();
    std::string _args = joinedArgs.toStdString();
    std::string _verb = verb.toStdString();

    SHELLEXECUTEINFO ShExecInfo = { 0 };
    ShExecInfo.cbSize = sizeof(SHELLEXECUTEINFO);
    ShExecInfo.fMask = SEE_MASK_NOCLOSEPROCESS;
    ShExecInfo.hwnd = NULL;
    ShExecInfo.lpVerb = _verb.c_str();
    ShExecInfo.lpFile = _cmd.c_str();
    ShExecInfo.lpParameters = _args.c_str();
    ShExecInfo.lpDirectory = NULL;
    ShExecInfo.nShow = SW_HIDE;
    ShExecInfo.hInstApp = NULL;
    ShellExecuteEx(&ShExecInfo);
    WaitForSingleObject(ShExecInfo.hProcess, INFINITE);
    CloseHandle(ShExecInfo.hProcess);
}

void GameFileVersionMismatchMsgBox(taflib::MessageBoxThread& msgbox, QString message)
{
    QString err = "Unable to launch game!\n\n";
    err += message;
    QMetaObject::invokeMethod(&msgbox, "onMessage", Qt::QueuedConnection, Q_ARG(QString, "AoE Forever"), Q_ARG(QString, err), Q_ARG(unsigned int, MB_OK | MB_ICONERROR | MB_SYSTEMMODAL));
}

void UnableToLaunchMsgBox(taflib::MessageBoxThread& msgbox, QString guid)
{
    QMap<QString, QString> appSettings = dplayreg::GetDplayLobbableApp(guid);
    QString err;
    if (appSettings.contains("Path") && appSettings.contains("File"))
    {
        err = "Unable to launch game at path \"" + appSettings["Path"] + "\\" + appSettings["File"] + "\"\n";
        err +=
            "- Please check path is correct\n"
            "  Correct the path in TAF Settings menu if not\n"
            "- Please check you can launch game outside of TAF\n"
            "- Try enable 'Run TA as Admin' in TAF Settings menu\n"
            "  (and restart TAF)";
    }
    else
    {
        err = "Unable to launch game.  There is no DirectPlay registry entry for game with guid=\"" + guid + "\"\n";
    }
    QMetaObject::invokeMethod(&msgbox, "onMessage", Qt::QueuedConnection, Q_ARG(QString, "AoE Forever"), Q_ARG(QString, err), Q_ARG(unsigned int, MB_OK | MB_ICONERROR | MB_SYSTEMMODAL));
}

void GameExitedWithErrorMsgBox(taflib::MessageBoxThread& msgbox, quint32 exitCode)
{
    QString err = QString("The game exited with error code 0x%1 (%2)\n").arg(exitCode, 8, 16, QChar('0')).arg(qint32(exitCode), 0, 10);
    err +=
        "\n"
        "Some common causes of issues are:\n"
        "- Error code -1? Check that the game isn't already running\n"
        "- DirectPlay disabled? Turn on Windows Features > Legacy Components > DirectPlay\n"
        "- Mismatched game version or mods between players";

    QMetaObject::invokeMethod(&msgbox, "onMessage", Qt::QueuedConnection, Q_ARG(QString, "AoE Forever"), Q_ARG(QString, err), Q_ARG(unsigned int, MB_OK | MB_ICONERROR | MB_SYSTEMMODAL));
}

int handleRegisterDplay(const QCoreApplication &app, const QCommandLineParser& parser)
{
    const aoeprofile::GameProfile profile = aoeprofile::getProfile(parser.value("gamemod"));
    if (!profile.isValid())
    {
        QString err = QString("Unknown game \"") + parser.value("gamemod") + "\". Expected AOE or ROR.";
        MessageBox(NULL, err.toStdString().c_str(), "Unable to register game with DirectPlay", MB_OK | MB_ICONERROR | MB_SYSTEMMODAL);
        return 1;
    }

    const QString gamePath = parser.isSet("gamepath") ? parser.value("gamepath") : profile.defaultPath;
    const QString gameExe = parser.isSet("gameexe") ? parser.value("gameexe") : profile.exe;
    QString dplayGuid = profile.dplayGuid();
    QString dplayAppName = profile.dplayAppName();
    QString dplayGameArgs = parser.isSet("gameargs") ? parser.value("gameargs") : profile.gameArgs;

    if (!QFileInfo(QDir(gamePath), gameExe).isExecutable())
    {
        QString err = QString("Unable to find ") + parser.value("gamemod").toUpper() + " at path \"" + gamePath + "\\" + gameExe + '"';
        err += "\nPlease check your game settings";
        MessageBox(
            NULL,
            err.toStdString().c_str(),
            "Unable to register game with DirectPlay",
            MB_OK | MB_ICONERROR | MB_SYSTEMMODAL
        );
        return 1;
    }

    if (parser.isSet("alreadyuac"))
    {
        dplayreg::RegisterDplayLobbyableApplication(
            dplayAppName, dplayGuid, gamePath, gameExe, dplayGameArgs, gamePath);
    }
    else if (!dplayreg::CheckDplayLobbyableApplication(
            dplayGuid, gamePath, gameExe, dplayGameArgs, gamePath))
    {
        QStringList args;
        args << "--registerdplay";
        args << "--alreadyuac";
        args << "--gamemod" << parser.value("gamemod");
        args << "--gamepath" << gamePath;
        args << "--gameexe" << gameExe;
        args << "--gameargs" << dplayGameArgs;

        RunAs(app.applicationFilePath(), args);
        while (!dplayreg::CheckDplayLobbyableApplication(dplayGuid, gamePath, gameExe, dplayGameArgs, gamePath))
        {
            QString err = QString("Unable to update DirectPlay registration for ") + parser.value("gamemod").toUpper() + " at path \"" + gamePath + "\\" + gameExe + "\". ";
            err += "Probably the launcher was unable to gain admin privileges. Attempt to launch anyway?";
            int result = MessageBox(
                NULL,
                err.toStdString().c_str(),
                "DirectPlay Registration failed",
                MB_ABORTRETRYIGNORE | MB_ICONERROR | MB_SYSTEMMODAL
            );

            if (result == IDABORT)
                return 1;
            else if (result == IDIGNORE)
                break;

            RunAs(app.applicationFilePath(), args);
        }
    }
    return 0;
}


int doMain(int argc, char* argv[])
{
    const char* DEFAULT_DPLAY_REGISTERED_GAME_MOD = aoeprofile::DEFAULT_PROFILE;

    QCoreApplication app(argc, argv);
    QCoreApplication::setApplicationName("AoELauncher");
    QCoreApplication::setApplicationVersion(VERSION_STRING);

    QCommandLineParser parser;
    parser.setApplicationDescription("Age of Empires launch-to-lobby server");
    parser.addHelpOption();
    parser.addVersionOption();
    parser.addOption(QCommandLineOption("bindport", "Specifies port for LaunchServer to listen on", "bindport", "48684"));
    parser.addOption(QCommandLineOption("registerdplay", "Register the dplay lobbyable app with --gamepath, --gameexe, --gameargs. (requires run as admin)."));
    parser.addOption(QCommandLineOption("gamemod", "Game to launch: AOE (Age of Empires) or ROR (The Rise of Rome).", "gamemod", DEFAULT_DPLAY_REGISTERED_GAME_MOD));
    parser.addOption(QCommandLineOption("gameargs", "Command line arguments for game executable. Defaults to the game profile's (\"lobby\").", "args"));
    parser.addOption(QCommandLineOption("gameexe", "Game executable. Defaults to the game profile's (empires.exe or empiresx.exe).", "exe"));
    parser.addOption(QCommandLineOption("gamepath", "Path from which to launch game. Defaults to the standard install folder.", "path"));
    parser.addOption(QCommandLineOption("logfile", "path to file in which to write logs.", "logfile", ""));
    parser.addOption(QCommandLineOption("loglevel", "level of noise in log files. 0 (silent) to 5 (debug).", "logfile", "5"));
    parser.addOption(QCommandLineOption("uac", "request to elevate to admin."));
    parser.addOption(QCommandLineOption("alreadyuac", "indicate that app is running with admin privileges already."));
    parser.addOption(QCommandLineOption("keepalivetimeout", "Number of seconds to stay alive without receiving keep alive messages over console.", "keepalivetimeout", "10"));
    parser.process(app);

    if (parser.isSet("uac") && !parser.isSet("alreadyuac"))
    {
        QStringList args;
        for (const char* arg : { "gamepath", "gameexe", "gameargs", "gamemod", "bindaddress", "bindport", "logfile", "loglevel" })
        {
            if (parser.isSet(arg))
            {
                args << (QString("--") + arg) << parser.value(arg);
            }
        }
        for (const char* arg : { "registerdplay" })
        {
            if (parser.isSet(arg))
            {
                args << QString("--") + arg;
            }
        }
        args << "--alreadyuac";

        RunAs(app.applicationFilePath(), args);
        return 0;
    }

    if (parser.isSet("registerdplay"))
    {
        return handleRegisterDplay(app, parser);
    }

    taflib::Logger::Initialise(parser.value("logfile").toStdString(), taflib::Logger::Verbosity(parser.value("loglevel").toInt()));
    qInstallMessageHandler(taflib::Logger::Log);

    talaunch::LaunchServer launchServer(QHostAddress("127.0.0.1"), parser.value("bindport").toInt(), parser.value("keepalivetimeout").toInt());
    taflib::MessageBoxThread msgbox;
    QObject::connect(&launchServer, &talaunch::LaunchServer::quit, &app, &QCoreApplication::quit);
    QObject::connect(&launchServer, &talaunch::LaunchServer::gameFileVersionMismatch, [&msgbox](QString message) {
        GameFileVersionMismatchMsgBox(msgbox, message);
    });
    QObject::connect(&launchServer, &talaunch::LaunchServer::gameFailedToLaunch, [&msgbox](QString guid) {
        UnableToLaunchMsgBox(msgbox, guid);
    });
    QObject::connect(&launchServer, &talaunch::LaunchServer::gameExitedWithError, [&msgbox](quint32 exitCode) {
        GameExitedWithErrorMsgBox(msgbox, exitCode);
    });
    return app.exec();
}

int main(int argc, char* argv[])
{
    try
    {
        return doMain(argc, argv);
    }
    catch (std::exception & e)
    {
        std::cerr << "[main catch std::exception] " << e.what() << std::endl;
        qWarning() << "[main catch std::exception]" << e.what();
        return 1;
    }
    catch (...)
    {
        std::cerr << "[main catch ...] " << std::endl;
        qWarning() << "[main catch ...]";
        return 1;
    }
}
