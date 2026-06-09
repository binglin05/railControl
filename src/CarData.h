#ifndef CARDATA_H
#define CARDATA_H

#include <QString>
#include <QColor>
#include <QDebug>

/**
 * @brief 车厢数据类（Q_GADGET，可直接暴露给QML的属性）
 */
class CarData
{
    Q_GADGET
    Q_PROPERTY(int carId READ carId CONSTANT)
    Q_PROPERTY(QString carType READ carType CONSTANT)
    Q_PROPERTY(QString carName READ carName CONSTANT)
    Q_PROPERTY(QColor carColor READ carColor CONSTANT)

public:
    CarData() = default;
    CarData(int id, const QString &type, const QString &name, const QColor &color)
        : m_id(id), m_type(type), m_name(name), m_color(color) {}

    int carId() const { return m_id; }
    QString carType() const { return m_type; }
    QString carName() const { return m_name; }
    QColor carColor() const { return m_color; }

    // 用于调试输出
    friend QDebug operator<<(QDebug dbg, const CarData &car)
    {
        QDebugStateSaver saver(dbg);
        dbg.nospace() << "Car(" << car.m_id << ", " << car.m_type << ", " << car.m_name << ")";
        return dbg;
    }

private:
    int m_id = 0;
    QString m_type;
    QString m_name;
    QColor m_color;
};

Q_DECLARE_METATYPE(CarData)

#endif // CARDATA_H
