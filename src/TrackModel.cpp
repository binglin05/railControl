#include "TrackModel.h"

TrackModel::TrackModel(int trackId, QObject *parent)
    : QAbstractListModel(parent), m_trackId(trackId)
{
}

int TrackModel::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent)
    return m_cars.size();
}

QVariant TrackModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_cars.size())
        return {};

    const CarData &car = m_cars.at(index.row());

    switch (role) {
    case CarIdRole:      return car.carId();
    case CarTypeRole:    return car.carType();
    case CarNameRole:    return car.carName();
    case CarColorRole:   return car.carColor();
    case CarObjectRole:  return QVariant::fromValue(car);
    case Qt::DisplayRole:return QString("【%1】%2").arg(car.carType(), car.carName());
    default:             return {};
    }
}

QHash<int, QByteArray> TrackModel::roleNames() const
{
    return {
        { CarIdRole,    "carId" },
        { CarTypeRole,  "carType" },
        { CarNameRole,  "carName" },
        { CarColorRole, "carColor" },
        { CarObjectRole,"carObject" }
    };
}

void TrackModel::addCar(const CarData &car)
{
    beginInsertRows(QModelIndex(), m_cars.size(), m_cars.size());
    m_cars.append(car);
    endInsertRows();
    emit carCountChanged(m_cars.size());
}

CarData TrackModel::removeCar(int row)
{
    if (row < 0 || row >= m_cars.size())
        return {};

    beginRemoveRows(QModelIndex(), row, row);
    CarData car = m_cars.takeAt(row);
    endRemoveRows();
    emit carCountChanged(m_cars.size());
    return car;
}

CarData TrackModel::carAt(int row) const
{
    if (row < 0 || row >= m_cars.size())
        return {};
    return m_cars.at(row);
}

void TrackModel::clear()
{
    beginResetModel();
    m_cars.clear();
    endResetModel();
    emit carCountChanged(0);
}

void TrackModel::insertCar(int row, const CarData &car)
{
    if (row < 0 || row > m_cars.size())
        row = m_cars.size();

    beginInsertRows(QModelIndex(), row, row);
    m_cars.insert(row, car);
    endInsertRows();
    emit carCountChanged(m_cars.size());
}
