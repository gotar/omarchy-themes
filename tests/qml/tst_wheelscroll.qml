import QtQuick
import QtTest
import "../.."

// A mouse wheel notch scrolls a view WheelScroll's `step` px, against the
// 72 px of Qt's own Flickable wheel handling.
// Run: /usr/lib/qt6/bin/qmltestrunner -input tests/qml
Item {
  width: 300
  height: 300

  component Cells: GridView {
    width: 150
    height: 300
    boundsBehavior: Flickable.StopAtBounds
    cellWidth: 50
    cellHeight: 40
    model: 600
    property int clicked: -1
    delegate: Rectangle {
      id: cell
      required property int index
      width: 50
      height: 40
      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: cell.GridView.view.clicked = cell.index
      }
    }
  }

  Cells { id: plain }
  Cells {
    id: stepped
    x: 150
    WheelScroll { view: stepped; step: 150 }
  }

  TestCase {
    name: "WheelScroll"
    when: windowShown

    function notch(view) {
      view.contentY = 0
      mouseWheel(view, 75, 150, 0, -120)
      tryVerify(function() { return !view.moving && view.contentY > 0 }, 3000)
      wait(400)
      return view.contentY
    }

    function test_stepPerNotch() {
      fuzzyCompare(notch(plain), 72, 2)
      fuzzyCompare(notch(stepped), 150, 2)
    }

    function test_clicksReachTheCells() {
      stepped.contentY = 0
      mouseClick(stepped, 75, 50)
      compare(stepped.clicked, 4)
    }

    function test_stopsAtEnds() {
      stepped.contentY = 0
      mouseWheel(stepped, 75, 150, 0, 120)
      wait(400)
      compare(stepped.contentY, 0)
      stepped.positionViewAtEnd()
      var end = stepped.contentY
      mouseWheel(stepped, 75, 150, 0, -120 * 5)
      wait(400)
      compare(stepped.contentY, end)
    }
  }
}
