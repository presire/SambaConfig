#include <QCoreApplication>
// #include "SMB/lib/util/talloc_stack.h"
// #include "SMB/lib/replace/replace.h"
// #include "SMB/libcli/security/dom_sid.h"
#include "util/time.h"
#include "util/data_blob.h"
// #include "param.h"
#include "passdb.h"
#include "libsmbclient.h"
// #include "ldb.h"
// #include "tdb.h"
#include "PDB.h"

#ifdef _DEBUG
    #include <QDebug>
#endif


PDB::PDB(QObject *parent) : QObject{parent}
{
}


// Add all currently available users to another db.
int PDB::GetDatabase(struct pdb_methods *in, struct pdb_methods *out, const char *username)
{
    NTSTATUS status;

    struct samr_displayentry userentry = {};

#ifdef _DEBUG
    qDebug() << QString(tr("export_database: username = %1")).arg(username);
#endif

    TALLOC_CTX *mem_ctx = talloc_new(nullptr);
    pdb_search *u_search = pdb_search_init(mem_ctx, PDB_USER_SEARCH);
    if (u_search == NULL) {

#ifdef _DEBUG
        qDebug() << QString(tr("pdb_search_init failed"));
#endif

        return 1;
    }

    if (!in->search_users(in, u_search, 0)) {

#ifdef _DEBUG
        qDebug() << QString(tr("Could not start searching users"));
#endif

        TALLOC_FREE(u_search);

        return 1;
    }

    while (u_search->next_entry(u_search, &userentry)) {
        struct samu *user;
        struct samu *account;
        struct dom_sid user_sid;

#ifdef _DEBUG
        qDebug() << QString(tr("Processing account %1")).arg(userentry.account_name);
#endif

        if ((username != NULL) && (strcmp(username, userentry.account_name) != 0)) {
            // ignore unwanted users
            continue;
        }

        TALLOC_CTX *ctx = nullptr;
        user = samu_new(ctx);
        if (user == NULL) {

#ifdef _DEBUG
            qDebug() << QString(tr("talloc failed"));
#endif
            break;
        }

        //sid_compose(&user_sid, get_global_sam_sid(), userentry.rid);

        status = in->getsampwsid(in, user, &user_sid);

        if (!NT_STATUS_IS_OK(status)) {

#ifdef _DEBUG
            qDebug() << QString(tr("getsampwsid failed: %1")).arg(nt_errstr(status));
#endif

            TALLOC_FREE(user);
            continue;
        }

        account = samu_new(NULL);
        if (account == NULL) {
            fprintf(stderr, "export_database: Memory allocation "
                            "failure!\n");
            TALLOC_FREE( user );
            TALLOC_FREE(u_search);
            return 1;
        }

        printf("Importing account for %s...", user->username);
        status = out->getsampwnam(out, account, user->username);

        if (NT_STATUS_IS_OK(status)) {
            status = out->update_sam_account( out, user );
        }
        else {
            status = out->add_sam_account(out, user);
        }

        if ( NT_STATUS_IS_OK(status) ) {
            printf( "ok\n");
        }
        else {
            printf( "failed\n");
        }

        TALLOC_FREE( account );
        TALLOC_FREE( user );
    }

    TALLOC_FREE(u_search);

    return 0;
}
