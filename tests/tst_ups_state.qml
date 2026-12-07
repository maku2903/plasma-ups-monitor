import QtQuick
import QtTest
import "../package/contents/ui/UpsState.js" as State
import "../package/contents/ui/UpsIncidentHistory.js" as History

TestCase {
    name: "UpsState"

    readonly property var thresholds: ({
        stateUseChargeThreshold: true, stateChargeThreshold: 20,
        stateUseRuntimeThreshold: true, stateRuntimeThreshold: 5
    })

    function test_states_data() {
        return [
            {tag: "mains", sample: {ok: true, status: "OL", runtimeSeconds: 30}, expected: State.Mains},
            {tag: "charging flag", sample: {ok: true, status: "OL CHRG"}, expected: State.Charging},
            {tag: "charging reading", sample: {ok: true, status: "OL", chargerStatus: "charging"}, expected: State.Charging},
            {tag: "on battery without estimates", sample: {ok: true, status: "OB", batteryPercent: null}, expected: State.OnBattery},
            {tag: "charge threshold", sample: {ok: true, status: "OB", batteryPercent: 20}, expected: State.Low},
            {tag: "charge zero", sample: {ok: true, status: "OB", batteryPercent: 0}, expected: State.Low},
            {tag: "runtime threshold", sample: {ok: true, status: "OB", runtimeSeconds: 300}, expected: State.Low},
            {tag: "runtime above threshold", sample: {ok: true, status: "OB", runtimeSeconds: 301}, expected: State.OnBattery},
            {tag: "NUT low battery", sample: {ok: true, status: "OB LB"}, expected: State.Low},
            {tag: "NUT low during mains", sample: {ok: true, status: "OL LB"}, expected: State.Low},
            {tag: "low battery outranks both incidents", sample: {ok: true, status: "OB LB RB ALARM",
                alarm: "Fault"}, expected: State.Low, incidents: State.AlarmEvent | State.ReplacementEvent},
            {tag: "alarm", sample: {ok: true, status: "OL", alarm: "Fault"}, expected: State.Alarm, incidents: State.AlarmEvent},
            {tag: "alarm outranks charging", sample: {ok: true, status: "OL ALARM CHRG"}, expected: State.Alarm, incidents: State.AlarmEvent},
            {tag: "replacement", sample: {ok: true, status: "OL RB"}, expected: State.Alarm, incidents: State.ReplacementEvent},
            {tag: "unavailable", sample: {ok: false, status: "OB LB RB"}, expected: State.Unavailable, incidents: 0}
        ]
    }

    function test_states(row) {
        compare(State.presentation(row.sample, thresholds), row.expected)
        if (row.incidents !== undefined)
            compare(State.incidentFlags(row.sample), row.incidents)
    }

    function test_thresholdsAndRecovery() {
        const chargeOnly = Object.assign({}, thresholds, {stateUseRuntimeThreshold: false})
        const runtimeOnly = Object.assign({}, thresholds, {stateUseChargeThreshold: false})
        compare(State.presentation({ok: true, status: "OB", batteryPercent: 20}, runtimeOnly), State.OnBattery)
        compare(State.presentation({ok: true, status: "OB", runtimeSeconds: 200}, chargeOnly), State.OnBattery)
        compare(State.presentation({ok: true, status: "OL", batteryPercent: 20, runtimeSeconds: 200}, thresholds), State.Mains)
        compare(State.readingKey({batteryPercent: 0}, 1), "percentText")
        compare(State.readingKey({runtimeSeconds: 0}, 2), "pinnedRuntimeText")
        compare(State.readingKey({runtimeSeconds: null}, 1), "")
    }

    function test_notifications() {
        const target = "two-instances@localhost"
        const alarm = State.AlarmEvent
        const replacement = State.ReplacementEvent
        const both = alarm | replacement
        let delivered = []
        function poll(name, previous, current, ready) {
            const flags = History.observe(name, previous, current, ready)
            if (flags)
                delivered.push(flags)
        }

        poll(target, -1, alarm, true)
        poll(target, alarm, alarm, true)
        compare(delivered.length, 0)
        poll(target, alarm, 0, true)
        poll(target, 0, both, false)
        poll(target, 0, both, true)
        poll(target, 0, both, true)
        poll(target, both, both, true)
        compare(delivered, [both])
        poll(target, both, replacement, true)
        poll(target, replacement, both, true)
        compare(delivered, [both, alarm])
        poll(target, both, 0, true)
        poll(target, 0, alarm, false)
        poll(target, alarm, alarm, true)
        poll("different@localhost", -1, alarm, true)
        compare(delivered, [both, alarm])
        poll(target, alarm, 0, true)
        poll(target, 0, alarm, true)
        compare(delivered, [both, alarm, alarm])
    }
}
