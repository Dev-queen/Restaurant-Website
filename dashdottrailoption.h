#ifndef DASHDOTTRAILOPTION_H
#define DASHDOTTRAILOPTION_H

#include <QObject>
#include "TrailOptions.h"
#include "Graphic.h"
#include <QList>
class DashDotTrailOption : public QObject,public TrailOptions
{
    Q_OBJECT
public:
    explicit DashDotTrailOption(int maxPoints = 120)
        : m_maxPoints(maxPoints) {}

    void initialize(Esri::ArcGISRuntime::GraphicsOverlay* overlay) override;
    void addPoint(QPointF center, float headingDeg) override;
    void clear() override;

private:
    Esri::ArcGISRuntime::GraphicsOverlay* m_overlay     = nullptr;
    Esri::ArcGISRuntime::Graphic*         m_lineGraphic = nullptr;
    QList<QPointF>                        m_points;
    QList<Esri::ArcGISRuntime::Graphic*> m_dots;
    int m_maxPoints = 120;
};

#endif // DASHDOTTRAILOPTION_H
