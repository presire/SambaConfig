#pragma once

#include <QObject>
#include <QVariantMap>
#include <QFuture>


class SambaConfigWriter : public QObject
{
    Q_OBJECT

private:    // Variables
    QString m_strErrMsg;

public:     // Variables

private:    // Methods
    SambaConfigWriter(QObject *parent = nullptr);
    ~SambaConfigWriter();
    SambaConfigWriter(const SambaConfigWriter&)            = delete;
    SambaConfigWriter& operator=(const SambaConfigWriter&) = delete;

    // 元ファイルの行をインプレース修正して新しいsmb.confテキストを生成
    QString buildModifiedConfig(const QStringList &rawLines, const QVariantList &sections);

    // SambaModelのデータからセクション名→データのマップを作成
    QMap<QString, QVariantMap> buildSectionDataMap(const QVariantList &sections);

    // 新規セクションのテキストを生成
    QString generateNewSection(const QString &sectionName, const QVariantMap &sectionData);

    // SambaModelデータからsmb.confのキー=値ペアを生成
    QMap<QString, QString> convertToSmbConfKeyValues(const QVariantMap &sectionData, const QString &sectionName);

    // D-Bus経由でWriteSambaFileを呼び出す（コンテンツ文字列を直接送信）
    int callWriteSambaFile(const QString &srcFile, const QString &bakFile,
                           const QString &contents);

public:     // Methods
    static SambaConfigWriter& getInstance();

    // メインエントリポイント: smb.confファイルを書き込む
    Q_INVOKABLE void writeConfig(const QString &srcFilePath,
                                 const QVariantList &sections,
                                 const QStringList &rawLines);

    // エラーメッセージの取得
    Q_INVOKABLE QString getErrorMessage() const { return m_strErrMsg; }

signals:
    void writeCompleted();
    void errorOccurred(const QString &error);
};
