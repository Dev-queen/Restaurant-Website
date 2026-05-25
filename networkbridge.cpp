#include "networkBridge.h"
#include <QDebug>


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

void NetworkBridge::sendSessionCommand(int state) {
    // 1. Create the JSON message
    QJsonObject obj;
    obj["command"] = "session_control"; // Helps the broker know what this is
    obj["state"] = state;               // 1 for Start, 0 for Pause

    QJsonDocument doc(obj);
    QByteArray data = doc.toJson(QJsonDocument::Compact);

    // 2. Send it via UDP
    // Replace "127.0.0.1" with the Broker's IP if it's on a different PC
    // Replace 9001 with the port your Broker listens to for COMMANDS
    m_udpSocket->writeDatagram(data, QHostAddress::LocalHost, 9001);

    qDebug() << "Sent session command:" << state << "to Broker on port 9001";
}
