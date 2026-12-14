#ifndef SKIES_PLATFORM_H
#define SKIES_PLATFORM_H
#include <QObject>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSaveFile>
#include <QStandardPaths>
#include <QUuid>
#include <QRegularExpression>
#include <Secrets/deletesecretrequest.h>
#include <QDateTime>
#include <QTimeZone>
#include <Secrets/secretmanager.h>
#include <Secrets/storesecretrequest.h>
#include <Secrets/storedsecretrequest.h>

class SkiesPlatform : public QObject {
    Q_OBJECT
public:
    explicit SkiesPlatform(QObject *parent = nullptr) : QObject(parent) {}
    Q_INVOKABLE bool validZone(const QString &zone) const {
        return QTimeZone(zone.toUtf8()).isValid();
    }
    Q_INVOKABLE QString localIso(double ms, const QString &zone) const {
        QTimeZone tz(zone.toUtf8());
        if (!tz.isValid()) tz = QTimeZone::utc();
        return QDateTime::fromMSecsSinceEpoch(static_cast<qint64>(ms), Qt::UTC)
            .toTimeZone(tz).toString(QStringLiteral("yyyy-MM-dd'T'HH:mm"));
    }
    Q_INVOKABLE void storeKey(const QString &slot, const QString &value) {
        using namespace Sailfish::Secrets;
        if (!validSlot(slot)) return;
        const QString name = activeName(slot);
        if (name.isEmpty()) { emit keyStored(slot, false); return; }
        // Standalone secrets cannot be overwritten. Read existing data first.
        auto *request = new StoredSecretRequest(this);
        request->setManager(&manager);
        request->setIdentifier(identifier(name));
        request->setUserInteractionMode(SecretManager::SystemInteraction);
        connect(request, &StoredSecretRequest::statusChanged, this, [this,request,slot,name,value]() {
            if (request->status() != Request::Finished) return;
            const auto result = request->result();
            if (result.code() == Result::Succeeded) {
                if (request->secret().data() == value.toUtf8())
                    emit keyStored(slot, true);
                else
                    writeKey(slot, name, nameFor(slot) + QStringLiteral(".") +
                             QUuid::createUuid().toString().mid(1,36), value);
            } else if (result.errorCode() == Result::InvalidSecretError) {
                writeKey(slot, QString(), name, value);
            } else {
                qWarning() << "Skies Secrets pre-store read failed" << slot
                           << "errorCode" << static_cast<int>(result.errorCode());
                emit keyStored(slot, false);
            }
            request->deleteLater();
        });
        request->startRequest();
    }
    Q_INVOKABLE void readKey(const QString &slot, bool interactive) {
        using namespace Sailfish::Secrets;
        if (!validSlot(slot)) return;
        const QString name = activeName(slot);
        if (name.isEmpty()) { emit keyRead(slot, false, QString()); return; }
        auto *request = new StoredSecretRequest(this);
        request->setManager(&manager);
        request->setIdentifier(identifier(name));
        request->setUserInteractionMode(interactive ? SecretManager::SystemInteraction : SecretManager::PreventInteraction);
        connect(request, &StoredSecretRequest::statusChanged, this, [this,request,slot]() {
            if (request->status() != Request::Finished) return;
            const bool ok = request->result().code() == Result::Succeeded;
            if (!ok) qWarning() << "Skies Secrets read failed" << slot
                                << "errorCode" << static_cast<int>(request->result().errorCode());
            emit keyRead(slot, ok, ok ? QString::fromUtf8(request->secret().data()) : QString());
            request->deleteLater();
        });
        request->startRequest();
    }
signals:
    void keyStored(const QString &slot, bool ok);
    void keyRead(const QString &slot, bool ok, const QString &value);
private:
    Sailfish::Secrets::SecretManager manager;
    static bool validSlot(const QString &slot) {
        return slot == QStringLiteral("forecast") || slot == QStringLiteral("warnings");
    }
    static QString nameFor(const QString &slot) {
        return QStringLiteral("uk.mike-green.harbour-skies.") + slot;
    }
    static QString pointerPath(const QString &slot) {
        return QDir(QStandardPaths::writableLocation(QStandardPaths::AppDataLocation))
            .filePath(QStringLiteral("secret-") + slot + QStringLiteral(".ref"));
    }
    static QString activeName(const QString &slot) {
        const QString base = nameFor(slot);
        QFile file(pointerPath(slot));
        if (!file.exists()) return base; // Existing installations use the original name.
        if (!file.open(QIODevice::ReadOnly)) {
            qWarning() << "Skies Secrets cannot read credential reference" << slot;
            return QString();
        }
        const QString name = QString::fromUtf8(file.read(256)).trimmed();
        const QRegularExpression suffix(QStringLiteral("^[0-9a-fA-F-]{36}$"));
        if (name == base || (name.startsWith(base + QStringLiteral(".")) &&
            suffix.match(name.mid(base.size()+1)).hasMatch())) return name;
        qWarning() << "Skies Secrets invalid credential reference" << slot;
        return QString();
    }
    static bool saveReference(const QString &slot, const QString &name) {
        const QString path = pointerPath(slot);
        if (!QDir().mkpath(QFileInfo(path).absolutePath())) return false;
        QSaveFile file(path);
        if (!file.open(QIODevice::WriteOnly)) return false;
        const QByteArray data = name.toUtf8();
        return file.write(data) == data.size() && file.commit();
    }
    static Sailfish::Secrets::Secret::Identifier identifier(const QString &name) {
        return Sailfish::Secrets::Secret::Identifier(
            name, QString(), Sailfish::Secrets::SecretManager::DefaultStoragePluginName);
    }
    void writeKey(const QString &slot, const QString &oldName,
                  const QString &newName, const QString &value) {
        using namespace Sailfish::Secrets;
        auto *request = new StoreSecretRequest(this);
        Secret secret(identifier(newName));
        secret.setType(Secret::TypeBlob);
        secret.setData(value.toUtf8());
        request->setManager(&manager);
        request->setSecretStorageType(StoreSecretRequest::StandaloneDeviceLockSecret);
        request->setDeviceLockUnlockSemantic(SecretManager::DeviceLockKeepUnlocked);
        request->setAccessControlMode(SecretManager::OwnerOnlyMode);
        request->setEncryptionPluginName(SecretManager::DefaultEncryptionPluginName);
        request->setUserInteractionMode(SecretManager::SystemInteraction);
        request->setSecret(secret);
        connect(request, &StoreSecretRequest::statusChanged, this, [this,request,slot,oldName,newName]() {
            if (request->status() != Request::Finished) return;
            bool ok = request->result().code() == Result::Succeeded;
            if (!ok) {
                qWarning() << "Skies Secrets store failed" << slot
                           << "errorCode" << static_cast<int>(request->result().errorCode());
            } else if (!oldName.isEmpty()) {
                // Commit the non-secret reference atomically before retiring the old key.
                ok = saveReference(slot, newName);
                if (ok) retireKey(slot, oldName);
                else {
                    qWarning() << "Skies Secrets cannot save credential reference" << slot;
                    retireKey(slot, newName); // The previous reference is still active.
                }
            }
            emit keyStored(slot, ok);
            request->deleteLater();
        });
        request->startRequest();
    }
    void retireKey(const QString &slot, const QString &name) {
        using namespace Sailfish::Secrets;
        auto *request = new DeleteSecretRequest(this);
        request->setManager(&manager);
        request->setIdentifier(identifier(name));
        request->setUserInteractionMode(SecretManager::PreventInteraction);
        connect(request, &DeleteSecretRequest::statusChanged, this, [request,slot]() {
            if (request->status() != Request::Finished) return;
            if (request->result().code() != Result::Succeeded)
                qWarning() << "Skies Secrets retirement failed" << slot
                           << "errorCode" << static_cast<int>(request->result().errorCode());
            request->deleteLater();
        });
        request->startRequest();
    }
};
#endif
