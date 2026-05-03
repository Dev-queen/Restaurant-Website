#include "NetworkBridge.h"

NetworkBridge::NetworkBridge(QObject *parent) : QObject(parent) {
    m_udpSocket = new QUdpSocket(this);

    // Bind to the specific port the Broker is sending to
    // If testing on one PC, use QHostAddress::LocalHost
    m_udpSocket->bind(QHostAddress::Any, m_listenPort);

    connect(m_udpSocket, &QUdpSocket::readyRead, this, &NetworkBridge::processDatagrams);
}

void NetworkBridge::processDatagrams() {
    while (m_udpSocket->hasPendingDatagrams()) {
        QNetworkDatagram datagram = m_udpSocket->receiveDatagram();
        QJsonDocument doc = QJsonDocument::fromJson(datagram.data());
        QJsonObject res = doc.object();

        // Update internal variables based on the JSON keys in your Python Broker
        m_x = res["x"].toDouble();
        m_y = res["y"].toDouble();
        m_heading = res["heading"].toDouble();
        m_speed = res["surge"].toDouble(); // Surge = forward speed

        // Notify QML that new data has arrived
        emit positionChanged();
    }
}
