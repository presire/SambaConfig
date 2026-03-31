// This is an example not a library
/*
    SPDX-FileCopyrightText: 2008 Daniel Nicoletti <dantti85-pk@yahoo.com.br>
    SPDX-FileCopyrightText: 2009 Radek Novacek <rnovacek@redhat.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

#ifndef SAMPLE_HELPER_H
#define SAMPLE_HELPER_H

#include <QCoreApplication>
#include <QList>
#include <QDBusConnection>
#include <QDBusContext>
#include <QDBusMessage>
#include <QDBusMetaType>
#include <QDateTime>
#include <QFileInfo>
#include <QProcess>
#include <QRegularExpression>
#include <QLocale>
#include <QTranslator>


// Structure that stores Samba user information
struct SambaUser {
    QString username;
    QString fullName;
    QString homeDir;
    QString description;
};

// Define QList<SambaUser> as SambaUsers.
using SambaUsers = QList<SambaUser>;

// Declare the type as available in QVariant.
Q_DECLARE_METATYPE(SambaUsers)


class SambaConfigHelper : public QCoreApplication, protected QDBusContext
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.presire.sambaconfig.server")

private:    // Variables
    QStringList  m_Args;
    QString      m_strSysConf;
    QTranslator  m_Translator;
    QString      m_strStdOutput;

public:
    static QString s_WorkGroup;
    static QString s_UserName;
    static QString s_Password;

public:     // Variables

private:    // Methods
    bool    isAllowedPath(const QString &filePath, QString &strErrMsg);
    bool    isAllowedTestparmPath(const QString &commandPath, QString &strErrMsg);
    bool    isValidUserName(const QString &userName, QString &strErrMsg);
    int     ReadSambaValues(const QString strFilePath, QString &strContents, QString &strErrMsg);
    int     WriteSambaValues(const QString strSrcSambaFile, const QString strBakSambaFile, const QString strContents, QString &strErrMsg);
    int     ChangeAuthValue(bool bAuth, QString &strErrMsg);

public:     // Methods
    SambaConfigHelper(int argc, char *argv[]);
    virtual ~SambaConfigHelper() override;

public Q_SLOTS:
    Q_SCRIPTABLE int    ReadSambaFile(const QString strFilePath, QString &strContents, QString &strErrMsg);
    Q_SCRIPTABLE int    WriteSambaFile(const QString strSrcSambaFile, const QString strBakSambaFile,
                                       const QString strContents, QString &strErrMsg);
    Q_SCRIPTABLE int    ExecuteTestParm(const QString strTestParmComandPath, const QStringList aryOptions,
                                        QString &strStdMsg, QString &strErrMsg);
    Q_SCRIPTABLE int    CreateUser(const QString &UserName, const QString &Password, QStringList &userLines, QString &strErrMsg);
    Q_SCRIPTABLE int    DeleteUser(const QString &UserName, QStringList &userLines, QString &strErrMsg);
    Q_SCRIPTABLE QList<SambaUser>
                        GetSambaUsers(const QString& server,   const QString& workgroup,
                                      const QString& username, const QString& password, QString &strErrMsg);
    Q_SCRIPTABLE QList<SambaUser>
                        GetSambaUsersInfo(const QString& server,   const QString& workgroup,
                                          const QString& username, const QString& password, QString &strErrMsg);
    Q_SCRIPTABLE int    GetLocalSambaUsers(QStringList &userLines, QString &strErrMsg);
    Q_SCRIPTABLE int    ChangeAuthMode(bool bAuth, QString &strErrMsg);
};

#endif
