import QtQuick
import QtQuick.Layouts
import qs.config

PreferenceRow {
    id: root
    property string description: ""
    property string prefField: ""
    detail: description
    Switch {
        text: root.title
        checked: {
            let value = Config.runtime;
            for (const key of root.prefField.split('.')) value = value?.[key];
            return !!value;
        }
        onToggled: Config.updateKey(root.prefField, checked)
    }
}
