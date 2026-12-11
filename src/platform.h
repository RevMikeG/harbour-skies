#ifndef SKIES_PLATFORM_H
#define SKIES_PLATFORM_H
#include <QObject>
#include <QDebug>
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
        auto *request = new StoreSecretRequest(this);
        Secret secret(identifier(slot));
        secret.setType(Secret::TypeBlob);
        secret.setData(value.toUtf8());
        request->setManager(&manager);
        request->setSecretStorageType(StoreSecretRequest::StandaloneDeviceLockSecret);
        request->setDeviceLockUnlockSemantic(SecretManager::DeviceLockKeepUnlocked);
        request->setAccessControlMode(SecretManager::OwnerOnlyMode);
        request->setEncryptionPluginName(SecretManager::DefaultEncryptionPluginName);
        request->setUserInteractionMode(SecretManager::SystemInteraction);
        request->setSecret(secret);
        connect(request, &StoreSecretRequest::statusChanged, this, [this,request,slot]() {
            if (request->status() != Request::Finished) return;
            const bool ok = request->result().code() == Result::Succeeded;
            if (!ok) qWarning() << "Skies Secrets store failed" << slot
                                << "errorCode" << static_cast<int>(request->result().errorCode());
            emit keyStored(slot, ok);
            request->deleteLater();
        });
        request->startRequest();
    }
    Q_INVOKABLE void readKey(const QString &slot) {
        using namespace Sailfish::Secrets;
        if (!validSlot(slot)) return;
        auto *request = new StoredSecretRequest(this);
        request->setManager(&manager);
        request->setIdentifier(identifier(slot));
        request->setUserInteractionMode(SecretManager::SystemInteraction);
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
    static Sailfish::Secrets::Secret::Identifier identifier(const QString &slot) {
        return Sailfish::Secrets::Secret::Identifier(
            QStringLiteral("uk.mike-green.harbour-skies.") + slot, QString(),
            Sailfish::Secrets::SecretManager::DefaultStoragePluginName);
    }
};
#endif
