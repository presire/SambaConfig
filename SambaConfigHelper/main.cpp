#include <QCoreApplication>
#include "SambaConfigHelper.h"


int main(int argc, char *argv[])
{
    QCoreApplication a(argc, argv);

    SambaConfigHelper ClientHelper(argc, argv);

    return a.exec();
}
