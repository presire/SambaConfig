#include <QFile>
#include <QTextStream>
#include <QRegularExpression>
#include <QDateTime>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QtConcurrent>
#include "SambaConfigWriter.h"


SambaConfigWriter::SambaConfigWriter(QObject *parent) : QObject(parent)
{
}


SambaConfigWriter::~SambaConfigWriter()
{
}


SambaConfigWriter& SambaConfigWriter::getInstance()
{
    static SambaConfigWriter instance;
    return instance;
}


void SambaConfigWriter::writeConfig(const QString &srcFilePath,
                                     const QVariantList &sections,
                                     const QStringList &rawLines)
{
    QFuture<void> future = QtConcurrent::run([this, srcFilePath, sections, rawLines]() {
        // インプレース修正でsmb.confテキストを生成
        QString modifiedConfig = buildModifiedConfig(rawLines, sections);

        if (modifiedConfig.isEmpty()) {
            emit errorOccurred(tr("Failed to generate modified configuration."));
            return;
        }

        // バックアップファイルパス
        QString bakFilePath = srcFilePath + ".bak." +
                              QDateTime::currentDateTime().toString("yyyyMMddHHmmss");

        // D-Bus経由でコンテンツを直接送信して書き込み
        int result = callWriteSambaFile(srcFilePath, bakFilePath, modifiedConfig);
        if (result != 0) {
            emit errorOccurred(m_strErrMsg);
            return;
        }

        emit writeCompleted();
    });
}


QMap<QString, QVariantMap> SambaConfigWriter::buildSectionDataMap(const QVariantList &sections)
{
    QMap<QString, QVariantMap> sectionMap;
    for (const auto &section : sections) {
        QVariantMap data = section.toMap();
        QString shareName = data["shareName"].toString();
        sectionMap[shareName] = data;
    }
    return sectionMap;
}


QMap<QString, QString> SambaConfigWriter::convertToSmbConfKeyValues(const QVariantMap &sectionData,
                                                                     const QString &sectionName)
{
    QMap<QString, QString> kvPairs;

    // 基本プロパティ → smb.confキーへの変換
    if (sectionName.toLower() == "global") {
        // [global]セクション: portsはextraParamsではなくportsプロパティに格納
        QStringList ports = sectionData["ports"].toStringList();
        if (!ports.isEmpty()) {
            kvPairs["smb ports"] = ports.join(" ");
        }
    }
    else {
        // 共有セクション
        QString path = sectionData["directory"].toString();
        if (!path.isEmpty()) {
            kvPairs["path"] = path;
        }

        QString description = sectionData["description"].toString();
        if (!description.isEmpty()) {
            kvPairs["comment"] = description;
        }

        // permissions → read only
        QString permissions = sectionData["permissions"].toString();
        if (permissions == "Read Only") {
            kvPairs["read only"] = "yes";
        }
        else if (permissions == "Read/Write") {
            kvPairs["read only"] = "no";
        }

        // visibility → browseable
        QString visibility = sectionData["visibility"].toString();
        if (visibility == "Visible") {
            kvPairs["browseable"] = "yes";
        }
        else if (visibility == "Hidden") {
            kvPairs["browseable"] = "no";
        }

        // valid users
        bool bAllUsers = sectionData["bAllUsers"].toBool();
        if (!bAllUsers) {
            QStringList users = sectionData["users"].toStringList();
            if (!users.isEmpty()) {
                kvPairs["valid users"] = users.join(" ");
            }
        }
    }

    // extraParams → smb.confキー（キー名はそのまま使用）
    QVariantMap extraParams = sectionData["extraParams"].toMap();
    for (auto it = extraParams.constBegin(); it != extraParams.constEnd(); ++it) {
        QString value = it.value().toString();
        if (!value.isEmpty()) {
            kvPairs[it.key()] = value;
        }
    }

    return kvPairs;
}


QString SambaConfigWriter::buildModifiedConfig(const QStringList &rawLines, const QVariantList &sections)
{
    if (rawLines.isEmpty() && sections.isEmpty()) {
        return QString();
    }

    // SambaModelのセクションデータをマップに変換
    auto sectionDataMap = buildSectionDataMap(sections);

    // 元ファイルが空の場合（新規作成）
    if (rawLines.isEmpty()) {
        QString result;
        for (const auto &section : sections) {
            QVariantMap data = section.toMap();
            QString shareName = data["shareName"].toString();
            result += generateNewSection(shareName, data);
            result += "\n";
        }
        return result;
    }

    // 元ファイルをインプレース修正
    QStringList outputLines = rawLines;
    static QRegularExpression sectionRegex(R"(^\s*\[(.*?)\]\s*$)");

    // セクションの開始行と終了行を特定
    struct SectionRange {
        QString name;
        int startLine;  // [name]の行
        int endLine;    // 次のセクションの前の行（最後のセクションはファイル末尾）
    };
    QList<SectionRange> sectionRanges;

    for (int i = 0; i < outputLines.size(); ++i) {
        auto match = sectionRegex.match(outputLines[i]);
        if (match.hasMatch()) {
            SectionRange range;
            range.name = match.captured(1);
            range.startLine = i;
            range.endLine = outputLines.size() - 1;

            // 前のセクションの終了行を設定
            if (!sectionRanges.isEmpty()) {
                sectionRanges.last().endLine = i - 1;
            }
            sectionRanges.append(range);
        }
    }

    // 処理済みセクション名を記録
    QSet<QString> processedSections;

    // 削除されたセクションを特定（元ファイルにあるがSambaModelにないセクション）
    QSet<int> linesToRemove;
    for (const auto &range : sectionRanges) {
        if (!sectionDataMap.contains(range.name)) {
            // このセクションは削除された
            for (int i = range.startLine; i <= range.endLine; ++i) {
                linesToRemove.insert(i);
            }
        }
    }

    // 各セクションのキー=値行を更新
    for (const auto &range : sectionRanges) {
        if (sectionDataMap.contains(range.name)) {
            QVariantMap data = sectionDataMap[range.name];
            auto kvPairs = convertToSmbConfKeyValues(data, range.name);

            // セクション内の既存キーを更新
            QSet<QString> updatedKeys;
            for (int i = range.startLine + 1; i <= range.endLine; ++i) {
                if (linesToRemove.contains(i)) continue;

                QString trimmedLine = outputLines[i].trimmed();
                if (trimmedLine.isEmpty() || trimmedLine.startsWith('#') || trimmedLine.startsWith(';')) {
                    continue;  // コメント行と空行はそのまま保持
                }

                // キー=値行を解析
                int equalPos = trimmedLine.indexOf('=');
                if (equalPos == -1) continue;

                QString key = trimmedLine.left(equalPos).trimmed();

                if (kvPairs.contains(key)) {
                    // 値を更新（元のインデントを保持）
                    int leadingSpaces = 0;
                    while (leadingSpaces < outputLines[i].size() &&
                           (outputLines[i][leadingSpaces] == ' ' || outputLines[i][leadingSpaces] == '\t')) {
                        ++leadingSpaces;
                    }
                    QString indent = outputLines[i].left(leadingSpaces);
                    outputLines[i] = indent + key + " = " + kvPairs[key];
                    updatedKeys.insert(key);
                }
                else if (key == "valid users" && sectionDataMap[range.name]["bAllUsers"].toBool()) {
                    // bAllUsersがtrueの場合、valid users行を削除
                    linesToRemove.insert(i);
                    updatedKeys.insert(key);
                }
            }

            // 未更新のキー（新規追加）をセクション末尾に挿入
            QStringList newLines;
            for (auto it = kvPairs.constBegin(); it != kvPairs.constEnd(); ++it) {
                if (!updatedKeys.contains(it.key())) {
                    // 既存のインデントスタイルを推定（デフォルトは3スペース）
                    QString indent = "   ";
                    for (int i = range.startLine + 1; i <= range.endLine; ++i) {
                        QString line = outputLines[i];
                        if (!line.trimmed().isEmpty() && !line.trimmed().startsWith('#') && !line.trimmed().startsWith(';')) {
                            int spaces = 0;
                            while (spaces < line.size() && (line[spaces] == ' ' || line[spaces] == '\t')) {
                                ++spaces;
                            }
                            if (spaces > 0) {
                                indent = line.left(spaces);
                                break;
                            }
                        }
                    }
                    newLines.append(indent + it.key() + " = " + it.value());
                }
            }

            // 新規行をセクション末尾（次のセクションの前）に挿入
            if (!newLines.isEmpty()) {
                int insertPos = range.endLine + 1;
                for (int j = newLines.size() - 1; j >= 0; --j) {
                    outputLines.insert(insertPos, newLines[j]);
                }

                // 挿入による行番号のズレを修正
                int shift = newLines.size();
                for (auto &otherRange : sectionRanges) {
                    if (otherRange.startLine > range.endLine) {
                        otherRange.startLine += shift;
                        otherRange.endLine += shift;
                    }
                }

                // linesToRemoveのインデックスも調整
                QSet<int> adjustedRemove;
                for (int idx : linesToRemove) {
                    if (idx >= insertPos) {
                        adjustedRemove.insert(idx + shift);
                    }
                    else {
                        adjustedRemove.insert(idx);
                    }
                }
                linesToRemove = adjustedRemove;
            }

            processedSections.insert(range.name);
        }
    }

    // 削除対象の行を除去（後ろから処理して行番号のズレを防ぐ）
    QList<int> sortedRemove = linesToRemove.values();
    std::sort(sortedRemove.begin(), sortedRemove.end(), std::greater<int>());
    for (auto &idx : sortedRemove) {
        if (idx >= 0 && idx < outputLines.size()) {
            outputLines.removeAt(idx);
        }
    }

    // SambaModelにある新規セクション（元ファイルに存在しないもの）を追加
    for (auto it = sectionDataMap.constBegin(); it != sectionDataMap.constEnd(); ++it) {
        if (!processedSections.contains(it.key())) {
            QString newSection = generateNewSection(it.key(), it.value());
            if (!outputLines.isEmpty() && !outputLines.last().trimmed().isEmpty()) {
                outputLines.append("");
            }
            outputLines.append(newSection.split('\n'));
        }
    }

    return outputLines.join('\n');
}


QString SambaConfigWriter::generateNewSection(const QString &sectionName, const QVariantMap &sectionData)
{
    QString result;
    result += "[" + sectionName + "]\n";

    auto kvPairs = convertToSmbConfKeyValues(sectionData, sectionName);
    for (auto it = kvPairs.constBegin(); it != kvPairs.constEnd(); ++it) {
        result += "   " + it.key() + " = " + it.value() + "\n";
    }

    return result;
}


int SambaConfigWriter::callWriteSambaFile(const QString &srcFile, const QString &bakFile,
                                           const QString &contents)
{
    QDBusConnection bus = QDBusConnection::systemBus();

    if (!bus.isConnected()) {
        m_strErrMsg = tr("Cannot connect to the D-Bus system bus.");
        return -1;
    }

    QDBusMessage message = QDBusMessage::createMethodCall("org.presire.sambaconfig",
                                                          "/org/presire/sambaconfig",
                                                          "org.presire.sambaconfig.client",
                                                          QLatin1String("WriteSambaFile"));

    QList<QVariant> args;
    args << QVariant::fromValue(srcFile)
         << QVariant::fromValue(bakFile)
         << QVariant::fromValue(contents);
    message.setArguments(args);

    QDBusMessage reply = bus.call(message);

    if (reply.type() == QDBusMessage::ReplyMessage) {
        if (reply.arguments().size() < 2) {
            m_strErrMsg = tr("Invalid D-Bus reply format.");
            return -1;
        }
        if (reply.arguments().at(0).toInt() == -1) {
            m_strErrMsg = reply.arguments().at(1).toString();
            return -1;
        }
        else if (reply.arguments().at(0).toInt() == 1) {
            m_strErrMsg = tr("Authentication was cancelled.");
            return 1;
        }
    }
    else if (reply.type() == QDBusMessage::MethodCallMessage) {
        m_strErrMsg = tr("Message did not receive a reply. (timeout by message bus)");
        return -1;
    }
    else if (reply.type() == QDBusMessage::ErrorMessage) {
        m_strErrMsg = tr("Could not send message to D-Bus.") + "\n" + reply.errorName() + ": " + reply.errorMessage();
        return -1;
    }

    return 0;
}
