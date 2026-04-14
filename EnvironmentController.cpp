#include "EnvironmentController.h"

EnvironmentController::EnvironmentController(QObject *parent)
    : QObject(parent)
{
}

void EnvironmentController::publishEnvironment(const QJsonObject& envData)
{
    // Wrap the data in a standardized message envelope
    QJsonObject payload;
    payload["event"] = "update_environment";
    payload["timestamp"] = QDateTime::currentMSecsSinceEpoch();
    payload["data"] = envData;

    // Convert to a JSON string
    QJsonDocument doc(payload);
    QByteArray jsonBytes = doc.toJson(QJsonDocument::Compact); // Use QJsonDocument::Indented for debugging

    qDebug().noquote() << "Sending to Message Broker:\n" << doc.toJson(QJsonDocument::Indented);

    // TODO: Connect your actual message broker here (MQTT, ZeroMQ, WebSockets, etc.)
    // example: m_mqttClient->publish(QString("simulator/instructor/environment"), jsonBytes);
}
