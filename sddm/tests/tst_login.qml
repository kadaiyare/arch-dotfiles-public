import QtQuick
import QtTest

Item {
    width: 1920
    height: 1080
    property var config: ({"Background": "assets/background-fhd.jpg"})
    ListModel {
        id: userModel
        property int lastIndex: 1
        property string lastUser: "account-two"
        ListElement { name: "account-one" }
        ListElement { name: "account-two" }
    }
    ListModel {
        id: sessionModel
        property int lastIndex: 1
        ListElement { name: "Session One" }
        ListElement { name: "Session Two" }
    }
    QtObject {
        id: sddm
        property bool canReboot: true
        property bool canPowerOff: true
        property var calls: []
        signal loginFailed()
        signal loginSucceeded()
        function login(user, password, session) {
            calls = calls.concat([[user, password, session]]);
        }
        function reboot() { throw new Error("Power action must not run in login tests"); }
        function powerOff() { throw new Error("Power action must not run in login tests"); }
    }
    Loader {
        id: theme
        anchors.fill: parent
        source: "../latte-glass/Main.qml"
    }
    TestCase {
        name: "LatteGlassLogin"
        when: windowShown && theme.status === Loader.Ready
        function init() {
            sddm.loginFailed();
            sddm.calls = [];
            theme.item.errorMessage = "";
            findChild(theme.item, "manualUser").clear();
            findChild(theme.item, "sessionSelect").currentIndex = 1;
        }
        function test_enterUsesRememberedAccountAndSession() {
            compare(theme.item.loginUser, "account-two");
            var field = findChild(theme.item, "password");
            field.text = "test-only-password";
            field.forceActiveFocus();
            keyClick(Qt.Key_Return);
            compare(sddm.calls.length, 1);
            compare(sddm.calls[0][0], "account-two");
            compare(sddm.calls[0][1], "test-only-password");
            compare(sddm.calls[0][2], 1);
            verify(theme.item.authenticating);
            theme.item.login();
            compare(sddm.calls.length, 1);
        }
        function test_failureClearsAndAllowsRetry() {
            var field = findChild(theme.item, "password");
            field.text = "test-only-password";
            theme.item.login();
            sddm.loginFailed();
            compare(field.text, "");
            verify(!theme.item.authenticating);
            verify(theme.item.errorMessage.length > 0);
            field.text = "retry-password";
            theme.item.login();
            compare(sddm.calls.length, 2);
            sddm.loginSucceeded();
            compare(field.text, "");
        }
        function test_manualAccountAndSessionSelection() {
            findChild(theme.item, "manualUser").text = "other-account";
            findChild(theme.item, "sessionSelect").currentIndex = 0;
            findChild(theme.item, "password").text = "test-only-password";
            theme.item.login();
            compare(sddm.calls[0][0], "other-account");
            compare(sddm.calls[0][2], 0);
        }
        function test_emptyPasswordDoesNotSubmit() {
            theme.item.login();
            compare(sddm.calls.length, 0);
            verify(!theme.item.authenticating);
        }
    }
}
