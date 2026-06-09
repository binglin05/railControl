#ifndef TRACKMODEL_H
#define TRACKMODEL_H

#include <QAbstractListModel>
#include <QList>
#include "CarData.h"

/**
 * @brief 单条轨道上的车厢列表模型
 */
class TrackModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int trackId READ trackId CONSTANT)
    Q_PROPERTY(int carCount READ carCount NOTIFY carCountChanged)

public:
    enum Roles {
        CarIdRole = Qt::UserRole + 1,
        CarTypeRole,
        CarNameRole,
        CarColorRole,
        CarObjectRole
    };

    explicit TrackModel(int trackId, QObject *parent = nullptr);

    int trackId() const { return m_trackId; }
    int carCount() const { return m_cars.size(); }

    // QAbstractListModel 接口
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    // 轨道操作
    Q_INVOKABLE void addCar(const CarData &car);
    Q_INVOKABLE CarData removeCar(int row);
    Q_INVOKABLE CarData carAt(int row) const;
    Q_INVOKABLE bool isEmpty() const { return m_cars.isEmpty(); }
    Q_INVOKABLE void clear();

    // 获取车厢列表（用于移动操作）
    const QList<CarData> &cars() const { return m_cars; }
    void insertCar(int row, const CarData &car);

signals:
    void carCountChanged(int count);

private:
    int m_trackId;
    QList<CarData> m_cars;
};

#endif // TRACKMODEL_H
