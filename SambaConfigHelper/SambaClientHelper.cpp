#include <QTimer>
#include <QFileInfo>
#include <QException>
#include <QTextStream>
#include "polkitqt1-authority.h"
#include "SambaClientHelper.h"

#if _DEBUG
   #include <QDebug>
#endif


SambaClientHelper::SambaClientHelper(int argc, char *argv[]) : QCoreApplication(argc, argv)
{
#if _DEBUG
    qDebug() << "Creating ClientHelper";
#endif

    //(void) new SSHConfigAdaptor(this);

    QDBusConnection bus = QDBusConnection::systemBus();

    // Register the DBus service
    if (!bus.registerService("org.presire.sshconfig"))
    {
        QTextStream ErrStream(stderr);
        ErrStream << bus.lastError().message();

        QTimer::singleShot(0, this, &QCoreApplication::quit);
        return;
    }

    // Register the DBus object
    if (!bus.registerObject("/org/presire/sshconfig", this))
    {
        QTextStream ErrStream(stderr);
        ErrStream << "unable to register service interface to dbus";

        QTimer::singleShot(0, this, &QCoreApplication::quit);
        return;
    }

    // Normally, it will set a timeout, so this software can free some resources of the poor client machine.
    QTimer::singleShot(30 * 1000, this, &QCoreApplication::quit);
}


SambaClientHelper::~SambaClientHelper()
{
#if _DEBUG
    qDebug() << "Destroying ClientHelper";
#endif
}

