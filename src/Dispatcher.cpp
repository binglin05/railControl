#include "Dispatcher.h"
#include <QRandomGenerator>
#include <QDebug>

Dispatcher::Dispatcher(QObject *parent)
    : QObject(parent)
{
    // 创建4条轨道
    for (int i = 0; i < 4; ++i) {
        auto *track = new TrackModel(i, this);
        m_tracks.append(track);
    }
}

Dispatcher::~Dispatcher() = default;

int Dispatcher::generateId()
{
    return m_nextCarId++;
}

TrackModel *Dispatcher::trackModel(int trackIndex)
{
    if (trackIndex < 0 || trackIndex >= m_tracks.size())
        return nullptr;
    return m_tracks.at(trackIndex);
}

QColor Dispatcher::colorForType(const QString &type)
{
    static const QHash<QString, QColor> colorMap = {
        {"客运", QColor("#2196F3")},  // 蓝色
        {"货运", QColor("#4CAF50")},  // 绿色
        {"油罐", QColor("#FF9800")},  // 橙色
        {"特种", QColor("#F44336")},  // 红色
        {"冷藏", QColor("#00BCD4")},  // 青色
        {"集装箱", QColor("#9C27B0")} // 紫色
    };
    return colorMap.value(type, QColor("#607D8B"));
}

bool Dispatcher::addCarToTrack(int trackIndex, const QString &carType, const QString &carName)
{
    if (trackIndex < 0 || trackIndex >= m_tracks.size())
        return false;
    if (carType.isEmpty() || carName.isEmpty())
        return false;

    int id = generateId();
    CarData car(id, carType, carName, colorForType(carType));
    m_tracks[trackIndex]->addCar(car);

    emit nextCarIdChanged(m_nextCarId);
    emit carAdded(trackIndex, QString("[#%1] %2-%3").arg(id).arg(carType, carName));
    return true;
}

bool Dispatcher::removeCarFromTrack(int trackIndex, int carRow)
{
    if (trackIndex < 0 || trackIndex >= m_tracks.size())
        return false;

    TrackModel *track = m_tracks[trackIndex];
    if (carRow < 0 || carRow >= track->carCount())
        return false;

    CarData car = track->removeCar(carRow);
    emit carRemoved(trackIndex, QString("[#%1] %2-%3").arg(car.carId()).arg(car.carType(), car.carName()));
    return true;
}

bool Dispatcher::moveCar(int fromTrackIndex, int carRow, int toTrackIndex)
{
    if (fromTrackIndex < 0 || fromTrackIndex >= m_tracks.size())
        return false;
    if (toTrackIndex < 0 || toTrackIndex >= m_tracks.size())
        return false;
    if (fromTrackIndex == toTrackIndex)
        return false;

    TrackModel *fromTrack = m_tracks[fromTrackIndex];
    if (carRow < 0 || carRow >= fromTrack->carCount())
        return false;

    // 从源轨道移除
    CarData car = fromTrack->removeCar(carRow);

    // 添加到目标轨道末尾
    m_tracks[toTrackIndex]->addCar(car);

    emit carMoved(fromTrackIndex, toTrackIndex,
                  QString("[#%1] %2-%3").arg(car.carId()).arg(car.carType(), car.carName()));
    return true;
}

void Dispatcher::clearTrack(int trackIndex)
{
    if (trackIndex < 0 || trackIndex >= m_tracks.size())
        return;
    m_tracks[trackIndex]->clear();
}

void Dispatcher::clearAll()
{
    for (auto *track : m_tracks)
        track->clear();
}

void Dispatcher::loadSampleData()
{
    // 为每条轨道加载一些示例车厢
    struct SampleCar {
        QString type;
        QString name;
    };

    QList<QList<SampleCar>> samples = {
        { {"客运", "CR400AF"}, {"货运", "C70"}, {"客运", "CRH380A"}, {"冷藏", "B10"} },
        { {"货运", "P70"}, {"油罐", "G70K"}, {"集装箱", "X70"}, {"货运", "NX70A"} },
        { {"特种", "JSQ6"}, {"客运", "SS9G"}, {"油罐", "GN70"}, {"货运", "P70"} },
        { {"集装箱", "X70"}, {"冷藏", "B10"}, {"客运", "CRH380A"}, {"特种", "T11"}, {"货运", "C70"} }
    };

    for (int t = 0; t < qMin(samples.size(), m_tracks.size()); ++t) {
        for (const auto &s : samples[t]) {
            int id = generateId();
            CarData car(id, s.type, s.name, colorForType(s.type));
            m_tracks[t]->addCar(car);
        }
    }

    emit nextCarIdChanged(m_nextCarId);
    qDebug() << "Loaded sample data:" << (m_nextCarId - 1) << "cars total";
}
