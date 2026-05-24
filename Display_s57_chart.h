#ifndef DISPLAY_S57_CHART_H
#define DISPLAY_S57_CHART_H

namespace Esri::ArcGISRuntime {
class Map;
class MapQuickView;
} // namespace Esri::ArcGISRuntime

#include <EncExchangeSet.h>
#include <QObject>
#include "GraphicsOverlay.h"
#include "Point.h"
#include "watercraft.h"
#include <QFileInfo>

Q_MOC_INCLUDE("MapQuickView.h")

class Display_s57_chart : public QObject
{
    Q_OBJECT
    Q_PROPERTY(Esri::ArcGISRuntime::MapQuickView* mapView READ mapView WRITE setMapView NOTIFY mapViewChanged)
    Q_PROPERTY(bool placingWatercraft READ placingWatercraft NOTIFY placingWatercraftChanged)
    Q_PROPERTY(bool replacingWatercraft READ replacingWatercraft NOTIFY replacingWatercraftChanged)
    Q_PROPERTY(bool rotatingWatercraft READ rotatingWatercraft NOTIFY rotatingWatercraftChanged)
    Q_PROPERTY(bool hasSelectedWatercraft READ hasSelectedWatercraft NOTIFY selectedWatercraftChanged)
    Q_PROPERTY(Watercraft* selectedWatercraft READ selectedWatercraft NOTIFY selectedWatercraftChanged)
    Q_PROPERTY(Watercraft* primaryShip READ primaryShip WRITE setPrimaryShip NOTIFY primaryShipChanged FINAL)
    Q_PROPERTY(bool centerModeActive READ centerModeActive WRITE setCenterModeActive NOTIFY centerModeActiveChanged)
public:
    explicit Display_s57_chart(QObject *parent = nullptr);
    ~Display_s57_chart() override;
    Q_INVOKABLE void zoomIn();
    Q_INVOKABLE void zoomOut();

    // ── Zoom Area ────────────────────────────────────────────────────────────
    Q_INVOKABLE void activateZoomArea();
    Q_INVOKABLE void deactivateZoomArea();

    // ── zoom box ─────────────────────────────────────────────────────
    Q_INVOKABLE void startZoomBox(double screenX, double screenY);
    Q_INVOKABLE void updateZoomBox(double screenX, double screenY);
    Q_INVOKABLE void finishZoomBox(double screenX, double screenY);
    //──chart centering─────────────────────────────────────────────────────
    Q_INVOKABLE void activateChartCentering();
    Q_INVOKABLE void deactivateChartCentering();
    Q_INVOKABLE void panMapCenter(int dx, int dy);


    // ── Getters ──────────────────────────────────────────────────────────────
    bool placingWatercraft()    const { return m_placingWatercraft; }
    bool replacingWatercraft()     const { return m_replacingWatercraft; }
    bool rotatingWatercraft()   const { return m_rotatingWatercraft; }
    bool hasSelectedWatercraft() const { return m_selectedWatercraft != nullptr; }
    Watercraft* selectedWatercraft() const { return m_selectedWatercraft; }  // ← moved here

    // ── Load charts ──────────────────────────────────────────────────────────────
    Q_INVOKABLE void loadEncChart(const QString& catalogPath);
    // ── Ruler ────────────────────────────────────────────────────────────────
    Q_INVOKABLE void activateRuler();
    Q_INVOKABLE void deactivateRuler();

    // ── Map utils ────────────────────────────────────────────────────────────
    Q_INVOKABLE QPointF screenToLocation(double x, double y);

    // ── Watercraft placement ──────────────────────────────────────────────────
    Q_INVOKABLE void startPlacingWatercraft(const QString& name,const QColor& color);
    Q_INVOKABLE void cancelPlacing();
    Q_INVOKABLE void updatePendingPreview(double screenX, double screenY);
    Q_INVOKABLE void updatePlacingShip(double screenX, double screenY);
    // ── Watercraft selection ──────────────────────────────────────────────────
    Q_INVOKABLE void trySelectWatercraft(double screenX, double screenY);

    // ── Watercraft replace / rotate ──────────────────────────────────────────────
    Q_INVOKABLE void startReplacingWatercraft();
    Q_INVOKABLE void startRotatingWatercraft();
    Q_INVOKABLE void updateReplacingOrRotating(double screenX, double screenY);
    Q_INVOKABLE void confirmPlaceOrRotate(double screenX, double screenY);
    Q_INVOKABLE void selectedWatercraftInfo();

    // ── Watercraft moving ──────────────────────────────────────────────
    Q_INVOKABLE void movingWatercraft(double lat , double lon,double heading);

    // ── Main Watercraft ──────────────────────────────────────────────
    Q_INVOKABLE void makeMainShip(QString watercraftName);
    Watercraft *primaryShip() const;
    void setPrimaryShip(Watercraft *newPrimaryShip);

    bool centerModeActive() const { return m_centerModeActive; }
    void setCenterModeActive(bool active) {
        if (m_centerModeActive == active) return;
        m_centerModeActive = active;
        emit centerModeActiveChanged();
    }

signals:
    void mapViewChanged();
    void rulerMeasured(double meters, double nauticalMiles);
    void placingWatercraftChanged();
    void replacingWatercraftChanged();
    void rotatingWatercraftChanged();
    void selectedWatercraftChanged();
    void watercraftInfoReady(QString info);
    void showContextMenu();
    void encLoadSuccess();
    void encLoadFailed(QString message);
    void primaryShipChanged();
    void centerModeActiveChanged();
private:
    Esri::ArcGISRuntime::MapQuickView* mapView() const;
    void setMapView(Esri::ArcGISRuntime::MapQuickView* mapView);
    void initiateRuler();
    void deselectAllWatercrafts();

    // ── Map ───────────────────────────────────────────────────────────────────
    Esri::ArcGISRuntime::Map*            m_map             = nullptr;
    Esri::ArcGISRuntime::MapQuickView*   m_mapView         = nullptr;
    Esri::ArcGISRuntime::EncExchangeSet* m_encExchangeSet  = nullptr;


    // ── Ruler ─────────────────────────────────────────────────────────────────
    Esri::ArcGISRuntime::GraphicsOverlay* m_rulerOverlay        = nullptr;
    Esri::ArcGISRuntime::Point            m_firstPoint;
    bool m_rulerActive            = false;
    bool m_waitingForSecondPoint  = false;

    // ── Watercraft ────────────────────────────────────────────────────────────
    Esri::ArcGISRuntime::GraphicsOverlay* m_watercraftOverlay  = nullptr;
    QList<Watercraft*>                    m_watercrafts;
    Watercraft*                           m_pendingWatercraft  = nullptr;
    Watercraft*                           m_selectedWatercraft = nullptr;
    QPointF                               m_rotationAnchor;
    Watercraft*                           m_primaryShip = nullptr;  //────── Main ship ──────
    bool m_placingWatercraft   = false;
    bool m_replacingWatercraft    = false;
    bool m_rotatingWatercraft  = false;

    //──zooms area ────────────────────────────────────────────────────────────
    Esri::ArcGISRuntime::GraphicsOverlay* m_zoomOverlay = nullptr;
    Esri::ArcGISRuntime::Graphic* m_zoomGraphic = nullptr;
    Esri::ArcGISRuntime::Point m_zoomStartPoint;
    bool m_zoomAreaActive = false;
    bool m_centerModeActive = false;
};

#endif // DISPLAY_S57_CHART_H
