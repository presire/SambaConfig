#ifndef PDB_H
#define PDB_H

#include <QObject>

class PDB : public QObject
{
    Q_OBJECT

private:    // Veriables

public:     // Variables

private:    // Methods
    int GetDatabase(struct pdb_methods *in, struct pdb_methods *out, const char *username);

public:
    explicit PDB(QObject *parent = nullptr);

signals:
};

#endif // PDB_H
