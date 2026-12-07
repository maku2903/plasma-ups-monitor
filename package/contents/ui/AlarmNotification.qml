import QtQuick
import org.kde.notification as KNotification

Item {
    id: notifier

    function send(title, message) {
        const event = notificationComponent.createObject(notifier, {title, text: message})
        event.sendEvent()
    }

    Component {
        id: notificationComponent

        KNotification.Notification {
            componentName: "plasma_workspace"
            eventId: "notification"
            flags: KNotification.Notification.DefaultEvent
            iconName: "battery-ups"
            urgency: KNotification.Notification.HighUrgency
        }
    }
}
