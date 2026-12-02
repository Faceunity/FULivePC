import QtQuick 2.5
import QtTest 1.1
import "../../FuLivePCQT/qml/content" as Actual

Item {
    width: 420
    height: 320
    Actual.ListViewSide {
        id: sliderRow
        t_Text: "Face"
    }
    Actual.ListViewSide {
        id: typeRow
        y: 90
        t_Text: "Type Natural|Long|Round|Oval"
        b_IndexedButtons: true
    }
    Actual.ListViewSide {
        id: slimRow
        y: 185
        t_Text: "Slim"
        b_FaceSlim: true
        onFaceSlimTypeSelected: i_FaceSlimType = type
    }
    SignalSpy { id: sliderSpy; target: sliderRow; signalName: "iValueChanged" }
    SignalSpy { id: typeSpy; target: typeRow; signalName: "iValueChanged" }
    SignalSpy { id: slimStrengthSpy; target: slimRow; signalName: "iValueChanged" }
    SignalSpy { id: slimTypeSpy; target: slimRow; signalName: "faceSlimTypeSelected" }
    TestCase {
        name: "FaceControlsQt59"
        when: windowShown
        function findSlider(item) {
            if (typeof item.maximumValue === "number" && typeof item.minimumValue === "number") return item
            for (var i = 0; i < item.children.length; ++i) {
                var found = findSlider(item.children[i])
                if (found) return found
            }
            return null
        }
        function test_programmaticStrengthRefreshDoesNotWriteBack() {
            var slider = findSlider(sliderRow)
            verify(slider !== null)
            sliderRow.b_Middle = false
            sliderRow.resetValue(0)
            sliderSpy.clear()
            slider.value = 50
            compare(sliderSpy.count, 1)
            sliderSpy.clear()
            sliderRow.resetValue(0)
            compare(slider.value, 0)
            compare(sliderSpy.count, 0)
            sliderRow.resetValue(50)
            compare(slider.value, 50)
            compare(sliderSpy.count, 0)
        }
        function test_bidirectionalRanges() {
            var slider = findSlider(sliderRow)
            sliderRow.b_Middle = true
            compare(slider.minimumValue, -50)
            compare(slider.maximumValue, 50)
            sliderRow.resetValue(-50)
            compare(slider.value, -50)
            sliderRow.resetValue(0)
            compare(slider.value, 0)
            sliderRow.resetValue(50)
            compare(slider.value, 50)
        }
        function test_unidirectionalRange() {
            var slider = findSlider(sliderRow)
            sliderRow.b_Middle = false
            compare(slider.minimumValue, 0)
            compare(slider.maximumValue, 100)
            sliderRow.resetValue(100)
            compare(slider.value, 100)
            sliderRow.resetValue(0)
            compare(slider.value, 0)
        }
        function test_fourTypeButtonsAndReset() {
            compare(typeRow.m_lButton.count, 4)
            typeRow.resetValue(3)
            compare(typeRow.m_lButton.currentIndex, 3)
            typeRow.resetValue(0)
            compare(typeRow.m_lButton.currentIndex, 0)
            typeSpy.clear()
            mouseClick(typeRow, 220, 30)
            compare(typeRow.m_lButton.currentIndex, 1)
            compare(typeSpy.count, 1)
            compare(typeSpy.signalArguments[0][0], 1)
        }
        function test_combinedSlimLayout() {
            var slider = findSlider(slimRow)
            var standardSlider = findSlider(sliderRow)
            compare(slider.x, standardSlider.x)
            compare(slider.width, standardSlider.width)
            compare(slimRow.m_lButton.x, slider.x + 10)
            compare(slimRow.m_lButton.count, 4)
            verify(slimRow.m_lButton.visible)
            verify(slider.visible)
            verify(slimRow.m_lButton.y + slimRow.m_lButton.height < slider.y)
            verify(slimRow.m_lButton.x + slimRow.m_lButton.width <= slimRow.width)
            verify(slimRow.m_lButton.contentWidth <= slimRow.m_lButton.width)
            verify(slider.y + slider.height <= slimRow.height)
        }
        function test_combinedSlimTypesShareStrength() {
            var slider = findSlider(slimRow)
            slimRow.resetValue(40)
            slimRow.i_FaceSlimType = 0
            slimStrengthSpy.clear()
            slimTypeSpy.clear()
            var centers = [140, 205, 277, 357]
            for (var type = 1; type < 4; ++type) {
                mouseClick(slimRow, centers[type], 40)
                compare(slimRow.m_lButton.currentIndex, type)
                compare(slider.value, 40)
            }
            compare(slimTypeSpy.count, 3)
            compare(slimStrengthSpy.count, 0)
            slider.value = 65
            compare(slimStrengthSpy.count, 1)
            mouseClick(slimRow, centers[0], 40)
            compare(slider.value, 65)
            slimRow.resetValue(0)
            compare(slider.value, 0)
            compare(slimStrengthSpy.count, 1)
        }
    }
}
