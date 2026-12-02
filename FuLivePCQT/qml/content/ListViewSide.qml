import QtQuick 2.5
import QtQuick.Controls 1.4
import QtQuick.Controls.Styles 1.4

//右侧美肤,美型,美体列表
Rectangle{
    property var icon_Name: ""
    property var icon_Full: ""
    property var t_Text: ""
    property bool b_Type: false  //false是滑动条,true是按钮
    property var i_Button_Num: 0 //按钮数量,滑动条为0
    property var i_Value: 0      //滑动条值或者选择第几个按钮
    property var b_RestoreDefault: false //恢复默认
    property var b_Middle: false //滑动条是否从中间开始,true中间[-50,50],false[0,100]
    property bool b_TextEdit: false //避免循环修改文本滑块
    property bool b_IndexedButtons: false
    property bool b_FaceSlim: false
    property int i_FaceSlimType: 0
    property bool b_Ready: false
    property bool b_Updating: false
    property alias m_lButton: m_lButton
    signal iValueChanged(var value)
    signal faceSlimTypeSelected(int type)
    x: 0
    y: 0
    width: 420
    height: b_FaceSlim ? 120 : 85
    function resetValue(ivalue) {
        b_Updating = true
        if(b_Type){
            m_lButton.currentIndex = b_IndexedButtons ? Number(ivalue) : 0
        }
        i_Value = ivalue
        m_slider.value = Number(ivalue)
        updateImage(ivalue)
        b_Updating = false
    }
    onIcon_NameChanged: updateImage(i_Value)
    onI_FaceSlimTypeChanged: {
        if(b_FaceSlim) m_lButton.currentIndex = i_FaceSlimType
    }
    function defaultClick(){
    }
    //如果是精准美肤,选中关闭按钮时图标变灰,其他都是蓝
    function updateImage(ivalue){
        if (!icon_Name) {
            icon_Full = ""
            return
        }
        if(b_Type && (m_text.text == "精准美肤" || m_text.text == "美白模式")){
            if(ivalue == 0){
                icon_Full = "qrc:/res/list_icon_"+ icon_Name + "_close.png"
            }else{
                icon_Full = "qrc:/res/list_icon_"+ icon_Name + "_open.png"
            }
        }else if(b_Type){
            icon_Full = "qrc:/res/list_icon_"+ icon_Name + "_open.png"
        }else{
            if(ivalue == 0){
                icon_Full = "qrc:/res/list_icon_"+ icon_Name + "_close.png"
            }else{
                icon_Full = "qrc:/res/list_icon_"+ icon_Name + "_open.png"
            }
        }
    }
    Component.onCompleted: {
        //如果有|则为按钮
        if(t_Text.indexOf("|") > 0){
            b_Type = true
        }
        if(t_Text == "恢复默认"){
            b_RestoreDefault = true
        }
        //分割字符 均匀磨皮|精细磨皮|清晰磨皮|朦胧磨皮 生成4个按钮
        if(b_FaceSlim){
            var names = ["自然", "长脸专用", "圆脸专用", "鹅蛋脸专用"]
            for(var i = 0; i < names.length; ++i) m_lmButton.append({"tText":names[i]})
            m_lButton.currentIndex = i_FaceSlimType
        }else if(b_Type){
            m_text.text = t_Text.substring(0,t_Text.indexOf(" "))
            var str2 = t_Text.substring(t_Text.indexOf(" ") + 1,t_Text.length)
            while(str2.indexOf("|") > 0)
            {
                var str3 = str2.substring(0, str2.indexOf("|"))
                m_lmButton.append({"tText": str3})
                str2 = str2.substring(str2.indexOf("|") + 1 , str2.length)
                i_Button_Num++
            }
            m_lmButton.append({"tText": str2})
            m_lButton.currentIndex = b_IndexedButtons ? Number(i_Value) : 0
        }
        updateImage(i_Value)
        b_Ready = true
    }
    //显示恢复默认
    RectangleButtonText{
        visible: b_RestoreDefault
        id: m_rDefault
        x: 145
        y: 40
        t_Text: "恢复默认"
        function onButtonClick() {
            defaultClick()
        }
    }
    //显示按钮组或者滑块
    Item{
        visible: !b_RestoreDefault
        ListView{
            id: m_lButton
            x: 115
            y: b_FaceSlim ? 24 : 15
            width: b_FaceSlim ? 282 : 290
            height: b_FaceSlim ? 33 : 35
            visible: b_Type || b_FaceSlim
            spacing: 8
            orientation: ListView.Horizontal
            model: ListModel
            {
                id: m_lmButton
            }
            delegate: Rectangle{
                //鼠标是否处在此范围内
                property var b_hover: false
                id: m_rButton
                width: b_FaceSlim ? [50, 64, 64, 80][index] : m_lmButton.count == 2 ? 100 : (290 - (m_lmButton.count - 1) * 8) / m_lmButton.count
                height: b_FaceSlim ? 33 : 35
                radius: 5
                color: m_lButton.currentIndex == index ? "#7787E9" : "#FFFFFF"
                border.color: m_lButton.currentIndex == index ? "#FFFFFF" : b_hover ?"#7787E9" : "#959CB4"
                border.width: 1
                TextBlack {
                    id: m_tButton
                    anchors.fill: parent
                    text: tText
                    fontSizeMode: Text.Fit
                    minimumPixelSize: 10
                    color:  m_lButton.currentIndex == index ? "#FFFFFF" : b_hover ?"#7787E9" : "#959CB4"
                }
                MouseArea{
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: {
                        b_hover = true
                    }
                    onExited: {
                        b_hover = false
                    }
                    //按钮更改隐藏滑块值
                    onClicked: {
                        if(b_FaceSlim){
                            faceSlimTypeSelected(index)
                            return
                        }
                        if(b_IndexedButtons){
                            i_Value = index
                        }else if(m_tButton.text == "全局美白" || m_tButton.text == "清晰磨皮" || m_tButton.text == "关闭"){
                            i_Value = 0
                        }else if(m_tButton.text == "皮肤美白" || m_tButton.text == "朦胧磨皮" || m_tButton.text == "开启"){
                            i_Value = 1
                        }else if(m_tButton.text == "精细磨皮"){
                            i_Value = 2
                        }else if(m_tButton.text == "均匀磨皮"){
                            i_Value = 3
                        }
                        m_lButton.currentIndex = index
                        iValueChanged(i_Value)
                    }
                }
            }
        }
        Slider{
            id: m_slider
            x: 105
            y: b_FaceSlim ? 70 : 17
            width: 250
            height: 24
            maximumValue: b_Middle ? 50 : 100
            minimumValue: b_Middle ? -50 : 0
            stepSize: 1.0
            value: i_Value
            visible: !b_Type
            onValueChanged:
            {
                updateImage(value)
                if(!b_TextEdit){
                    m_tslider.text = value
                }
                if(b_Ready && !b_Updating && !b_Type) iValueChanged(value)
            }
            style: SliderStyle
            {
                handle:Rectangle
                {
                    id: m_ssh
                    anchors.centerIn: parent
                    color: "#FFFFFF"//control.pressed ? "#4296FA":"#FFFFFF"
                    border.color: "#46437133"
                    border.width: 1
                    radius: 90
                    width: 24
                    height: 24
                }

                groove:Rectangle
                {
                    implicitWidth: m_slider.width
                    implicitHeight: 8
                    color: "#FFFFFF"
                    Rectangle{
                        x: 10
                        y: 0
                        width: m_slider.width - 20
                        height: 8
                        color: "#E0E3EE" //control.pressed ? "#7FB8FC" : "#E0E3EE"
                        radius: 5
                        Rectangle{
                            x: b_Middle ? (m_slider.value > 0) ? parent.width / 2 : parent.width / 2 + parent.width * m_slider.value / 100 : 0
                            y: 0
                            width: parent.width * Math.abs(m_slider.value) / 100
                            height: 8
                            color: "#7787E9"
                            radius: 5
                        }
                    }
                }
            }
        }

        Rectangle{
            id: m_editR
            x: 365
            y: b_FaceSlim ? 67 : 17
            width: 32
            height: b_FaceSlim ? 30 : 28
            border.color: "#E0E3EE"
            border.width: 1
            radius: 5
            visible: !b_Type
            MouseArea{
                anchors.fill: parent
                hoverEnabled: true
                onEntered: {
                    m_editR.border.color = "#7787E9"
                }
                onExited: {
                    if(!m_tslider.activeFocus){
                        m_editR.border.color = "#E0E3EE"
                    }
                }
            }
            TextInput{
                id: m_tslider
                text: "0"
                anchors.fill: parent
                color: "#5C6071"
                font {family: "微软雅黑"; pixelSize: 14;}
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                validator: IntValidator{bottom: b_Middle ? -50 : 0; top: b_Middle ? 50 : 100;}
                onEditingFinished:{
                    m_tslider.focus = false
                    b_TextEdit = true
                    i_Value = text
                    b_TextEdit = false
                    m_editR.border.color = "#E0E3EE"
                }
            }
        }
        Image {
            id: m_image
            x: 36
            y: b_FaceSlim ? 18 : 5
            width: 52
            height: 52
            source: !b_RestoreDefault ? icon_Full : ""
        }
        TextBlack{
            id: m_text
            x: b_IndexedButtons ? 22 : 35
            y: b_FaceSlim ? 85 : 60
            width: b_IndexedButtons ? 80 : 55
            height: b_FaceSlim ? 18 : 15
            text: t_Text
        }
    }

}
