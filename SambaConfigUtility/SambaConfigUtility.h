#ifndef SAMBACONFIGUTILITY_H
#define SAMBACONFIGUTILITY_H

#include <QObject>
#include "SambaConfigUtilityExport.h"


struct UserInfo {
    QString username;
    uid_t   uid;
    uid_t   gid;
    QString fullName;
    QString homeDir;
    QString shell;

    bool isEmpty() const
    {
        return username.isEmpty() && fullName.isEmpty() &&
               homeDir.isEmpty()  && shell.isEmpty();
    }
};


class SAMBACONFIGUTILITY_EXPORT SambaConfigUtility : public QObject
{
    Q_OBJECT

private:    // Varibles
    QString m_ErrMsg;

private:    // Methods


public:     // Methods
    explicit SambaConfigUtility(QObject *parent = nullptr);
    virtual ~SambaConfigUtility() = default;

    // Get information about the user running the application.
    UserInfo    getCurrentUserInfo();

    // Get read permission for a file.
    int     getReadFilePermission(const QString &FilePath);

    // Get write permission for a file.
    int     getWriteFilePermission(const QString &FilePath);

    // Get execute permission for a file.
    int     getExecuteFilePermission(const QString &FilePath);

    // Get groups of the current user.
    QStringList getUserGroups();
    QStringList getUserGroups(QString &errMsg);

    // Find a command in PATH directories.
    QString findCommandInPath(const QString &commandName);

    // Execute process.
    void    executeProcess(const QString &CommandPath, QStringList &Options);
    void    executeProcess(const QString &CommandPath, QStringList &Options, QStringList &InputValues);

    // Get error message.
    QString getErrorMessage() const;

signals:
    void resultProcess(int status, QString StdOutput = "", QString StdErrorOutput = "");

private slots:

};

#endif // SAMBACONFIGUTILITY_H
