import QtQuick

// OVRIN metallic wordmark for boot splash, LUKS unlock, greetd login, and shutdown.
Item {
  id: logo

  // Retained for caller property compatibility with Splash.qml / greeter.qml.
  property color color

  width: 810
  height: 190

  Image {
    anchors.fill: parent
    source: Qt.resolvedUrl("ovrin-wordmark.png")
    fillMode: Image.PreserveAspectFit
    smooth: true
    mipmap: true
    asynchronous: false
  }
}
