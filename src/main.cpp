#include <sailfishapp.h>
#include <QQmlContext>
#include <QTranslator>
#include <QLocale>
#include "platform.h"
#include <QGuiApplication>
#include <QQuickView>
#include <QQmlEngine>
#include <QQmlNetworkAccessManagerFactory>
#include <QNetworkAccessManager>
#include <QNetworkDiskCache>
#include <QNetworkCacheMetaData>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QStandardPaths>
#include <QDateTime>
#include <QMutex>
#include <QMutexLocker>
#include <QList>
#include <QTimer>
#include <QDir>
#include <atomic>
#include <memory>

namespace {
QMutex radarMutex;
QList<qint64> radarRequests;
QList<qint64> dwdRequests;
std::atomic<int> cacheNumber(0);

class LimitedReply : public QNetworkReply {
public:
    LimitedReply(const QNetworkRequest &request, QNetworkAccessManager *manager)
        : QNetworkReply(manager) {
        setRequest(request); setUrl(request.url());
        setOperation(QNetworkAccessManager::GetOperation);
        open(QIODevice::ReadOnly | QIODevice::Unbuffered);
        QTimer::singleShot(0, this, [this]() {
            setError(QNetworkReply::TemporaryNetworkFailureError, QStringLiteral("Radar request limit reached; wait a minute."));
            setFinished(true);
            emit error(QNetworkReply::TemporaryNetworkFailureError);
            emit finished();
        });
    }
    void abort() override {}
protected:
    qint64 readData(char *, qint64) override { return -1; }
};

class SkiesNetwork : public QNetworkAccessManager {
public:
    explicit SkiesNetwork(QObject *parent) : QNetworkAccessManager(parent) {
        auto *disk = new QNetworkDiskCache(this);
        const QString dir = QStandardPaths::writableLocation(QStandardPaths::CacheLocation)
                + QStringLiteral("/map-tiles-") + QString::number(cacheNumber++);
        QDir().mkpath(dir);
        disk->setCacheDirectory(dir);
        disk->setMaximumCacheSize(48 * 1024 * 1024);
        setCache(disk);
    }
protected:
    QNetworkReply *createRequest(Operation op, const QNetworkRequest &original, QIODevice *outgoing = nullptr) override {
        QNetworkRequest req(original);
        const QString host = req.url().host().toLower();
        const bool osm = host == QStringLiteral("tile.openstreetmap.org");
        const bool tile = host == QStringLiteral("tilecache.rainviewer.com");
        const bool radar = tile || host == QStringLiteral("api.rainviewer.com");
        const bool dwd = host == QStringLiteral("maps.dwd.de");
        const bool dwdMap = dwd && req.url().query().contains(QStringLiteral("request=GetMap"), Qt::CaseInsensitive);
        if (osm || radar || dwd) {
            req.setRawHeader("User-Agent", "Skies/1.3.0 (Sailfish OS; https://github.com/RevMikeG/harbour-skies)");
        }
        if (osm || tile || dwdMap) {
            const auto meta = cache()->metaData(req.url());
            const bool fresh = meta.isValid() && meta.expirationDate().isValid()
                    && meta.expirationDate() > QDateTime::currentDateTimeUtc();
            if (fresh) req.setAttribute(QNetworkRequest::CacheLoadControlAttribute, QNetworkRequest::PreferCache);
            if (radar && !fresh && !allowRadar()) return new LimitedReply(req, this);
            if (dwd && !fresh && !allowDwd()) return new LimitedReply(req, this);
        } else {
            // Do not add authenticated weather or warning responses to the tile cache.
            req.setAttribute(QNetworkRequest::CacheSaveControlAttribute, false);
            req.setAttribute(QNetworkRequest::CacheLoadControlAttribute, QNetworkRequest::AlwaysNetwork);
            if (radar && !allowRadar()) return new LimitedReply(req, this);
            if (dwd && !allowDwd()) return new LimitedReply(req, this);
        }
        return QNetworkAccessManager::createRequest(op, req, outgoing);
    }
private:
    static bool allowDwd() {
        QMutexLocker guard(&radarMutex);
        const qint64 now = QDateTime::currentMSecsSinceEpoch();
        while (!dwdRequests.isEmpty() && dwdRequests.first() <= now - 60000) dwdRequests.removeFirst();
        if (dwdRequests.size() >= 45) return false;
        dwdRequests.append(now);
        return true;
    }
    static bool allowRadar() {
        QMutexLocker guard(&radarMutex);
        const qint64 now = QDateTime::currentMSecsSinceEpoch();
        while (!radarRequests.isEmpty() && radarRequests.first() <= now - 60000) radarRequests.removeFirst();
        if (radarRequests.size() >= 85) return false;
        radarRequests.append(now);
        return true;
    }
};
class SkiesNetworkFactory : public QQmlNetworkAccessManagerFactory {
public:
    QNetworkAccessManager *create(QObject *parent) override { return new SkiesNetwork(parent); }
};
}

int main(int argc, char *argv[]) {
    std::unique_ptr<QGuiApplication> app(SailfishApp::application(argc, argv));
    QTranslator translator;
    if (QLocale().language() == QLocale::German &&
        translator.load(QStringLiteral("harbour-skies-de"), QStringLiteral("/usr/share/harbour-skies/translations")))
        app->installTranslator(&translator);
    SkiesPlatform platform;
    SkiesNetworkFactory factory;
    std::unique_ptr<QQuickView> view(SailfishApp::createView());
    view->engine()->setNetworkAccessManagerFactory(&factory);
    view->rootContext()->setContextProperty(QStringLiteral("skiesPlatform"), &platform);
    view->setSource(SailfishApp::pathTo("qml/harbour-skies.qml"));
    view->show();
    return app->exec();
}
