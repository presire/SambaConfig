#include <QtDBus>
#include <QSet>
#include <pwd.h>
#include "SambaUserManager.h"

#ifdef _DEBUG
    #include <QDebug>
#endif


SambaUserManager::SambaUserManager(QObject *parent) : QObject(parent)
{
}


SambaUserManager::~SambaUserManager()
{
}


SambaUserManager& SambaUserManager::getInstance()
{
    static SambaUserManager instance;
    return instance;
}


// Validate username format.
bool SambaUserManager::validateUserName(const QString &userName, QString &strErrMsg)
{
    if (userName.isEmpty()) {
        strErrMsg = tr("Username must not be empty.");
        return false;
    }

    if (userName.length() > 32) {
        strErrMsg = tr("Username must not exceed 32 characters.");
        return false;
    }

    static const QRegularExpression validPattern("^[a-zA-Z0-9_.-]+$");
    if (!validPattern.match(userName).hasMatch()) {
        strErrMsg = tr("Username contains invalid characters. Only alphanumeric characters, underscores, dots, and hyphens are allowed.");
        return false;
    }

    return true;
}


// Call GetLocalSambaUsers D-Bus method on Helper.
int SambaUserManager::getLocalSambaUsersViaDBus(QStringList &userLines, QString &strErrMsg)
{
    QDBusConnection bus = QDBusConnection::systemBus();

    if (!bus.isConnected()) {
        strErrMsg = tr("Cannot connect to the D-Bus system bus.");
        return -1;
    }

    QDBusMessage message = QDBusMessage::createMethodCall("org.presire.sambaconfig",
                                                          "/org/presire/sambaconfig",
                                                          "org.presire.sambaconfig.client",
                                                          QLatin1String("GetLocalSambaUsers"));

    QDBusMessage reply = bus.call(message);

    if (reply.type() == QDBusMessage::ReplyMessage) {
        if (reply.arguments().size() < 3) {
            strErrMsg = tr("Invalid D-Bus reply format.");
            return -1;
        }
        if (reply.arguments().at(0).toInt() == -1) {
            // Helper method failed after successful authentication.
            strErrMsg = reply.arguments().at(2).toString();
            return -1;
        }
        else if (reply.arguments().at(0).toInt() == 1) {
            // Authentication cancelled.
            strErrMsg = tr("Authentication was cancelled.");
            return 1;
        }

        // Success: get user lines from reply.
        userLines = reply.arguments().at(1).toStringList();
    }
    else if (reply.type() == QDBusMessage::MethodCallMessage) {
        strErrMsg = tr("Message did not receive a reply. (timeout by message bus)");
        return -1;
    }
    else if (reply.type() == QDBusMessage::ErrorMessage) {
        strErrMsg = tr("Could not send message to D-Bus.") + " " + reply.errorMessage();
        return -1;
    }

    return 0;
}


// Parse pdbedit -L output lines into QVariantList.
QVariantList SambaUserManager::parseUserLines(const QStringList &userLines)
{
    QVariantList users;
    for (const QString &line : userLines) {
        QStringList parts = line.split(':');
        if (parts.size() >= 3) {
            QVariantMap user;
            user["username"] = parts.at(0).trimmed();
            user["uid"]      = parts.at(1).trimmed();
            user["fullName"] = parts.at(2).trimmed();
            users.append(user);
        }
        else if (parts.size() >= 1 && !parts.at(0).trimmed().isEmpty()) {
            QVariantMap user;
            user["username"] = parts.at(0).trimmed();
            user["uid"]      = parts.size() > 1 ? parts.at(1).trimmed() : "";
            user["fullName"] = "";
            users.append(user);
        }
    }
    return users;
}


// Call CreateUser D-Bus method on Helper (returns updated user list).
int SambaUserManager::createUserViaDBus(const QString &userName, const QString &password, QStringList &userLines, QString &strErrMsg)
{
    QDBusConnection bus = QDBusConnection::systemBus();

    if (!bus.isConnected()) {
        strErrMsg = tr("Cannot connect to the D-Bus system bus.");
        return -1;
    }

    QDBusMessage message = QDBusMessage::createMethodCall("org.presire.sambaconfig",
                                                          "/org/presire/sambaconfig",
                                                          "org.presire.sambaconfig.client",
                                                          QLatin1String("CreateUser"));

    QList<QVariant> ArgsToHelper;
    ArgsToHelper << QVariant::fromValue(userName) << QVariant::fromValue(password);
    message.setArguments(ArgsToHelper);

    QDBusMessage reply = bus.call(message);

    if (reply.type() == QDBusMessage::ReplyMessage) {
        if (reply.arguments().size() < 3) {
            strErrMsg = tr("Invalid D-Bus reply format.");
            return -1;
        }
        if (reply.arguments().at(0).toInt() == -1) {
            strErrMsg = reply.arguments().at(2).toString();
            return -1;
        }
        else if (reply.arguments().at(0).toInt() == 1) {
            strErrMsg = tr("Authentication was cancelled.");
            return 1;
        }

        // Success: get updated user list from reply.
        userLines = reply.arguments().at(1).toStringList();
    }
    else if (reply.type() == QDBusMessage::MethodCallMessage) {
        strErrMsg = tr("Message did not receive a reply. (timeout by message bus)");
        return -1;
    }
    else if (reply.type() == QDBusMessage::ErrorMessage) {
        strErrMsg = tr("Could not send message to D-Bus.") + " " + reply.errorMessage();
        return -1;
    }

    return 0;
}


// Call DeleteUser D-Bus method on Helper (returns updated user list).
int SambaUserManager::deleteUserViaDBus(const QString &userName, QStringList &userLines, QString &strErrMsg)
{
    QDBusConnection bus = QDBusConnection::systemBus();

    if (!bus.isConnected()) {
        strErrMsg = tr("Cannot connect to the D-Bus system bus.");
        return -1;
    }

    QDBusMessage message = QDBusMessage::createMethodCall("org.presire.sambaconfig",
                                                          "/org/presire/sambaconfig",
                                                          "org.presire.sambaconfig.client",
                                                          QLatin1String("DeleteUser"));

    QList<QVariant> ArgsToHelper;
    ArgsToHelper << QVariant::fromValue(userName);
    message.setArguments(ArgsToHelper);

    QDBusMessage reply = bus.call(message);

    if (reply.type() == QDBusMessage::ReplyMessage) {
        if (reply.arguments().size() < 3) {
            strErrMsg = tr("Invalid D-Bus reply format.");
            return -1;
        }
        if (reply.arguments().at(0).toInt() == -1) {
            strErrMsg = reply.arguments().at(2).toString();
            return -1;
        }
        else if (reply.arguments().at(0).toInt() == 1) {
            strErrMsg = tr("Authentication was cancelled.");
            return 1;
        }

        // Success: get updated user list from reply.
        userLines = reply.arguments().at(1).toStringList();
    }
    else if (reply.type() == QDBusMessage::MethodCallMessage) {
        strErrMsg = tr("Message did not receive a reply. (timeout by message bus)");
        return -1;
    }
    else if (reply.type() == QDBusMessage::ErrorMessage) {
        strErrMsg = tr("Could not send message to D-Bus.") + " " + reply.errorMessage();
        return -1;
    }

    return 0;
}


// Load Samba users list asynchronously via D-Bus Helper.
void SambaUserManager::loadSambaUsers()
{
    m_futures.append(QtConcurrent::run([this]() {
        QStringList userLines;
        QString strErrMsg;

        int iRet = getLocalSambaUsersViaDBus(userLines, strErrMsg);

        QVariantList users;
        if (iRet == 0) {
            users = parseUserLines(userLines);
        }

        emit sambaUsersLoaded(iRet == 0, users, strErrMsg);
    }));
}


// Add a new Samba user.
void SambaUserManager::addUser(const QString &userName, const QString &password)
{
    m_futures.append(QtConcurrent::run([this, userName, password]() {
        QString strErrMsg;

        if (!validateUserName(userName, strErrMsg)) {
            emit userCreated(false, userName, QVariantList{}, strErrMsg);
            return;
        }

        if (password.isEmpty()) {
            emit userCreated(false, userName, QVariantList{}, tr("Password must not be empty."));
            return;
        }

        QStringList userLines;
        int iRet = createUserViaDBus(userName, password, userLines, strErrMsg);
        QVariantList users = (iRet == 0) ? parseUserLines(userLines) : QVariantList{};
        emit userCreated(iRet == 0, userName, users, strErrMsg);
    }));
}


// Change password for an existing Samba user.
void SambaUserManager::changePassword(const QString &userName, const QString &password)
{
    m_futures.append(QtConcurrent::run([this, userName, password]() {
        QString strErrMsg;

        if (password.isEmpty()) {
            emit passwordChanged(false, userName, tr("Password must not be empty."));
            return;
        }

        // changePassword uses CreateUser D-Bus method but does not need user list update.
        QStringList userLines;
        int iRet = createUserViaDBus(userName, password, userLines, strErrMsg);
        emit passwordChanged(iRet == 0, userName, strErrMsg);
    }));
}


// Delete a Samba user.
void SambaUserManager::deleteUser(const QString &userName)
{
    m_futures.append(QtConcurrent::run([this, userName]() {
        QString strErrMsg;

        if (userName.isEmpty()) {
            emit userDeleted(false, userName, QVariantList{}, tr("Username must not be empty."));
            return;
        }

        QStringList userLines;
        int iRet = deleteUserViaDBus(userName, userLines, strErrMsg);
        QVariantList users = (iRet == 0) ? parseUserLines(userLines) : QVariantList{};
        emit userDeleted(iRet == 0, userName, users, strErrMsg);
    }));
}


// Get Linux system users (UID >= 1000), excluding those already registered as Samba users.
QStringList SambaUserManager::getAvailableLinuxUsers(const QVariantList &sambaUsers)
{
    // Build a set of existing Samba usernames for fast lookup.
    QSet<QString> sambaUserNames;
    for (const auto &u : sambaUsers) {
        QVariantMap userMap = u.toMap();
        sambaUserNames.insert(userMap["username"].toString());
    }

    // Enumerate Linux system users with UID >= 1000.
    QStringList linuxUsers;
    struct passwd *pw;

    setpwent();
    while ((pw = getpwent()) != nullptr) {
        if (pw->pw_uid >= 1000 && pw->pw_uid != 65534) {
            QString userName = QString::fromLocal8Bit(pw->pw_name);
            if (!sambaUserNames.contains(userName)) {
                linuxUsers.append(userName);
            }
        }
    }
    endpwent();

    linuxUsers.sort();
    return linuxUsers;
}


// Get error message.
QString SambaUserManager::getErrorMessage()
{
    return m_strErrMsg;
}
