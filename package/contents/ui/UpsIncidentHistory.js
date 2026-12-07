.pragma library

var notified = Object.create(null)

function observe(target, previous, current, canNotify) {
    const activeNotifications = (notified[target] || 0) & current
    const newEvents = canNotify && previous >= 0 ? current & ~previous & ~activeNotifications : 0
    const remaining = activeNotifications | newEvents
    if (remaining)
        notified[target] = remaining
    else
        delete notified[target]
    return newEvents
}
