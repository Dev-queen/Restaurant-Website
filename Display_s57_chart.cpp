#include "Display_s57_chart.h"

#include "EncCell.h"
#include "EncDataset.h"
#include "EncEnvironmentSettings.h"
#include "EncExchangeSet.h"
#include "EncLayer.h"
#include "Envelope.h"
#include "TaskWatcher.h"
#include "LayerListModel.h"
#include "Map.h"
#include "MapQuickView.h"
#include "MapTypes.h"
#include "Viewpoint.h"
#include "AngularUnit.h"
#include "GeodeticDistanceResult.h"
#include "GeometryEngine.h"
#include "GeometryTypes.h"
#include "Graphic.h"
#include "GraphicListModel.h"
#include "GraphicsOverlay.h"
#include "GraphicsOverlayListModel.h"
#include "LinearUnit.h"
#include "Point.h"
#include "PolylineBuilder.h"
#include "SimpleLineSymbol.h"
#include "SimpleMarkerSymbol.h"
#include "SpatialReference.h"
#include "SymbolTypes.h"
#include "IdentifyGraphicsOverlayResult.h"
#include "AttributeListModel.h"

#include <QFuture>
#include <QStandardPaths>
#include <QtMath>

using namespace Esri::ArcGISRuntime;

// ── Constructor ──────────────────────────────────────────────────────────────
Display_s57_chart::Display_s57_chart(QObject *parent)
    : QObject(parent)
    , m_map(new Map(this))
{
    QString appDir = QCoreApplication::applicationDirPath();
    QString resourcePath = QString(PROJECT_SOURCE_DIR) + "/ArcGIS_Maps_SDK_Qt_200.8.1/qt200.8.1/resources/hydrography";
    QString sencdataPath = QString(PROJECT_SOURCE_DIR) + "/senc_cache/";
    EncEnvironmentSettings::setResourcePath(resourcePath);
    EncEnvironmentSettings::setSencDataPath(sencdataPath);
    // EncEnvironmentSettings::setResourcePath("D:/ArcGIS_Maps_SDK_Qt_200.8.1/qt200.8.1/resources/hydrography");
    // EncEnvironmentSettings::setSencDataPath("C:/Users/kyoma/AppData/Local/Temp/senc");
}

Display_s57_chart::~Display_s57_chart() = default;

// ── MapView getter ───────────────────────────────────────────────────────────
MapQuickView* Display_s57_chart::mapView() const
{
    return m_mapView;
}

// ── SetMapView ───────────────────────────────────────────────────────────────
void Display_s57_chart::setMapView(MapQuickView* mapView)
{
    if (!mapView || mapView == m_mapView) return;
    m_mapView = mapView;
    m_mapView->setMap(m_map);

    initiateRuler();

    // Unified click handler
    connect(m_mapView, &MapQuickView::mouseClicked, this,
            [this](QMouseEvent& mouse)
            {
                if (mouse.button() == Qt::RightButton)
                {
                    if (m_selectedWatercraft)
                        emit showContextMenu();
                    return;
                }
                if (m_rulerActive) return;
                if (m_placingWatercraft)
                    updatePlacingShip(mouse.position().x(), mouse.position().y());
                else if (m_replacingWatercraft || m_rotatingWatercraft)
                    confirmPlaceOrRotate(mouse.position().x(), mouse.position().y());
                else
                    trySelectWatercraft(mouse.position().x(), mouse.position().y());
            });

    emit mapViewChanged();

    // Load default chart if it exists
    const QString defaultPath = "D:/ENC_ROOT/CATALOG.031";
    QFileInfo fi(defaultPath);
    if (fi.exists())
        loadEncChart(defaultPath);
}

void Display_s57_chart::loadEncChart(const QString& catalogPath)
{
    if (!m_mapView) return;

    // Remove old layers first
    m_map->operationalLayers()->clear();

    // Delete old exchange set
    if (m_encExchangeSet)
    {
        m_encExchangeSet->deleteLater();
        m_encExchangeSet = nullptr;
    }

    // Clean up path — remove file:/// prefix if coming from QML FileDialog
    QString cleanPath = catalogPath;
    cleanPath.remove("file:///");

    m_encExchangeSet = new EncExchangeSet({cleanPath}, this);

    connect(m_encExchangeSet, &EncExchangeSet::loadStatusChanged, this,
            [this](LoadStatus status)
            {
                if (status == LoadStatus::FailedToLoad)
                {
                    emit encLoadFailed("Failed to load ENC chart.");
                    return;
                }
                if (status != LoadStatus::Loaded) return;

                for (EncDataset* dataset : m_encExchangeSet->datasets())
                {
                    EncCell* cell = new EncCell(dataset, this);
                    EncLayer* encLayer = new EncLayer(cell, this);

                    connect(encLayer, &EncLayer::loadStatusChanged, this,
                            [this, encLayer](LoadStatus layerStatus)
                            {
                                if (layerStatus != LoadStatus::Loaded) return;
                                m_map->operationalLayers()->append(encLayer);
                                m_mapView->setViewpointAsync(Viewpoint(encLayer->fullExtent()));
                                emit encLoadSuccess();
                            });

                    encLayer->load();
                }
            });

    m_encExchangeSet->load();
}

// ── Ruler ────────────────────────────────────────────────────────────────────
void Display_s57_chart::initiateRuler()
{
    m_rulerOverlay = new GraphicsOverlay(this);
    m_mapView->graphicsOverlays()->append(m_rulerOverlay);

    connect(m_mapView, &MapQuickView::mouseClicked, this,
            [this](QMouseEvent& mouse)
            {
                if (!m_rulerActive) return;

                Point clickedPoint = m_mapView->screenToLocation(
                    mouse.position().x(), mouse.position().y());

                if (!m_waitingForSecondPoint)
                {
                    m_rulerOverlay->graphics()->clear();

                    Graphic* dot1 = new Graphic(this);
                    dot1->setGeometry(clickedPoint);
                    dot1->setSymbol(new SimpleMarkerSymbol(
                        SimpleMarkerSymbolStyle::Circle, QColor("red"), 10, this));
                    m_rulerOverlay->graphics()->append(dot1);

                    m_firstPoint = clickedPoint;
                    m_waitingForSecondPoint = true;
                }
                else
                {
                    m_waitingForSecondPoint = false;

                    Graphic* dot2 = new Graphic(this);
                    dot2->setGeometry(clickedPoint);
                    dot2->setSymbol(new SimpleMarkerSymbol(
                        SimpleMarkerSymbolStyle::Circle, QColor("red"), 10, this));
                    m_rulerOverlay->graphics()->append(dot2);

                    PolylineBuilder builder(SpatialReference(4326));
                    builder.addPoint(m_firstPoint.x(), m_firstPoint.y());
                    builder.addPoint(clickedPoint.x(), clickedPoint.y());

                    Graphic* lineGraphic = new Graphic(this);
                    lineGraphic->setGeometry(builder.toGeometry());
                    lineGraphic->setSymbol(new SimpleLineSymbol(
                        SimpleLineSymbolStyle::Dash, QColor("red"), 2, this));
                    m_rulerOverlay->graphics()->append(lineGraphic);

                    GeodeticDistanceResult result = GeometryEngine::distanceGeodetic(
                        m_firstPoint, clickedPoint,
                        LinearUnit(LinearUnitId::Meters),
                        AngularUnit(AngularUnitId::Degrees),
                        GeodeticCurveType::Geodesic);

                    emit rulerMeasured(result.distance(), result.distance() / 1852.0);
                }
            });
}

void Display_s57_chart::activateRuler()
{
    m_rulerActive = true;
    m_waitingForSecondPoint = false;
    m_rulerOverlay->graphics()->clear();
}

void Display_s57_chart::deactivateRuler()
{
    m_rulerActive = false;
    m_waitingForSecondPoint = false;
    m_rulerOverlay->graphics()->clear();
}

// ── Screen to location ────────────────────────────────────────────────────────
QPointF Display_s57_chart::screenToLocation(double x, double y)
{
    if (!m_mapView) return QPointF(0, 0);
    Point p = m_mapView->screenToLocation(x, y);
    return QPointF(p.x(), p.y());
}

// ── Place watercraft ──────────────────────────────────────────────────────────
void Display_s57_chart::startPlacingWatercraft(const QString& shipName,const QColor& color)
{
    if (!m_mapView) return;

    if (m_pendingWatercraft)
    {
        m_pendingWatercraft->deleteObject();
        delete m_pendingWatercraft;
        m_pendingWatercraft = nullptr;
    }

    if (!m_watercraftOverlay)
    {
        m_watercraftOverlay = new GraphicsOverlay(this);
        m_mapView->graphicsOverlays()->append(m_watercraftOverlay);
    }

    m_pendingWatercraft = new Watercraft(m_watercraftOverlay, this);
    m_pendingWatercraft->setName(shipName);
    m_pendingWatercraft->setColor(color);
    m_pendingWatercraft->showPreview(true);
    m_placingWatercraft = true;
    emit placingWatercraftChanged();
}

void Display_s57_chart::cancelPlacing()
{
    if (m_pendingWatercraft)
    {
        m_pendingWatercraft->deleteObject();
        delete m_pendingWatercraft;
        m_pendingWatercraft = nullptr;
    }
    m_placingWatercraft = false;
    emit placingWatercraftChanged();
}

void Display_s57_chart::updatePendingPreview(double screenX, double screenY)
{
    if (!m_pendingWatercraft || !m_placingWatercraft) return;
    QPointF geo = screenToLocation(screenX, screenY);
    m_pendingWatercraft->updatePreview(geo);
}

void Display_s57_chart::updatePlacingShip(double screenX, double screenY)
{
    if (!m_pendingWatercraft) return;
    QPointF geo = screenToLocation(screenX, screenY);
    m_pendingWatercraft->placeObject(geo);
    m_watercrafts.append(m_pendingWatercraft);
    m_pendingWatercraft = nullptr;
    m_placingWatercraft = false;
    emit placingWatercraftChanged();
}

// ── Select watercraft ─────────────────────────────────────────────────────────
void Display_s57_chart::trySelectWatercraft(double screenX, double screenY)
{
    if (!m_watercraftOverlay || !m_mapView) return;

    m_mapView->identifyGraphicsOverlayAsync(
                 m_watercraftOverlay,
                 QPointF(screenX, screenY),
                 10.0,
                 false,
                 1
                 ).then(this, [this](IdentifyGraphicsOverlayResult* result)
              {
                  deselectAllWatercrafts();
                  m_selectedWatercraft = nullptr;
                  emit selectedWatercraftChanged();

                  if (!result) return;
                  const QList<Graphic*>& graphics = result->graphics();
                  if (graphics.isEmpty()) return;

                  Graphic* clicked = graphics.first();
                  int clickedId = clicked->attributes()->attributeValue("id").toInt();

                  for (Watercraft* const wc : std::as_const(m_watercrafts))
                  {
                      if (wc->id() == clickedId)
                      {
                          wc->setWatercraftSelected(true);
                          m_selectedWatercraft = wc;
                          emit selectedWatercraftChanged();
                          qInfo() << "Selected:" << wc->name();
                          break;
                      }
                  }
              });
}



void Display_s57_chart::deselectAllWatercrafts()
{
    for (Watercraft* const wc : std::as_const(m_watercrafts))
        wc->setWatercraftSelected(false);
}

// ── PrimaryShip ──────────────────────────────────────────────────────────────────────
void Display_s57_chart::makeMainShip(QString watercraftName)
{
    for(Watercraft* ship: std::as_const(m_watercrafts)){
        if(ship->name() == watercraftName){
            setPrimaryShip(ship);
            break;
        }
    }
}

Watercraft *Display_s57_chart::primaryShip() const
{
    return m_primaryShip;
}
void Display_s57_chart::setPrimaryShip(Watercraft *newPrimaryShip)
{
    if (m_primaryShip == newPrimaryShip)
        return;
    m_primaryShip = newPrimaryShip;
    emit primaryShipChanged();
}

// ── Move ──────────────────────────────────────────────────────────────────────
void Display_s57_chart::movingWatercraft(double x, double y, double heading)
{
    if (!m_primaryShip) return;

    const double metersPerDegree = 111320.0;
    QPointF current = m_primaryShip->getCurrentLocation();

    // double currentLat = current.y();
    // double currentLon = current.x();
    double cosLat = qCos(qDegreesToRadians(current.y()));

    // double newLat = currentLat + (x / metersPerDegree);
    // double newLon = currentLon + (y / (metersPerDegree * cosLat));

    double newLat = current.y() + (x / metersPerDegree);
    double newLon = current.x() + (y / (metersPerDegree * cosLat));

    // Move position
    m_primaryShip->moveObject(QPointF(newLon, newLat));
    m_primaryShip->rotateObject(QPointF(heading, 0));

    emit primaryShipChanged();
}
// ── Replace ──────────────────────────────────────────────────────────────────────
void Display_s57_chart::startReplacingWatercraft()
{
    if (!m_selectedWatercraft) return;
    m_replacingWatercraft = true;
    m_selectedWatercraft->showPreview(true);
    emit replacingWatercraftChanged();
}

// ── Rotate ────────────────────────────────────────────────────────────────────
void Display_s57_chart::startRotatingWatercraft()
{
    if (!m_selectedWatercraft) return;
    m_rotationAnchor = m_selectedWatercraft->getCurrentLocation();
    m_rotatingWatercraft = true;
    emit rotatingWatercraftChanged();
}

// ── Update move / rotate on mouse move ───────────────────────────────────────
void Display_s57_chart::updateReplacingOrRotating(double screenX, double screenY)
{
    QPointF geo = screenToLocation(screenX, screenY);

    if (m_replacingWatercraft && m_selectedWatercraft)
    {
        m_selectedWatercraft->updatePreview(geo);
    }
    else if (m_rotatingWatercraft && m_selectedWatercraft)
    {
        double dx = geo.x() - m_rotationAnchor.x();
        double dy = geo.y() - m_rotationAnchor.y();

        // Angle from north clockwise (nautical heading)
        double headingRad = qAtan2(dx, dy);
        double headingDeg = qRadiansToDegrees(headingRad);
        if (headingDeg < 0) headingDeg += 360.0;

        m_selectedWatercraft->rotateObject(QPointF(headingDeg, 0));
    }
}

// ── Confirm move / rotate on click ───────────────────────────────────────────
void Display_s57_chart::confirmPlaceOrRotate(double screenX, double screenY)
{
    QPointF geo = screenToLocation(screenX, screenY);

    if (m_replacingWatercraft && m_selectedWatercraft)
    {
        m_selectedWatercraft->placeObject(geo);
        m_selectedWatercraft->showPreview(false);
        m_replacingWatercraft = false;
        emit replacingWatercraftChanged();
    }
    else if (m_rotatingWatercraft && m_selectedWatercraft)
    {
        m_rotatingWatercraft = false;
        emit rotatingWatercraftChanged();
    }
}

// ── Info ──────────────────────────────────────────────────────────────────────
void Display_s57_chart::selectedWatercraftInfo()
{
    if (!m_selectedWatercraft) return;

    m_selectedWatercraft->objectInformation();

    QString info = QString("Name:   %1\nID:     %2\nSpeed:  %3 kn\nCourse: %4°\nLon:    %5\nLat:    %6")
                       .arg(m_selectedWatercraft->name())
                       .arg(m_selectedWatercraft->id())
                       .arg(m_selectedWatercraft->speed(), 0, 'f', 1)
                       .arg(m_selectedWatercraft->course(), 0, 'f', 1)
                       .arg(m_selectedWatercraft->getCurrentLocation().x(), 0, 'f', 6)
                       .arg(m_selectedWatercraft->getCurrentLocation().y(), 0, 'f', 6);

    emit watercraftInfoReady(info);
}

//-----zoomm------------
void Display_s57_chart::zoomIn()
{
    if (!m_mapView) return;
    // Get current scale and zoom in by 50% (smaller scale = closer look)
    double currentScale = m_mapView->mapScale();
    m_mapView->setViewpointScaleAsync(currentScale * 0.5);
}

void Display_s57_chart::zoomOut()
{
    if (!m_mapView) return;
    // Zoom out by doubling the scale
    double currentScale = m_mapView->mapScale();
    m_mapView->setViewpointScaleAsync(currentScale * 2.0);
}
