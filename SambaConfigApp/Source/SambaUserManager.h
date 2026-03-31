#pragma once

#include <QObject>
#include <QFuture>
#include <QtConcurrent>
#include <QVariantList>
#include <QVariantMap>
#include <QRegularExpression>


class SambaUserManager : public QObject
{
    Q_OBJECT

private:    // Variables
    QString              m_strErrMsg;
    QList<QFuture<void>> m_futures;

public:     // Variables

private:    // Methods
    explicit SambaUserManager(QObject *parent = nullptr);
    ~SambaUserManager() override;

    SambaUserManager(const SambaUserManager&)            = delete;
    SambaUserManager& operator=(const SambaUserManager&) = delete;

    // Call GetLocalSambaUsers D-Bus method on Helper.
    int getLocalSambaUsersViaDBus(QStringList &userLines, QString &strErrMsg);

    // Call CreateUser D-Bus method on Helper (returns updated user list).
    int createUserViaDBus(const QString &userName, const QString &password, QStringList &userLines, QString &strErrMsg);

    // Call DeleteUser D-Bus method on Helper (returns updated user list).
    int deleteUserViaDBus(const QString &userName, QStringList &userLines, QString &strErrMsg);

    // Parse pdbedit -L output lines into QVariantList.
    QVariantList parseUserLines(const QStringList &userLines);

    // Validate username format.
    bool validateUserName(const QString &userName, QString &strErrMsg);

public:     // Methods
    static SambaUserManager& getInstance();

    // Load Samba users list asynchronously via D-Bus Helper.
    Q_INVOKABLE void loadSambaUsers();

    // Add a new Samba user (calls CreateUser D-Bus method).
    Q_INVOKABLE void addUser(const QString &userName, const QString &password);

    // Change password for an existing Samba user (calls CreateUser D-Bus method).
    Q_INVOKABLE void changePassword(const QString &userName, const QString &password);

    // Delete a Samba user (calls DeleteUser D-Bus method).
    Q_INVOKABLE void deleteUser(const QString &userName);

    // Get Linux system users (UID >= 1000), excluding those already registered as Samba users.
    Q_INVOKABLE QStringList getAvailableLinuxUsers(const QVariantList &sambaUsers);

    // Get error message.
    Q_INVOKABLE QString getErrorMessage();

signals:
    void sambaUsersLoaded(bool success, const QVariantList &users, const QString &errorMessage);
    void userCreated(bool success, const QString &userName, const QVariantList &users, const QString &errorMessage);
    void userDeleted(bool success, const QString &userName, const QVariantList &users, const QString &errorMessage);
    void passwordChanged(bool success, const QString &userName, const QString &errorMessage);
};
