#ifndef VALIDUSERMANAGER_H
#define VALIDUSERMANAGER_H


#include <QObject>
#include <QProcess>
#include <QFuture>
#include <QtConcurrent>
#include <grp.h>
#include "SambaConfigUtility.h"


class ValidUserManager : public QObject
{
    Q_OBJECT

private:    // Variables
    QString m_PDBEditPath;
    QString m_ErrMsg;
    SambaConfigUtility m_Utility;

public:     // Variables

private:    // Methods
    ValidUserManager(QObject *parent = nullptr)
    {}

    ValidUserManager(const ValidUserManager&)            = delete;
    ValidUserManager& operator=(const ValidUserManager&) = delete;

    // Helper function to load samba-users / system-groups.
    QStringList loadValidUserInternal(const QString &pdbEditPath)
    {
        QStringList users;

        // Check execute permission for pdbedit.
        auto iRet = m_Utility.getExecuteFilePermission(pdbEditPath);
        if (iRet != 0) {
            m_ErrMsg = m_Utility.getErrorMessage();
            return QStringList{};
        }

        // Get the user name registered in Samba.
        QProcess process;
        process.start(pdbEditPath, QStringList() << "-L");

        if (!process.waitForFinished()) {
            m_ErrMsg = tr("Error: Process failed to start or timed out");
            return QStringList{};
        }

        QByteArray output = process.readAllStandardOutput();
        QString outputStr(output);
        QStringList lines = outputStr.split('\n', Qt::SkipEmptyParts);

        for (const QString &line : lines) {
            QStringList parts = line.split(':');
            if (!parts.isEmpty()) {
                users.push_back(parts.first());
            }
        }

        // Get the group name that exists in the system.
        struct group *grp;

        /// Start retrieving group database. (reset to beginning)
        setgrent();

        /// Read all group entries.
        while ((grp = getgrent()) != nullptr) {
            users.append("@" + QString::fromLocal8Bit(grp->gr_name));
        }

        /// Close the group database.
        endgrent();

        return users;
    }

public:    // Methods
    static ValidUserManager& getInstance()
    {
        static ValidUserManager instance;
        return instance;
    }

    // Get pdbedit command path.
    Q_INVOKABLE void isPDBEditAvailable()
    {
        QString path = m_Utility.findCommandInPath("pdbedit");
        if (!path.isEmpty()) {
            // pdbedit is found in PATH.
            m_PDBEditPath = path;
            emit pdbEditPathFound(m_PDBEditPath);
        }
    }

    // Load samba-users / system-groups.
    Q_INVOKABLE void loadValidUser(const QString &pdbEditPath)
    {
        std::ignore = QtConcurrent::run([this, pdbEditPath]() {
            QStringList validusers = loadValidUserInternal(pdbEditPath);
            bool success           = !validusers.isEmpty();

            emit validUserLoaded(success, validusers, m_ErrMsg);
        });
    }

signals:
    void pdbEditPathFound(const QString &path);
    void validUserLoaded(bool success,
                         const QStringList &validusers,
                         const QString     &errorMessage);
};


#endif  // VALIDUSERMANAGER_H
