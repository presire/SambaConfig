#include <QtDBus>
#include <QFile>
#include "Testparm.h"


Testparm::Testparm(QObject *parent) : QObject(parent)
{
}


Testparm::~Testparm()
{
}


Testparm& Testparm::getInstance()
{
    static Testparm instance;
    return instance;
}


// Execute testparm command on local computer.
int Testparm::executeTestparmCommand(const QString &TestparmComandPath, const QString &SambaFilePath, const int option)
{
    QStringList aryOptions = {};
    switch (option) {
    case 0:
        aryOptions.append({"-s", SambaFilePath});
        break;
    case 1:
        aryOptions.append({"-v", SambaFilePath});
        break;
    case 2:
        aryOptions.append({"--show-all-parameters", SambaFilePath});
        break;
    default:
        aryOptions.append({"-s", SambaFilePath});
        break;
    }

    // Check execution authority of the testparm command.
    auto iRet = m_Utility.getExecuteFilePermission(TestparmComandPath);
    if (iRet == 0) {
        // Check read authority of the smb.conf.
        iRet = m_Utility.getReadFilePermission(SambaFilePath);

        if (iRet == 0) {
            iRet = executeTestparmCommand(TestparmComandPath, aryOptions, option);
        }
        else if (iRet == -1) {
            // Execute testparm command with administrative privileges.
            if (executeTestparmCommandFromHelper(TestparmComandPath, aryOptions, option)) {
                return -1;
            }
        }
        else if (iRet == -2) {
            // Not exist smb.conf file.
            m_strErrMsg = m_Utility.getErrorMessage();
            return iRet;
        }
    }
    else if (iRet == -1) {
        // Execute testparm command with administrative privileges.
        if (executeTestparmCommandFromHelper(TestparmComandPath, aryOptions, option)) {
            return -1;
        }
    }
    else if (iRet == -2) {
        // Not exist testparm command.
        m_strErrMsg = m_Utility.getErrorMessage();
        return iRet;
    }

    return iRet;
}


// Execute testparm command on local computer.
int Testparm::executeTestparmCommand(const QString &TestparmComandPath, const QStringList &aryOptions, const int option)
{
    QString strStdMsg = "",
            strErrMsg = "";

    // Check mode.
    bool bTestOption    = false,
         bVerboseOption = false;
    foreach(const auto &option, aryOptions) {
        static const QRegularExpression RegExTest("-s");
        QRegularExpressionMatch matchTest = RegExTest.match(option);
        if(matchTest.hasMatch()) {
            // If testparm command is test mode.
            bTestOption = true;
        }

        static const QRegularExpression RegExVerbose("-v");
        QRegularExpressionMatch matchVerbose = RegExVerbose.match(option);
        if(matchVerbose.hasMatch()) {
            // If testparm command is verbose mode.
            bVerboseOption = true;
        }
    }

    // Execute testparm command, and then get output.
    QProcess Process;
    QObject::connect(&Process, static_cast<void(QProcess::*)(int, QProcess::ExitStatus)>(&QProcess::finished),
                     [&Process, &strStdMsg, &strErrMsg, bTestOption]([[maybe_unused]] int exitCode, [[maybe_unused]] QProcess::ExitStatus exitStatus) {
                         strStdMsg  = QString::fromLocal8Bit(Process.readAllStandardError());
                         strStdMsg += QString::fromLocal8Bit(Process.readAllStandardOutput());

                         if(bTestOption && strStdMsg.isEmpty()) {
                             strStdMsg = tr("Success.") + QString("\n") + tr("There is nothing wrong with smb.conf file.");
                         }
                     });

    // Start process.
    Process.start(TestparmComandPath, aryOptions);

    // Once the process starts, send [Enter] key.
    if (bVerboseOption && Process.waitForStarted()) {
        Process.write("\n");
    }

    // Wait for process.
    Process.waitForFinished();

    // Get standard-output message.
    m_TestparmOutput = strStdMsg;

    return 0;
}


// Execute testparm command on local computer using D-Bus. (Send helper executable)
int Testparm::executeTestparmCommandFromHelper(const QString &TestparmComandPath, const QStringList &aryOptions, const int option)
{
    // Execute testparm command with administrative privileges.
    QDBusConnection bus = QDBusConnection::systemBus();

    if (!bus.isConnected()) {
        m_strErrMsg = tr("Cannot connect to the D-Bus system bus.");
        return -1;
    }

    // this is our Special Action that after allowed will call the helper
    QDBusMessage message = QDBusMessage::createMethodCall("org.presire.sambaconfig",
                                                          "/org/presire/sambaconfig",
                                                          "org.presire.sambaconfig.server",
                                                          QLatin1String("ExecuteTestparm"));

    // If a method in a helper file has arguments, enter the arguments.
    QList<QVariant> ArgsToHelper;
    ArgsToHelper << QVariant::fromValue(TestparmComandPath) << QVariant::fromValue(aryOptions);
    message.setArguments(ArgsToHelper);

    // Send a message to DBus. (Execute the helper file.)
    QDBusMessage reply = bus.call(message);

    // Receive the return value (including arguments) from the helper file.
    // The methods in the helper file have two arguments, so check them.
    if (reply.type() == QDBusMessage::ReplyMessage) {
        // Validate reply argument count.
        if (reply.arguments().size() < 3) {
            m_strErrMsg = tr("Invalid D-Bus reply format.");
            return -1;
        }

        // Get return value from return parameter
        // the reply can be anything, here receive values.
        if (reply.arguments().at(0).toInt() == -1) {
            // If the helper file method fails after successful authentication
            m_strErrMsg = reply.arguments().at(2).toString();
            return -1;
        }
        else if (reply.arguments().at(0).toInt() == 1) {
            // Cancel authentication.
            return 1;
        }

        if (reply.arguments().at(0).toInt() == 0 && option == 0) {
            // Success testparm command with test mode.
            m_TestparmOutput = tr("Success.") + QString("\n") + tr("There is nothing wrong with smb.conf file.");
        }
        else {
            // Success testparm command without test mode.
            m_TestparmOutput = reply.arguments().at(2).toString() + reply.arguments().at(1).toString();
        }
    }
    else if (reply.type() == QDBusMessage::MethodCallMessage) {
        m_strErrMsg = tr("Message did not receive a reply. (timeout by message bus)");
        return -1;
    }
    else if (reply.type() == QDBusMessage::ErrorMessage) {
        m_strErrMsg = tr("Could not send message to D-Bus.");
        return -1;
    }

    return 0;
}


// Get result of testparm command from helper executable.
QString Testparm::getCommandResult()
{
    return m_TestparmOutput;
}


// Download smb.conf file from remote server. (Currently unused - remote feature not implemented)
int Testparm::downloadSambaConfigFile(int width, int height, bool bDark, int fontPadding)
{
    Q_UNUSED(width)
    Q_UNUSED(height)
    Q_UNUSED(bDark)
    Q_UNUSED(fontPadding)
    return 0;
}


// Get path to smb.conf on remote server. (Currently unused - remote feature not implemented)
QString Testparm::getSambaConfigFilePath()
{
    return "";
}


// Execute testparm command on remote server. (Currently unused - remote feature not implemented)
int Testparm::executeRemoteTestparmCommand(QString TestparmComandPath, QString RemoteFilePath, int option)
{
    Q_UNUSED(TestparmComandPath)
    Q_UNUSED(RemoteFilePath)
    Q_UNUSED(option)
    return 0;
}


// Disconnect from remote server. (Currently unused - remote feature not implemented)
int Testparm::disconnectFromServer()
{
    return 0;
}


// Get error message.
QString Testparm::getErrorMessage()
{
    return m_strErrMsg;
}
