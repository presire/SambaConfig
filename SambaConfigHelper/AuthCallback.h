#ifndef AUTHCALLBACK_H
#define AUTHCALLBACK_H


#include <QString>
#include "libsmbclient.h"


// 認証情報を提供するためのクラス
class AuthCallback
{
private:
    static QString m_workgroup;
    static QString m_username;
    static QString m_password;

public:
    static void setAuthData(const QString &workgroup, const QString &username, const QString &password)
    {
        m_workgroup = workgroup;
        m_username  = username;
        m_password  = password;
    }

    static void callback(SMBCCTX *c, const char *srv, const char *shr, char *wg, int wglen, char *un, int unlen, char *pw, int pwlen)
    {
        strncpy(wg, m_workgroup.toUtf8().constData(), wglen - 1);
        wg[wglen - 1] = '\0';
        strncpy(un, m_username.toUtf8().constData(), unlen - 1);
        un[unlen - 1] = '\0';
        strncpy(pw, m_password.toUtf8().constData(), pwlen - 1);
        pw[pwlen - 1] = '\0';
    }

    static void callback(const char *srv, const char *shr, char *wg, int wglen, char *un, int unlen, char *pw, int pwlen)
    {
        strncpy(wg, m_workgroup.toUtf8().constData(), wglen - 1);
        wg[wglen - 1] = '\0';
        strncpy(un, m_username.toUtf8().constData(), unlen - 1);
        un[unlen - 1] = '\0';
        strncpy(pw, m_password.toUtf8().constData(), pwlen - 1);
        pw[pwlen - 1] = '\0';
    }
};


#endif // AUTHCALLBACK_H
