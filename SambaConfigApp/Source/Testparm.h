#ifndef Testparm_H
#define Testparm_H

#include <QObject>
#include "SambaConfigUtility.h"


class Testparm : public QObject
{
    Q_OBJECT

private:
    QString                        m_TestparmOutput;
    QString                        m_strErrMsg;
    SambaConfigUtility             m_Utility;

private:
    explicit Testparm(QObject *parent = nullptr);                       // Constructor
    Testparm(const Testparm&)               = delete;                   // Constructor
    Testparm& operator=(const Testparm&)    = delete;                   // Constructor
    ~Testparm();                                                        // Destructor

    // Execute testparm command on local computer.
    int     executeTestparmCommand(const QString &TestparmComandPath,
                                   const QStringList &aryOptions,
                                   const int option);

    // Execute testparm command on local computer using D-Bus. (Send helper executable)
    int     executeTestparmCommandFromHelper(const QString &strTestparmComandPath,
                                             const QStringList &aryOptions,
                                             const int option);

public:
    static Testparm& getInstance();

    // Execute sshd command on local computer.
    Q_INVOKABLE int         executeTestparmCommand(const QString &TestparmComandPath,
                                                   const QString &SambaFilePath,
                                                   const int option);

    // Get result of sshd command from helper executable.
    Q_INVOKABLE QString     getCommandResult();

    // Download sshd_config file from remote server.
    Q_INVOKABLE int         downloadSambaConfigFile(int width, int height, bool bDark, int fontPadding);

    // Get path to sshd_config on remote server.
    Q_INVOKABLE QString     getSambaConfigFilePath();

    // Execute sshd command.
    Q_INVOKABLE int         executeRemoteTestparmCommand(QString strSSHDComandPath, QString strSSHFilePath, int option);

    // Disconnect from remote server.
    Q_INVOKABLE int         disconnectFromServer();

    // Get error message.
    Q_INVOKABLE QString     getErrorMessage();

private slots:

signals:
    void resultProcess(int status, QString strErrMsg = "");
    void downloadSambaFileFromServer(QString strSSHConfigFilePath, QString strContents);
    void readTesparmResult(int status, QString strMessage);
};

#endif // Testparm_H
