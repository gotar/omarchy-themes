import QtQuick

// The mouse wheel for a Flickable: `step` px a notch, against Qt's own
// QStyleHints.wheelScrollLines x 24 px (72 px by default), which is under half
// a row of the gallery grid and makes the wheel feel dead. Each notch moves on
// from where the last one was heading and eases there; the ends hold, as
// StopAtBounds does. Declare it inside the Flickable: it lays itself over the
// view, takes no clicks and sets no cursor.
//
// A MouseArea, not a WheelHandler: on Wayland, Qt gives every scroll the
// seat's one pointing device, a TouchPad, so a WheelHandler for mice gets
// none, and one for touchpads would also take the touchpad's scrolling,
// which it cannot hand back. Here a touchpad's scroll (it comes in
// ScrollBegin/Update/End phases; a wheel's has none) is passed on to the
// Flickable, which keeps its own pixel scrolling and flick.
MouseArea {
  id: area

  required property Flickable view
  property real step: 150

  // True while a notch is easing the view to its target.
  readonly property bool settling: settle.running

  anchors.fill: parent
  z: 1
  acceptedButtons: Qt.NoButton
  hoverEnabled: false
  cursorShape: undefined

  // A Flickable puts what is declared inside it on its contentItem, which
  // moves with the cells; this belongs over the view itself.
  Component.onCompleted: parent = view

  function lastY() {
    return view.originY + Math.max(0, view.contentHeight - view.height)
  }

  onWheel: function(wheel) {
    var notches = wheel.angleDelta.y / 120
    if (wheel.phase !== Qt.NoScrollPhase || notches === 0 || !view.interactive) {
      wheel.accepted = false
      return
    }
    var from = settle.running ? settle.to : view.contentY
    var to = Math.max(view.originY, Math.min(from - notches * step, lastY()))
    if (to === view.contentY) {
      wheel.accepted = false
      return
    }
    settle.stop()
    settle.to = to
    settle.start()
  }

  NumberAnimation {
    id: settle
    target: area.view
    property: "contentY"
    duration: 300
    easing.type: Easing.OutExpo
    // A view's height for cells not yet made is an estimate: put the view
    // back inside its bounds if the end moved while it scrolled.
    onFinished: area.view.returnToBounds()
  }

  // A drag or a flick takes over from a notch still easing.
  Connections {
    target: area.view
    function onMovementStarted() { settle.stop() }
  }
}
