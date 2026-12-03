import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.calendar as MauiCalendar

ColumnLayout
{
    id: control

    signal incidenceActivated(var incidence, var occurrence, bool isTask, bool hasDate)

    required property string query
    property int calendarRevision: 0
    readonly property var results:
    {
        calendarRevision
        return query.trim().length > 0 ? MauiCalendar.CalendarManager.searchIncidences(query) : []
    }

    spacing: Maui.Style.space.big

    Maui.SectionHeader
    {
        Layout.fillWidth: true
        text1: i18n("Search")
        text2: i18n("Search events and tasks by title, description, or location.")
    }


    Maui.ListBrowser
    {
        Layout.fillWidth: true
        Layout.fillHeight: true
        background: null
        model: control.results.length
        holder.visible: count === 0
        holder.title: i18n("No results")
        holder.body: control.query.trim().length > 0
                     ? i18n("Try a different search.")
                     : i18n("Search event and task titles, descriptions, and locations.")

        delegate: Maui.ListBrowserDelegate
        {
            required property int index
            readonly property var result: index >= 0 && index < control.results.length ? control.results[index] : null
            width: ListView.view.width
            visible: result !== null
            label1.text: result ? result.summary : ""
            label2.text: result ? (result.isTask ? i18n("Task") : (result.hasDate ? Qt.formatDate(result.startTime, "ddd, d MMM yyyy") : i18n("No date"))) : ""
            iconSource: result && result.isTask ? "view-task" : "view-calendar"
            onClicked: if (result) control.incidenceActivated(result.incidencePtr, result.startTime, result.isTask, result.hasDate)
        }
    }

    Connections
    {
        target: MauiCalendar.CalendarManager
        function onCalendarChanged() { control.calendarRevision++ }
    }
}
