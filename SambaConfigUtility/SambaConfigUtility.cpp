#include <QCoreApplication>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <unistd.h>
#include <pwd.h>
#include <grp.h>
#include <errno.h>
#include "SambaConfigUtility.h"


SambaConfigUtility::SambaConfigUtility(QObject *parent) : QObject(parent), m_ErrMsg("")
{
}


// Get read file permission.
int SambaConfigUtility::getReadFilePermission(const QString &FilePath)
{
    QFileInfo FileInfo(FilePath);

    if (FileInfo.exists()) {
        // Get running software user name and group ID.
        UserInfo currentUserInfo;
        try {
            currentUserInfo = getCurrentUserInfo();
        }
        catch (const std::exception &e) {
            // Failed to get user information.
            m_ErrMsg = tr("Error: %1").arg(e.what());
            return -2;
        }

        auto permission = FileInfo.permissions();
        if (currentUserInfo.username == FileInfo.owner())
        {   // If the owner of the sshd_config file and the user running this executable are the same
            if ((permission & QFileDevice::Permission::ReadUser) == QFileDevice::Permission::ReadUser) {
                // If the executing user has read permission to the smb.conf file
                return 0;
            }
        }
        else if (currentUserInfo.gid == FileInfo.groupId())
        {   // If the group of the sshd_config file and the user's group running this executable are the same
            if ((permission & QFileDevice::Permission::ReadGroup) == QFileDevice::Permission::ReadGroup) {
                // If the executing user has read permission to the smb.conf file
                return 0;
            }
        }
        else {
            if ((permission & QFileDevice::Permission::ReadOther) == QFileDevice::Permission::ReadOther) {
                // If the executing user has read permission to the smb.conf file
                return 0;
            }
        }
    }
    else {
        // If the file does not exist.
        m_ErrMsg = tr("No such file : %1.").arg(FilePath);
        return -2;
    }

    // If you do not have read permission.
    return -1;
}


// Get execute file permission.
int SambaConfigUtility::getExecuteFilePermission(const QString &FilePath)
{
    QFileInfo FileInfo(FilePath);

    if (FileInfo.exists()) {
        // Get running software user name and group ID.
        UserInfo currentUserInfo;
        try {
            currentUserInfo = getCurrentUserInfo();
        }
        catch (const std::exception &e) {
            // Failed to get user information.
            m_ErrMsg = tr("Error: %1").arg(e.what());
            return -2;
        }

        auto permission = FileInfo.permissions();
        if (currentUserInfo.username == FileInfo.owner()) {
            // If the owner of the sshd_config file and the user running this executable are the same
            if ((permission & QFileDevice::Permission::ExeUser) == QFileDevice::Permission::ExeUser) {
                // If the executing user has read permission to the smb.conf file
                return 0;
            }
        }
        else if (currentUserInfo.gid == FileInfo.groupId()) {
            // If the group of the sshd_config file and the user's group running this executable are the same
            if ((permission & QFileDevice::Permission::ExeGroup) == QFileDevice::Permission::ExeGroup) {
                // If the executing user has read permission to the smb.conf file
                return 0;
            }
        }
        else {
            if ((permission & QFileDevice::Permission::ExeOther) == QFileDevice::Permission::ExeOther) {
                // If the executing user has read permission to the smb.conf file
                return 0;
            }
        }
    }
    else {
        // If the file does not exist.
        m_ErrMsg = tr("No such file: %1").arg(FilePath);
        return -2;
    }

    // If you do not have read permission.
    return -1;
}


// Get information about the user running the application.
UserInfo SambaConfigUtility::getCurrentUserInfo()
{
    UserInfo currentUser;

    uid_t uid = getuid();
    gid_t gid = getgid();

    struct passwd *pw = getpwuid(uid);

    if (pw != nullptr) {
        currentUser.username    = QString::fromLocal8Bit(pw->pw_name);
        currentUser.uid         = uid;
        currentUser.gid         = gid;
        currentUser.fullName    = QString::fromLocal8Bit(pw->pw_gecos);
        currentUser.homeDir     = QString::fromLocal8Bit(pw->pw_dir);
        currentUser.shell       = QString::fromLocal8Bit(pw->pw_shell);
    }

    if (currentUser.isEmpty()) {
        throw std::runtime_error(tr("Failed to retrieve user information.").toStdString());
    }

    return currentUser;
}


// Get groups of the current user.
QStringList SambaConfigUtility::getUserGroups()
{
    QString errMsg;
    return getUserGroups(errMsg);
}


// Get groups of the current user with error message.
QStringList SambaConfigUtility::getUserGroups(QString &errMsg)
{
    QStringList groups;

    uid_t uid = getuid();
    struct passwd *pw = getpwuid(uid);

    if (!pw) {
        errMsg = tr("Failed to get user info: %1.").arg(strerror(errno));
        return groups;
    }

    int ngroups = 0;
    if (getgrouplist(pw->pw_name, pw->pw_gid, nullptr, &ngroups) == -1) {
        errMsg = tr("Failed to get group list size.");
        return groups;
    }

    if (ngroups > 0) {
        QVector<gid_t> gids(ngroups);
        if (getgrouplist(pw->pw_name, pw->pw_gid, gids.data(), &ngroups) == -1) {
            errMsg = tr("Failed to get group list.");
            return groups;
        }

        for (int i = 0; i < ngroups; i++) {
            errno = 0;
            struct group *gr = getgrgid(gids[i]);
            if (gr) {
                groups.append(QString::fromLocal8Bit(gr->gr_name));
            }
            else {
                if (!errMsg.isEmpty() && i < (ngroups - 1)) errMsg += QChar::LineFeed;
                errMsg += tr("Failed to get group name for gid%1: %2.").arg(gids[i]).arg(QString::fromLocal8Bit(strerror(errno)));
            }
        }
    }
    else {
        errMsg = tr("User is not a member of any groups.");
    }

    return groups;
}


// Find a command in PATH directories.
QString SambaConfigUtility::findCommandInPath(const QString &commandName)
{
    QProcess process;
    process.start("which", QStringList() << commandName);

    if (process.waitForFinished() && process.exitCode() == 0) {
        return QString::fromUtf8(process.readAllStandardOutput()).trimmed();
    }

    return QString();
}


// Execute process.
void SambaConfigUtility::executeProcess(const QString &CommandPath, QStringList &Options)
{
    int exitCode           = 0;
    QString StdOutput      = "",
            StdErrorOutput = "";

    // Execute process, and then get output.
    QProcess Process;
    QObject::connect(&Process, static_cast<void(QProcess::*)(int, QProcess::ExitStatus)>(&QProcess::finished),
                     [&](int code, QProcess::ExitStatus) {
                         StdOutput      = QString::fromLocal8Bit(Process.readAllStandardOutput());
                         StdErrorOutput = QString::fromLocal8Bit(Process.readAllStandardError());
                         exitCode       = code;
                     });

    // Start process.
    Process.start(CommandPath, Options);

    // Wait for process.
    Process.waitForFinished();

    // Get standard-output and standard-error-output.
    emit resultProcess(exitCode, StdOutput, StdErrorOutput);
}


// Execute process.
void SambaConfigUtility::executeProcess(const QString &CommandPath, QStringList &Options, QStringList &InputValues)
{
    int exitCode           = 0;
    QString StdOutput      = "",
            StdErrorOutput = "";

    // Execute process, and then get output.
    QProcess Process;
    QObject::connect(&Process, static_cast<void(QProcess::*)(int, QProcess::ExitStatus)>(&QProcess::finished),
                     [&](int code, QProcess::ExitStatus) {
                         StdOutput      = QString::fromLocal8Bit(Process.readAllStandardOutput());
                         StdErrorOutput = QString::fromLocal8Bit(Process.readAllStandardError());
                         exitCode       = code;
                     });

    // Start process.
    Process.start(CommandPath, Options);

    // Process starts and send values.
    for (const auto &value : InputValues) {
        if (Process.waitForStarted()) {
            Process.write(value.toUtf8());
            Process.write("\n");
        }
    }

    // Wait for process.
    Process.waitForFinished();

    // Get standard-output and standard-error-output.
    emit resultProcess(exitCode, StdOutput, StdErrorOutput);
}


QString SambaConfigUtility::getErrorMessage() const
{
    return m_ErrMsg;
}
