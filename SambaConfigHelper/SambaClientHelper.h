#ifndef SSHCLIENTHELPER_H
#define SSHCLIENTHELPER_H

#include <QCoreApplication>
#include <QList>
#include <QDBusConnection>
#include <QDBusContext>
#include <QDBusMessage>


class SambaClientHelper : public QCoreApplication, protected QDBusContext
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.presire.sshconfig.client")

private:

public:

public:
    SambaClientHelper(int argc, char *argv[]);
    virtual ~SambaClientHelper() override;

public Q_SLOTS:

};

#endif // SSHCLIENTHELPER_H
