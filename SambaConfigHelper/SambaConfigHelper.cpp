#include <QTimer>
#include <QFileInfo>
#include <QDomDocument>
#include <QException>
#include <QTextStream>
#include "polkitqt1-authority.h"

// #include "talloc.h"
// #include "util/time.h"
// #include "util/data_blob.h"
// #include "param.h"
// #include "passdb.h"
// #include "ldb.h"

#include "libsmbclient.h"
#include "SambaConfigHelper.h"
#include "SambaConfigAdaptor.h"
#include "AuthCallback.h"


#if _DEBUG
   #include <QDebug>
#endif


// Marshall the MyStructure data into a D-Bus argument (Function for D-Bus serialization)
QDBusArgument &operator<<(QDBusArgument &argument, const SambaUsers &users)
{
    argument.beginArray(qMetaTypeId<SambaUser>());

    for (const auto &user : users) {
        argument.beginStructure();
        argument << user.username << user.fullName << user.homeDir << user.description;
        argument.endStructure();
    }

    argument.endArray();

    return argument;
}


// Retrieve the MyStructure data from the D-Bus argument (Function for D-Bus deserialization)
const QDBusArgument &operator>>(const QDBusArgument &argument, SambaUsers &users)
{
    argument.beginArray();

    users.clear();
    while (!argument.atEnd()) {
        SambaUser user;
        argument.beginStructure();
        argument >> user.username >> user.fullName >> user.homeDir >> user.description;
        argument.endStructure();
        users.append(user);
    }

    argument.endArray();

    return argument;
}


SambaConfigHelper::SambaConfigHelper(int argc, char *argv[]) : QCoreApplication(argc, argv)
{
#if _DEBUG
    qDebug() << "Creating Helper";
#endif

    // Register class.
    /// Register a specific custom type for Qt's D-Bus system.
    /// Register custom types (SambaUser and SambaUsers) for use in the D-Bus system.
    /// This registration is necessary if you want to use custom types because D-Bus only directly supports basic data types.
    qDBusRegisterMetaType<SambaUsers>();

    /// If you also use SambaUsers for other purposes within your application (signals/slots, QVariant, etc.)
    /// Registers the type at runtime.
    qRegisterMetaType<SambaUsers>("SambaUsers");

    (void) new SambaConfigAdaptor(this);

    // Get path to configuration file.
    auto pApp = QCoreApplication::instance();
    m_Args    = pApp->arguments();

    // Set locale.
    foreach(auto arg, m_Args) {
        if(arg.mid(0, 9) == "--locale=") {
            auto strLocale = arg.replace("--locale=", "", Qt::CaseSensitive);
            auto iLang = strLocale.compare("jp", Qt::CaseSensitive) == 0 ? 1 : 0;
            if(iLang == 1) {
                if(m_Translator.load(":/i18n/SambaConfigHelper_ja_JP.qm")) {
                    this->installTranslator(&m_Translator);
                }
            }
        }
    }

    QDBusConnection bus = QDBusConnection::systemBus();

    // Register the DBus service
    if (!bus.registerService("org.presire.sambaconfig")) {
        QTextStream ErrStream(stderr);
        ErrStream << bus.lastError().message() << Qt::endl;

        QTimer::singleShot(0, this, &QCoreApplication::quit);
        return;
    }

    // Register the DBus object
    if (!bus.registerObject("/org/presire/sambaconfig", this)) {
        QTextStream ErrStream(stderr);
        ErrStream << tr("unable to register service interface to dbus.") << Qt::endl;

        QTimer::singleShot(0, this, &QCoreApplication::quit);
        return;
    }

    // Normally, it will set a timeout, so this software can free some resources of the poor client machine.
#if _DEBUG
    qDebug() << "Creating Helper";

    // 10 minites for debug.
    QTimer::singleShot(10 * 60 * 1000, this, &QCoreApplication::quit);
#else
    // 30 sec.
    QTimer::singleShot(30 * 1000, this, &QCoreApplication::quit);
#endif
}


SambaConfigHelper::~SambaConfigHelper()
{
#if _DEBUG
    qDebug() << "Destroying Helper";
#endif
}


bool SambaConfigHelper::isAllowedPath(const QString &filePath, QString &strErrMsg)
{
    // Resolve symlinks and ".." components to get the canonical path.
    QFileInfo fileInfo(filePath);
    QString canonicalPath = fileInfo.canonicalFilePath();

    // For nonexistent files, canonicalFilePath() returns empty.
    // In that case, resolve the parent directory instead.
    if (canonicalPath.isEmpty()) {
        QString parentDir = fileInfo.absolutePath();
        QFileInfo parentInfo(parentDir);
        canonicalPath = parentInfo.canonicalFilePath();
        if (canonicalPath.isEmpty()) {
            strErrMsg = tr("Invalid file path: %1").arg(filePath);
            return false;
        }
        canonicalPath += "/" + fileInfo.fileName();
    }

    // Whitelist of allowed directories for Samba configuration files.
    static const QStringList allowedDirs = {
        "/etc/samba/",
        "/usr/local/samba/etc/",
        "/usr/local/etc/samba/"
    };

    for (const auto &dir : allowedDirs) {
        if (canonicalPath.startsWith(dir)) {
            return true;
        }
    }

    strErrMsg = tr("Access denied: path is outside allowed directories: %1").arg(filePath);
    return false;
}


bool SambaConfigHelper::isAllowedTestparmPath(const QString &commandPath, QString &strErrMsg)
{
    QFileInfo fileInfo(commandPath);
    QString canonicalPath = fileInfo.canonicalFilePath();

    if (canonicalPath.isEmpty()) {
        strErrMsg = tr("Command not found: %1").arg(commandPath);
        return false;
    }

    // Only allow testparm executable.
    static const QStringList allowedPaths = {
        "/usr/bin/testparm",
        "/usr/sbin/testparm",
        "/usr/local/bin/testparm",
        "/usr/local/samba/bin/testparm"
    };

    if (allowedPaths.contains(canonicalPath)) {
        return true;
    }

    strErrMsg = tr("Access denied: command is not an allowed testparm path: %1").arg(commandPath);
    return false;
}


bool SambaConfigHelper::isValidUserName(const QString &userName, QString &strErrMsg)
{
    if (userName.isEmpty()) {
        strErrMsg = tr("Username must not be empty.");
        return false;
    }

    if (userName.length() > 32) {
        strErrMsg = tr("Username must be 32 characters or less.");
        return false;
    }

    static const QRegularExpression validUserNameRegex("^[a-zA-Z0-9_.-]+$");
    if (!validUserNameRegex.match(userName).hasMatch()) {
        strErrMsg = tr("Username contains invalid characters: %1").arg(userName);
        return false;
    }

    return true;
}


int SambaConfigHelper::ReadSambaFile(const QString strFilePath, QString &strContents, QString &strErrMsg)
{
    // The service name of the caller.
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.ReadSambaFile",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result == PolkitQt1::Authority::Yes) {
        // Caller is authorized so we can perform the action
        return ReadSambaValues(strFilePath, strContents, strErrMsg);
    }
    else {
        // Caller is not authorized so the action can't be performed
        return 1;
    }
}


int SambaConfigHelper::ReadSambaValues(const QString strFilePath, QString &strContents, QString &strErrMsg)
{
    // Validate that the file path is within allowed directories.
    if (!isAllowedPath(strFilePath, strErrMsg)) {
        return -1;
    }

    // This action must be authorized.
    try {
        QFile File(strFilePath);
        if(!File.exists()) {
            strErrMsg = tr("No such file : %1").arg(strFilePath);
            return -1;
        }

        if (!File.open(QIODevice::ReadOnly | QIODevice::Text)) {
            strErrMsg = tr("File open error : %1").arg(strFilePath) + "<br>" + File.errorString();
            return -1;
        }

        QTextStream inStream(&File);

        // Set character encoding to UTF-8. (If UTF-8 is not specified, double-byte characters are garbled.)
        inStream.setEncoding(QStringConverter::Utf8);;

        // Read smb.conf file.
        strContents = inStream.readAll();

        File.close();
    }
    catch(QException &ex) {
        strErrMsg = ex.what();
        return -1;
    }

    return 0;
}


int SambaConfigHelper::WriteSambaFile(const QString strSrcSambaFile, const QString strBakSambaFile,
                                      const QString strContents, QString &strErrMsg)
{
    // message().service() is the service name of the caller.
    // check if the caller is authorized to following action.
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.WriteSambaFile",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result == PolkitQt1::Authority::Yes) {
        // Caller is authorized so we can perform the action
        return WriteSambaValues(strSrcSambaFile, strBakSambaFile, strContents, strErrMsg);
    }
    else {
        // Caller is not authorized so the action can't be performed
        return 1;
    }
}


int SambaConfigHelper::WriteSambaValues(const QString strSrcSambaFile, const QString strBakSambaFile,
                                        const QString strContents, QString &strErrMsg)
{
    // Validate that both file paths are within allowed directories.
    if (!isAllowedPath(strSrcSambaFile, strErrMsg)) {
        return -1;
    }
    if (!isAllowedPath(strBakSambaFile, strErrMsg)) {
        return -1;
    }

    // This action must be authorized.
    try {
        // Get permission of source smb.conf file.
        auto SrcPermission = QFile::permissions(strSrcSambaFile);

        // Write contents to a temporary file first (atomic write pattern).
        QByteArray byaryData = strContents.toUtf8();
        QString strTmpFile = strSrcSambaFile + ".tmp";

        QFile TmpFile(strTmpFile);
        if(!TmpFile.open(QIODevice::WriteOnly)) {
            strErrMsg = tr("File open error : %1").arg(strTmpFile) + QString("<br>") + TmpFile.errorString();
            return -1;
        }

        if(TmpFile.write(byaryData) != byaryData.size()) {
            strErrMsg = tr("File write error : %1").arg(strTmpFile);
            TmpFile.close();
            QFile::remove(strTmpFile);
            return -1;
        }

        TmpFile.flush();
        TmpFile.close();

        // Set permissions on the temp file before moving it into place.
        QFile::setPermissions(strTmpFile, SrcPermission);

        // Remove old backup file if it exists.
        if(QFile::exists(strBakSambaFile)) {
            QFile::remove(strBakSambaFile);
        }

        // Backup: rename original to backup.
        if(!QFile::rename(strSrcSambaFile, strBakSambaFile)) {
            strErrMsg = tr("File backup error : %1").arg(strSrcSambaFile) + QString("<br>");
            QFile::remove(strTmpFile);
            return -1;
        }

        // Move temp file into place.
        if(!QFile::rename(strTmpFile, strSrcSambaFile)) {
            strErrMsg = tr("File rename error : %1").arg(strTmpFile) + QString("<br>");
            // Restore original from backup.
            QFile::rename(strBakSambaFile, strSrcSambaFile);
            QFile::remove(strTmpFile);
            return -1;
        }
    }
    catch (QException &ex) {
        strErrMsg = ex.what();
        return -1;
    }

    return 0;
}


int SambaConfigHelper::ExecuteTestParm(const QString strTestParmComandPath, const QStringList aryOptions,
                                       QString &strStdMsg, QString &strErrMsg)
{
    // message().service() is the service name of the caller.
    // Check if the caller is authorized to following action.
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.ExecuteTestParm",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result == PolkitQt1::Authority::Yes) {
        // Caller is authorized so we can perform the action

        // Validate that the command path is an allowed testparm executable.
        if (!isAllowedTestparmPath(strTestParmComandPath, strErrMsg)) {
            return -1;
        }

        // Check test mode.
        bool bTestOption = false;
        foreach(const auto &option, aryOptions) {
            static const QRegularExpression regex("-t");
            QRegularExpressionMatch match = regex.match(option);
            if(match.hasMatch()) {
                // If testparm command is test mode.
                bTestOption = true;
            }
        }

        // Execute testparm command, and then get output.
        QProcess Process;
        QObject::connect(&Process, static_cast<void(QProcess::*)(int, QProcess::ExitStatus)>(&QProcess::finished),
                         [&Process, &strStdMsg, &strErrMsg, bTestOption]([[maybe_unused]] int exitCode, [[maybe_unused]] QProcess::ExitStatus exitStatus)
                         {
                            strStdMsg  = QString::fromLocal8Bit(Process.readAllStandardError());
                            strStdMsg += QString::fromLocal8Bit(Process.readAllStandardOutput());

                            if(bTestOption && strStdMsg.isEmpty())
                            {
                                //strStdMsg = tr("Success.") + QString("\n") + tr("There is nothing wrong with smb.conf file.");
                            }
                        });
        Process.start(strTestParmComandPath, aryOptions);
        Process.waitForFinished();
    }
    else {
        // Caller is not authorized so the action can't be performed.
        return 1;
    }

    return 0;
}


// Register users with Samba.
Q_SCRIPTABLE int SambaConfigHelper::CreateUser(const QString &UserName, const QString &Password, QStringList &userLines, QString &strErrMsg)
{
    // message().service() is the service name of the caller.
    // Check if the caller is authorized to following action.
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.CreateUser",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result == PolkitQt1::Authority::Yes) {
        // Caller is authorized so we can perform the action

        // Validate username format (server-side defense-in-depth).
        if (!isValidUserName(UserName, strErrMsg)) {
            return -1;
        }

        QProcess process;
        process.start("smbpasswd", QStringList() << "-a" << UserName);

        if (!process.waitForStarted()) {
            strErrMsg = QString(tr("Failed to execute smbpasswd."));
            return -1;
        }

        process.write(Password.toUtf8() + "\n");
        process.write(Password.toUtf8() + "\n");

        process.closeWriteChannel();

        if (!process.waitForFinished()) {
            strErrMsg = QString(tr("Failed to execute smbpasswd."));
            return -1;
        }

        if (process.exitCode() != 0) {
            strErrMsg = QString(tr("Failed to create user: %1").arg(process.readAllStandardError()));
            return -1;
        }

        // Retrieve updated user list after successful creation.
        QProcess pdbProcess;
        pdbProcess.start("pdbedit", QStringList() << "-L");
        if (pdbProcess.waitForFinished()) {
            QString output(pdbProcess.readAllStandardOutput());
            userLines = output.split('\n', Qt::SkipEmptyParts);
        }
    }
    else {
        // Caller is not authorized so the action can't be performed
        return 1;
    }

    return 0;
}


// Delete a user registered in Samba.
Q_SCRIPTABLE int SambaConfigHelper::DeleteUser(const QString &UserName, QStringList &userLines, QString &strErrMsg)
{
    // message().service() is the service name of the caller.
    // Check if the caller is authorized to following action.
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.DeleteUser",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result == PolkitQt1::Authority::Yes) {
        // Caller is authorized so we can perform the action

        // Validate username format (server-side defense-in-depth).
        if (!isValidUserName(UserName, strErrMsg)) {
            return -1;
        }

        QProcess process;
        process.start("smbpasswd", QStringList() << "-x" << UserName);
        process.waitForFinished();

        if (process.exitCode() != 0) {
            strErrMsg = QString(tr("Failed to delete user: %1").arg(process.readAllStandardError()));
            return -1;
        }

        // Retrieve updated user list after successful deletion.
        QProcess pdbProcess;
        pdbProcess.start("pdbedit", QStringList() << "-L");
        if (pdbProcess.waitForFinished()) {
            QString output(pdbProcess.readAllStandardOutput());
            userLines = output.split('\n', Qt::SkipEmptyParts);
        }
    }
    else {
        // Caller is not authorized so the action can't be performed
        return 1;
    }

    return 0;
}


QList<SambaUser> SambaConfigHelper::GetSambaUsers(const QString& server,   const QString& workgroup,
                                                  const QString& username, const QString& password, QString &strErrMsg)
{
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.GetSambaUsers",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result != PolkitQt1::Authority::Yes) {
        // Caller is not authorized so the action can't be performed
        return QList<SambaUser>{};
    }

    // 方法 1
    // // Sambaサーバに接続
    // SMBCCTX *ctx = smbc_new_context();
    // smbc_init_context(ctx);
    // smbc_setOptionUserData(ctx, NULL);

    // // 認証情報を提供するためのコールバック関数
    // // このコールバック関数は、Sambaサーバに接続するための認証情報を提供する役割を持つ
    // AuthCallback::setAuthData(workgroup, username, password);
    // smbc_setFunctionAuthDataWithContext(ctx, &AuthCallback::callback);

    // QString serverUrl = QString("smb://%1/%2").arg(server, workgroup);
    // // auto dir = smbc_opendir(url.toLocal8Bit().constData());
    // SMBCFILE *file = smbc_getFunctionOpendir(ctx)(ctx, serverUrl.toUtf8().constData());

    // // ユーザ情報を取得
    // QList<SambaUser> users;
    // struct smbc_dirent *dirent;
    // while ((dirent = smbc_getFunctionReaddir(ctx)(ctx, file)) != nullptr) {
    //     if (dirent->smbc_type == SMBC_WORKGROUP || dirent->smbc_type == SMBC_SERVER) {
    //         continue;
    //     }

    //     SambaUser user;
    //     user.username = QString::fromUtf8(dirent->name);
    //     users.append(user);
    // }

    // // 接続を閉じる
    // smbc_getFunctionClosedir(ctx)(ctx, file);
    // smbc_free_context(ctx, 1);


    // 方法 2
    QList<SambaUser> users;
    SMBCCTX *context = smbc_new_context();

    if (!context) {
        strErrMsg = QString(tr("Failed to create SMBCCTX."));
        return QList<SambaUser>{};
    }

    smbc_setTimeout(context, 10000);

    // Call smbc_setFunctionAuthData using AuthCallback class.
    AuthCallback::setAuthData(workgroup, username, password);
    smbc_setFunctionAuthData(context, &AuthCallback::callback);

    if (smbc_init_context(context) == nullptr) {
        strErrMsg = QString(tr("Failed to initialize SMBCCTX."));
        smbc_free_context(context, 1);
        return QList<SambaUser>{};
    }

    smbc_set_context(context);

    QString url = QString("smb://%1/%2").arg(server, workgroup);
    auto dirHandle = smbc_opendir(url.toLocal8Bit().constData());

    if (!dirHandle) {
        strErrMsg = QString(tr("Failed to open directory: %1")).arg(url);
        smbc_free_context(context, 1);
        return QList<SambaUser>{};
    }

    struct smbc_dirent *pEntry;
    while ((pEntry = smbc_readdir(dirHandle)) != nullptr) {
        if (pEntry->smbc_type == SMBC_FILE_SHARE) {
            SambaUser user;
            user.username = QString::fromUtf8(pEntry->name);

            // ユーザ詳細情報の取得
            QString userUrl = QString("%1/%2").arg(url, user.username);
            auto fileHandle = smbc_open(userUrl.toLocal8Bit().constData(), O_RDONLY, 0);
            if (fileHandle) {
                char buffer[1024] = {};
                ssize_t readSize = smbc_read(fileHandle, buffer, sizeof(buffer) - 1);
                if (readSize > 0) {
                    buffer[readSize] = '\0';
                    QString userDetails = QString::fromUtf8(buffer);

                    // ユーザ詳細情報のパース（例：簡易的なパース）
                    QStringList details = userDetails.split('\n');
                    for (auto &detail : details) {
                        if (detail.startsWith("Full Name:")) {
                            user.fullName = detail.mid(11).trimmed();
                        }
                        else if (detail.startsWith("Home Directory:")) {
                            user.homeDir = detail.mid(16).trimmed();
                        }
                        else if (detail.startsWith("Description:")) {
                            user.description = detail.mid(12).trimmed();
                        }
                    }
                }
                smbc_close(fileHandle);
            }

            users.append(user);
        }
    }

    smbc_closedir(dirHandle);
    smbc_free_context(context, 1);

    return users;
}


// Get local Samba users using pdbedit -L.
Q_SCRIPTABLE int SambaConfigHelper::GetLocalSambaUsers(QStringList &userLines, QString &strErrMsg)
{
    // message().service() is the service name of the caller.
    // Check if the caller is authorized to following action.
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.GetLocalSambaUsers",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result == PolkitQt1::Authority::Yes) {
        // Caller is authorized so we can perform the action
        QProcess process;
        process.start("pdbedit", QStringList() << "-L");

        if (!process.waitForStarted()) {
            strErrMsg = QString(tr("Failed to execute pdbedit."));
            return -1;
        }

        if (!process.waitForFinished()) {
            strErrMsg = QString(tr("pdbedit process timed out."));
            return -1;
        }

        if (process.exitCode() != 0) {
            strErrMsg = QString(tr("pdbedit exited with error: %1").arg(QString::fromLocal8Bit(process.readAllStandardError())));
            return -1;
        }

        QByteArray output = process.readAllStandardOutput();
        QString outputStr(output);
        userLines = outputStr.split('\n', Qt::SkipEmptyParts);
    }
    else {
        // Caller is not authorized so the action can't be performed
        return 1;
    }

    return 0;
}


int SambaConfigHelper::ChangeAuthMode(bool bAuth, QString &strErrMsg)
{
    // message().service() is the service name of the caller.
    // Check if the caller is authorized to following action.
    PolkitQt1::Authority::Result result;
    PolkitQt1::SystemBusNameSubject subject(QDBusContext::message().service());

    result = PolkitQt1::Authority::instance()->checkAuthorizationSync("org.presire.sambaconfig.server.ChangeAuthMode",
                                                                      subject, PolkitQt1::Authority::AllowUserInteraction);
    if (result == PolkitQt1::Authority::Yes) {
        // Caller is authorized so we can perform the action
        return ChangeAuthValue(bAuth, strErrMsg);
    }
    else {
        // Caller is not authorized so the action can't be performed
        return 1;
    }

    return 0;
}


QList<SambaUser> SambaConfigHelper::GetSambaUsersInfo(const QString& server,   const QString& workgroup,
                                                      const QString& username, const QString& password, QString &strErrMsg)
{
    return QList<SambaUser>{};
}


int SambaConfigHelper::ChangeAuthValue(bool bAuth, QString &strErrMsg)
{
    // This action must be authorized.
    QDomDocument doc;
    QFile file("/usr/share/polkit-1/actions/org.presire.sambaconfig.policy");

    if(!file.open(QIODevice::ReadOnly))
    {
        strErrMsg = tr("PolKit file could not be opened.");
        return -1;
    }

    QString parseError;
    int errorLine = 0, errorColumn = 0;
    if (!doc.setContent(&file, false, &parseError, &errorLine, &errorColumn))
    {
        file.close();
        strErrMsg = tr("PolKit XML parse error at line %1, column %2: %3").arg(errorLine).arg(errorColumn).arg(parseError);
        return -1;
    }
    file.close();

    // List of action IDs to modify.
    const QStringList actionIds = {
        "org.presire.sambaconfig.server.ReadSambaFile",
        "org.presire.sambaconfig.server.WriteSambaFile",
        "org.presire.sambaconfig.server.TestParm",
        "org.presire.sambaconfig.server.CreateUser",
        "org.presire.sambaconfig.server.DeleteUser",
        "org.presire.sambaconfig.server.GetSambaUsers"
    };

    const QString newValue = bAuth ? "yes" : "auth_admin";

    for (const QString &actionId : actionIds)
    {
        QDomElement el = doc.firstChildElement("policyconfig").firstChildElement("action");
        while (!el.isNull() && el.attribute("id", QString()) != actionId)
        {
            el = el.nextSiblingElement("action");
        }

        if (el.isNull())
        {
            strErrMsg = tr("PolKit action not found: %1").arg(actionId);
            return -1;
        }

        QDomElement defaults = el.firstChildElement("defaults");
        QDomElement allowActive = defaults.firstChildElement("allow_active");
        if (allowActive.isNull())
        {
            strErrMsg = tr("PolKit action missing allow_active element: %1").arg(actionId);
            return -1;
        }

        // Update or create text content.
        if (allowActive.firstChild().isNull())
        {
            allowActive.appendChild(doc.createTextNode(newValue));
        }
        else
        {
            allowActive.firstChild().toText().setData(newValue);
        }
    }

    // Write the changed value.
    if(!file.open(QIODevice::WriteOnly))
    {
        strErrMsg = tr("Could not write to PolKit action file.");
        return -1;
    }

    QTextStream stream(&file);
    doc.save(stream, 2);
    file.close();

    return 0;
}
