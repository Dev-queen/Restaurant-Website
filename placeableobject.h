#ifndef PLACEABLEOBJECT_H
#define PLACEABLEOBJECT_H

#include <QObject>
#include <QPointF>

class PlaceableObject : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged FINAL)
    Q_PROPERTY(int id READ id CONSTANT)
    Q_PROPERTY(QPointF currentLocation READ getCurrentLocation WRITE setCurrentLocation NOTIFY locationChanged FINAL)
public:
    explicit PlaceableObject(QObject *parent = nullptr);
    virtual ~PlaceableObject() = default;
    int id() const;
    QPointF getCurrentLocation() const;
    void setCurrentLocation(QPointF location);

    virtual void placeObject(QPointF location) = 0;
    virtual void moveObject(QPointF location) = 0;
    virtual void rotateObject(QPointF angle) = 0;
    virtual void deleteObject() = 0;
    virtual void objectInformation() const = 0;


    QString name() const;
    void setName(const QString &newName);

signals:
    void locationChanged();
    void objectHasMoved(QPointF newLocation);
    void objectRemoved();
    void nameChanged();
private:
    QString m_name;
    int m_id;
    static int s_nextID;
    QPointF m_currentLocation;

};

#endif // PLACEABLEOBJECT_H
