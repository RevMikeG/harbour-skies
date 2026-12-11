#ifndef SKIES_MAPIMAGES_H
#define SKIES_MAPIMAGES_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QTimer>
#include <QUrl>
#include <QFile>
#include <QDir>
#include <QTemporaryDir>
#include <QStandardPaths>
#include <QRegularExpression>
#include <QCryptographicHash>
#include <QImageReader>
#include <QBuffer>
#include <QHash>
#include <QDateTime>
#include <QSettings>
#include <QFileInfo>

class SkiesMapImages : public QObject {
    Q_OBJECT
public:
    explicit SkiesMapImages(QObject *parent = nullptr)
        : QObject(parent), cache(cacheTemplate()) {
        timer.setSingleShot(true);
        connect(&timer, &QTimer::timeout, this, [this]() {
            fail(QStringLiteral("timeout"), 0);
        });
    }

    Q_INVOKABLE void cancel() {
        timer.stop();
        if (reply) {
            auto *old = reply;
            reply = nullptr;
            old->abort();
            old->deleteLater();
        }
        bytes.clear();
    }

    Q_INVOKABLE void orders(const QString &key, int token) {
        begin(key, token, false, QStringLiteral("/orders"), QString());
    }

    Q_INVOKABLE void catalogue(const QString &key, const QString &order, int token) {
        if (!safeId(order)) { cancel(); emit failed(token, "identifier", 0); return; }
        begin(key, token, false, QStringLiteral("/orders/") + order + QStringLiteral("/latest"), QString());
    }

    Q_INVOKABLE void frame(const QString &key, const QString &order, const QString &file, int token) {
        if (!safeId(order) || !safeId(file)) { cancel(); emit failed(token, "identifier", 0); return; }
        const QString path = QStringLiteral("/orders/") + order + QStringLiteral("/latest/") + file + QStringLiteral("/data?includeLand=true");
        begin(key, token, true, path, order + QStringLiteral("/") + file);
    }

signals:
    void metadataReady(int token, const QString &json);
    void imageReady(int token, const QUrl &url);
    void failed(int token, const QString &reason, int status);

private:
    QNetworkAccessManager network;
    QNetworkReply *reply = nullptr;
    QTimer timer;
    QByteArray bytes;
    QTemporaryDir cache;
    QHash<QString, QString> files;
    QByteArray keyDigest;
    int activeToken = 0;
    int redirects = 0;
    bool image = false;
    QString cacheId;
    static const int maxBytes = 8 * 1024 * 1024;

    static QString cacheTemplate() {
        const QString dir = QStandardPaths::writableLocation(QStandardPaths::CacheLocation);
        QDir().mkpath(dir);
        return QDir(dir).filePath("metoffice-maps-XXXXXX");
    }
    static bool safeId(const QString &s) {
        static const QRegularExpression re(QStringLiteral("^[A-Za-z0-9_.-]{1,180}$"));
        return s != "." && s != ".." && re.match(s).hasMatch();
    }

    void begin(const QString &key, int token, bool isImage, const QString &path, const QString &id) {
        cancel();
        activeToken = token;
        image = isImage;
        redirects = 0;
        cacheId = id;
        if (key.trimmed().isEmpty()) { emit failed(token, "key", 0); return; }
        const QByteArray digest = QCryptographicHash::hash(key.toUtf8(), QCryptographicHash::Sha256);
        if (digest != keyDigest) {
            for (const auto &name : files) QFile::remove(name);
            files.clear();
            keyDigest = digest;
        }
        if (image && files.contains(id) && QFileInfo::exists(files.value(id))) {
            emit imageReady(token, QUrl::fromLocalFile(files.value(id)));
            return;
        }
        if (image && !reserveDownload()) { emit failed(token, "quota", 0); return; }
        start(QUrl(QStringLiteral("https://data.hub.api.metoffice.gov.uk/map-images/1.0.0") + path), key.toUtf8());
    }

    // Conservative per-installation guard, persisted across restarts.
    // Provider quotas are shared with any other clients using the same account.
    bool reserveDownload() {
        const QString dir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
        if (!QDir().mkpath(dir)) return false;
        QSettings settings(QDir(dir).filePath("map-image-quota.ini"), QSettings::IniFormat);
        const QString day = QDateTime::currentDateTimeUtc().date().toString(Qt::ISODate);
        int count = settings.value("day").toString() == day ? settings.value("count", 0).toInt() : 0;
        if (count >= 900) return false;
        settings.setValue("day", day);
        settings.setValue("count", count + 1);
        settings.sync();
        return settings.status() == QSettings::NoError;
    }

    void start(const QUrl &url, const QByteArray &key) {
        if (!url.isValid() || url.scheme() != "https" || url.host().isEmpty() ||
            !url.userInfo().isEmpty()) { fail("redirect", 0); return; }
        QNetworkRequest request(url);
        request.setRawHeader("Accept", image ? "image/png" : "application/json");
        request.setRawHeader("User-Agent", "Skies/1.2.0 (Sailfish OS; https://github.com/RevMikeG/harbour-skies)");
        if (!key.isEmpty() && url.host() == "data.hub.api.metoffice.gov.uk")
            request.setRawHeader("apikey", key);
        request.setAttribute(QNetworkRequest::FollowRedirectsAttribute, false);
        request.setAttribute(QNetworkRequest::CacheSaveControlAttribute, false);
        bytes.clear();
        auto *r = network.get(request);
        reply = r;
        connect(r, &QNetworkReply::readyRead, this, [this,r]() {
            if (reply != r) return;
            bytes.append(r->readAll());
            if (bytes.size() > maxBytes) fail("size", 0);
        });
        connect(r, &QNetworkReply::finished, this, [this,r]() {
            if (reply != r) return;
            timer.stop();
            bytes.append(r->readAll());
            const int status = r->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
            const QUrl target = r->attribute(QNetworkRequest::RedirectionTargetAttribute).toUrl();
            const QUrl origin = r->url();
            const bool ok = r->error() == QNetworkReply::NoError;
            reply = nullptr;
            r->deleteLater();
            if (image && status >= 300 && status < 400 && !target.isEmpty() && redirects < 3) {
                ++redirects;
                // Never forward the API key to a redirected image URL.
                start(origin.resolved(target), QByteArray());
                return;
            }
            if (status != 200 || !ok) { fail("http", status); return; }
            if (bytes.size() > maxBytes) { fail("size", 0); return; }
            if (!image) {
                const QString json = QString::fromUtf8(bytes);
                bytes.clear();
                emit metadataReady(activeToken, json);
                return;
            }
            saveImage();
        });
        timer.start(30000);
    }

    void saveImage() {
        QBuffer buffer(&bytes);
        buffer.open(QIODevice::ReadOnly);
        QImageReader reader(&buffer, "png");
        const QSize size = reader.size();
        if (!bytes.startsWith(QByteArray::fromHex("89504e470d0a1a0a")) ||
            !size.isValid() || size.width() > 4096 || size.height() > 4096 || reader.read().isNull()) {
            fail("image", 0); return;
        }
        if (!cache.isValid()) { fail("cache", 0); return; }
        // Keep at most 100 MiB of images and never cache API credentials or signed URLs.
        qint64 total = 0;
        for (const auto &name : files) total += QFileInfo(name).size();
        while (!files.isEmpty() && (total + bytes.size() > 100 * 1024 * 1024 || files.size() >= 120)) {
            auto it = files.begin();
            total -= QFileInfo(it.value()).size();
            QFile::remove(it.value());
            files.erase(it);
        }
        const QString filename = QDir(cache.path()).filePath(QString::fromLatin1(QCryptographicHash::hash(cacheId.toUtf8(), QCryptographicHash::Sha256).toHex()) + ".png");
        QFile file(filename);
        if (!file.open(QIODevice::WriteOnly) || file.write(bytes) != bytes.size()) {
            file.close(); QFile::remove(filename); fail("cache", 0); return;
        }
        file.close();
        files.insert(cacheId, filename);
        bytes.clear();
        emit imageReady(activeToken, QUrl::fromLocalFile(filename));
    }

    void fail(const QString &reason, int status) {
        const int token = activeToken;
        cancel();
        emit failed(token, reason, status);
    }
};
#endif
