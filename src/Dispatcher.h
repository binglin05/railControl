#ifndef DISPATCHER_H
#define DISPATCHER_H

#include <QObject>
#include <QList>
#include <QQmlEngine>
#include "TrackModel.h"

/**
 * @brief 全局调度管理器
 *
 * 管理所有轨道、生成新车厢、执行调度操作。
 * 作为单例类型注册到QML引擎。
 */
class Dispatcher : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int trackCount READ trackCount CONSTANT)
    Q_PROPERTY(int nextCarId READ nextCarId NOTIFY nextCarIdChanged)
    Q_PROPERTY(QStringList carTypes READ carTypes CONSTANT)
    Q_PROPERTY(QStringList carNames READ carNames CONSTANT)

public:
    explicit Dispatcher(QObject *parent = nullptr);
    ~Dispatcher() override;

    /// 轨道数量（固定4条）
    int trackCount() const { return m_tracks.size(); }
    int nextCarId() const { return m_nextCarId; }

    /// 可用的车厢类型列表
    QStringList carTypes() const { return {"客运", "货运", "油罐", "特种", "冷藏", "集装箱"}; }

    /// 可用的车厢名称
    QStringList carNames() const { return {"CR400AF", "CRH380A", "DF4B", "HXD3D", "SS9G",
                                           "C70", "P70", "NX70A", "G70K", "GN70",
                                           "B10", "X70", "JSQ6", "T11", "SQ6"}; }

    /// 获取指定轨道的模型（QML可直接绑定的QObject*）
    Q_INVOKABLE TrackModel *trackModel(int trackIndex);

    /// 添加新车厢到指定轨道末尾
    Q_INVOKABLE bool addCarToTrack(int trackIndex, const QString &carType, const QString &carName);

    /// 从指定轨道移除车厢
    Q_INVOKABLE bool removeCarFromTrack(int trackIndex, int carRow);

    /// 将车厢从源轨道移动到目标轨道
    Q_INVOKABLE bool moveCar(int fromTrackIndex, int carRow, int toTrackIndex);

    /// 清空指定轨道
    Q_INVOKABLE void clearTrack(int trackIndex);

    /// 清空所有轨道
    Q_INVOKABLE void clearAll();

    /// 初始化一些示例车厢（方便演示）
    Q_INVOKABLE void loadSampleData();

    /// 获取车厢的颜色（根据类型）
    static QColor colorForType(const QString &type);

signals:
    void nextCarIdChanged(int id);
    void carAdded(int trackIndex, const QString &carInfo);
    void carRemoved(int trackIndex, const QString &carInfo);
    void carMoved(int fromTrack, int toTrack, const QString &carInfo);

private:
    int generateId();

    QList<TrackModel *> m_tracks;
    int m_nextCarId = 1;
};

#endif // DISPATCHER_H
