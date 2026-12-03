import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore

import org.mauikit.controls 1.0 as Maui
import org.mauikit.calendar 1.0 as MauiCalendar
import org.mauikit.accounts 1.0 as MA
import org.mauikit.filebrowsing 1.0 as FM

Item
{
    id: root

    anchors.fill: parent
    required property date currentDate
    required property int currentView
    required property real availableHeight
    readonly property var itemColorOptions: [
        { label: i18n("Default"), value: "" },
        { label: i18n("Blue"), value: "#1d99f3" },
        { label: i18n("Green"), value: "#52b788" },
        { label: i18n("Amber"), value: "#d89b4a" },
        { label: i18n("Red"), value: "#d1495b" },
        { label: i18n("Violet"), value: "#7b61ff" },
        { label: i18n("Teal"), value: "#00a6a6" },
        { label: i18n("Coral"), value: "#e07a5f" },
        { label: i18n("Gray"), value: "#6c757d" }
    ]

    signal selectDateRequested(date date)
    signal selectViewRequested(int view)
    signal refreshTasksRequested()
    signal taskCompletionRequested(var task, bool completed)
    signal taskDeletionRequested(var incidence)
    function loadEditor(loader)
    {
        loader.active = true
        return loader.item
    }
    function openNewEvent(date) { root.loadEditor(eventEditorLoader).openNew(date) }
    function openNewEventAt(date) { root.loadEditor(eventEditorLoader).openNewAt(date) }
    function openExistingEvent(incidence, occurrence) { root.loadEditor(eventEditorLoader).openExisting(incidence, occurrence) }
    function openEventDetails(incidence, occurrence)
    {
        if (!incidence)
            return

        eventDetailsDialog.incidence = incidence
        eventDetailsDialog.occurrence = occurrence || null
        eventPreviewIncidence.incidencePtr = incidence
        eventPreviewIncidence.triggerEditMode()
        if (eventDetailsDialog.occurrence !== null)
            eventPreviewIncidence.setIncidenceStart(eventDetailsDialog.occurrence, true)
        eventDetailsDialog.open()
    }
    function eventPreviewMessage()
    {
        const startDate = eventPreviewIncidence.incidenceStartDateDisplay
        const endDate = eventPreviewIncidence.incidenceEndDateDisplay
        let dateTime

        if (eventPreviewIncidence.allDay)
            dateTime = startDate === endDate ? startDate + " • " + i18n("All day") : startDate + " – " + endDate + " • " + i18n("All day")
        else if (startDate === endDate)
            dateTime = startDate + " • " + eventPreviewIncidence.incidenceStartTimeDisplay + " – " + eventPreviewIncidence.incidenceEndTimeDisplay
        else
            dateTime = startDate + " • " + eventPreviewIncidence.incidenceStartTimeDisplay + " – " + endDate + " • " + eventPreviewIncidence.incidenceEndTimeDisplay

        const details = [dateTime]
        if (eventPreviewIncidence.location.length > 0)
            details.push(i18n("Location") + ": " + eventPreviewIncidence.location)
        if (eventPreviewIncidence.description.length > 0)
            details.push(eventPreviewIncidence.description)
        return details.join("\n\n")
    }
    function openNewTask(date) { root.loadEditor(taskEditorLoader).openNew(date) }
    function openExistingTask(incidence) { root.loadEditor(taskEditorLoader).openExisting(incidence) }
    function openTaskDetails(incidence)
    {
        if (!incidence)
            return

        taskDetailsDialog.incidence = incidence
        taskPreviewIncidence.incidencePtr = incidence
        taskPreviewIncidence.triggerEditMode()
        taskDetailsDialog.open()
    }
    function taskPreviewMessage()
    {
        const details = []
        const start = taskPreviewIncidence.incidenceStart
        const due = taskPreviewIncidence.incidenceEnd

        if (start && start.getTime() >= 0)
        {
            const startText = taskPreviewIncidence.incidenceStartDateDisplay + (taskPreviewIncidence.allDay ? "" : " • " + taskPreviewIncidence.incidenceStartTimeDisplay)
            details.push(i18n("Start") + ": " + startText)
        }

        if (due && due.getTime() >= 0)
        {
            const dueText = taskPreviewIncidence.incidenceEndDateDisplay + (taskPreviewIncidence.allDay ? "" : " • " + taskPreviewIncidence.incidenceEndTimeDisplay)
            details.push(i18n("Due") + ": " + dueText)
        }
        else
            details.push(i18n("No due date"))

        details.push(taskPreviewIncidence.todoCompleted ? i18n("Completed") : i18n("Incomplete"))
        if (taskPreviewIncidence.priority > 0)
            details.push(i18n("Priority %1", taskPreviewIncidence.priority))
        if (taskPreviewIncidence.location.length > 0)
            details.push(i18n("Location") + ": " + taskPreviewIncidence.location)
        if (taskPreviewIncidence.description.length > 0)
            details.push(taskPreviewIncidence.description)
        return details.join("\n\n")
    }
    function openDateDialog() { dateDialog.pickedDate = root.currentDate; dateDialog.open() }
    function openAccountsDialog() { calendarAccountsDialog.open() }
    function openAddCalDavAccount()
    {
        caldavUrlField.clear()
        caldavUsernameField.clear()
        caldavAuthTypeField.currentIndex = 0
        caldavTokenUrlField.clear()
        caldavClientIdField.clear()
        caldavAuthorizationUrlField.clear()
        caldavPasswordField.clear()
        caldavRefreshTokenField.clear()
        caldavClientSecretField.clear()
        caldavAutoSyncCheck.checked = true
        caldavDialog.errorMessage = ""
        caldavDialog.open()
    }
    function openSubscriptionDialog()
    {
        subscriptionUrlField.clear()
        subscriptionDisplayNameField.clear()
        subscriptionUsernameField.clear()
        subscriptionPasswordField.clear()
        subscriptionDialog.errorMessage = ""
        subscriptionDialog.open()
    }
    function openNewCalendarDialog() { newCalendarDialog.open() }
    function openPermissions(collectionId) { permissionsDialog.openForCollection(collectionId) }

    property var timeZoneOptions: []
    property var timeZoneRegions: []
    property var timeZoneCities: []

    function registerTimeZone(id, display)
    {
        const zoneId = String(id)
        let region = "Other"
        let city = String(display)

        if (zoneId === "Floating")
        {
            region = "General"
            city = i18n("Auto")
        }
        else if (zoneId === "UTC")
        {
            region = "General"
            city = "UTC"
        }
        else
        {
            const separator = zoneId.indexOf("/")
            if (separator >= 0)
            {
                region = zoneId.substring(0, separator)
                city = zoneId.substring(separator + 1).replace(/_/g, " ")
            }
        }

        const options = root.timeZoneOptions.slice()
        options.push({ region: region, city: city, id: zoneId })
        root.timeZoneOptions = options

        if (!root.timeZoneRegions.includes(region))
        {
            const regions = root.timeZoneRegions.concat([region])
            regions.sort()
            root.timeZoneRegions = regions
        }
    }

    function updateTimeZoneCities(region)
    {
        root.timeZoneCities = root.timeZoneOptions.filter(function(option) { return option.region === region })
    }

    function syncTimeZoneSelectors(incidence, dialog)
    {
        const option = root.timeZoneOptions.find(function(item) { return item.id === String(incidence.timeZone) })
        if (!option)
            return

        dialog.selectedTimeZoneRegion = option.region
        root.updateTimeZoneCities(option.region)
    }

    function popupAt(menu, anchor, x, y)
    {
        const point = anchor.mapToItem(root, x, y)
        menu.popup(point.x, point.y)
    }

    function showEventContext(incidence, occurrence, recurring, collectionId, anchor, x, y)
    {
        eventContextMenu.incidence = incidence
        eventContextMenu.occurrence = occurrence
        eventContextMenu.recurring = recurring
        eventContextMenu.collectionId = collectionId
        popupAt(eventContextMenu, anchor, x, y)
    }

    function showDateContext(date, anchor, x, y)
    {
        dayContextMenu.date = date
        popupAt(dayContextMenu, anchor, x, y)
    }

    function showTaskContext(task, anchor, x, y)
    {
        taskContextMenu.task = task
        popupAt(taskContextMenu, anchor, x, y)
    }

    function showAccountContext(account, anchor, x, y)
    {
        accountContextMenu.account = account
        popupAt(accountContextMenu, anchor, x, y)
    }

    function requestRemoveAccount(account)
    {
        deleteConfirmation.pendingKind = "account"
        deleteConfirmation.accountUrl = account.url
        deleteConfirmation.open()
    }

    function requestRemoveSubscription(url)
    {
        deleteConfirmation.pendingKind = "subscription"
        deleteConfirmation.subscriptionUrl = url
        deleteConfirmation.open()
    }

    function editCalDavAccount(account)
    {
        caldavUrlField.text = account.url
        caldavUsernameField.text = account.username
        caldavAuthTypeField.currentIndex = account.authType === "bearer" ? 1 : 0
        caldavTokenUrlField.text = account.tokenUrl || ""
        caldavClientIdField.text = account.clientId || ""
        caldavAuthorizationUrlField.text = account.authorizationUrl || ""
        caldavPasswordField.clear()
        caldavRefreshTokenField.clear()
        caldavClientSecretField.clear()
        caldavAutoSyncCheck.checked = account.enabled
        caldavDialog.errorMessage = ""
        caldavDialog.open()
    }

    Component {
        id: fileDialogComponent
        FM.FileDialog { onClosed: destroy() }
    }

    function localFilePath(value)
    {
        const path = String(value)
        return path.startsWith("file://") ? decodeURIComponent(path.substring(7)) : path
    }

    Component.onCompleted: {
        refreshTasksRequested()
        const commandLineArguments = Qt.application.arguments
        for (let i = 1; i < commandLineArguments.length; ++i) {
            if (String(commandLineArguments[i]).toLowerCase().endsWith(".ics"))
                MauiCalendar.CalendarManager.importFile(root.localFilePath(commandLineArguments[i]))
        }
    }

    function openCalendarFile()
    {
        const dialog = fileDialogComponent.createObject(root, {
            mode: FM.FileDialog.Modes.Open,
            callback: function(urls) {
                if (urls && urls.length > 0)
                    MauiCalendar.CalendarManager.importFile(root.localFilePath(urls[0]))
            }
        })
        dialog.open()
    }

    function saveCalendarFile(collectionId, calendarName)
    {
        const fileName = (calendarName || "agenda").replace(/[\\/:*?"<>|]/g, "_") + ".ics"
        const dialog = fileDialogComponent.createObject(root, {
            mode: FM.FileDialog.Modes.Save,
            suggestedFileName: fileName,
            callback: function(urls) {
                if (urls && urls.length > 0)
                    MauiCalendar.CalendarManager.exportFile(root.localFilePath(urls[0]), collectionId)
            }
        })
        dialog.open()
    }

    Maui.PopupPage
    {
        id: dateDialog
        property date pickedDate: root.currentDate
        title: i18n("Go to Date")
        actions: [
            Action { text: i18n("Cancel"); onTriggered: dateDialog.close() },
            Action { text: i18n("Go"); Maui.Controls.status: Maui.Controls.Positive; onTriggered: { root.selectDateRequested(dateDialog.pickedDate); dateDialog.close() } }
        ]

        MauiCalendar.DateComboBox
        {
            Layout.fillWidth: true
            displayText: Qt.formatDate(dateDialog.pickedDate, "dd/MM/yyyy")
            selectedDate: dateDialog.pickedDate
            onDatePicked: function(date) { dateDialog.pickedDate = date }
        }
    }

    Maui.InfoDialog
    {
        id: subscriptionDialog
        Binding
        {
            target: subscriptionDialog.footer.contentItem
            property: "layoutDirection"
            value: Qt.RightToLeft
        }
        padding: 0
        spacing: Maui.Style.space.medium
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        Binding
        {
            target: subscriptionDialog.contentItem
            property: "leftPadding"
            value: subscriptionDialog.footer.leftPadding
        }
        Binding
        {
            target: subscriptionDialog.contentItem
            property: "rightPadding"
            value: subscriptionDialog.footer.rightPadding + subscriptionDialog.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: subscriptionDialog.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }
        property string errorMessage: ""
        title: i18n("Connect iCal Subscription")
        standardButtons: Dialog.Ok | Dialog.Cancel
        Component.onCompleted:
        {
            const subscribeButton = standardButton(Dialog.Ok)
            subscribeButton.text = i18n("Subscribe")
            subscribeButton.enabled = Qt.binding(function() { return subscriptionUrlField.text.trim().length > 0 })
        }
        onAccepted:
        {
            if (MauiCalendar.CalendarManager.subscribeUrlWithDetails(subscriptionUrlField.text, subscriptionDisplayNameField.text, subscriptionUsernameField.text, subscriptionPasswordField.text))
                close()
            else
                errorMessage = i18n("The URL is invalid or credentials could not be stored.")
        }
        onRejected: close()
        onOpened: subscriptionUrlField.forceActiveFocus()

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            label1.text: i18n("Feed URL")
            label2.text: i18n("Read-only feed; webcal:// links are accepted.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: subscriptionUrlField
                Maui.Controls.status: text.trim().length > 0 ? Maui.Controls.Normal : Maui.Controls.Negative
                Maui.Controls.subtitle: text.trim().length > 0 ? "" : i18n("Enter a calendar URL.")
                Layout.fillWidth: true
                placeholderText: "https://example.com/calendar.ics"
                inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            label1.text: i18n("Display name (optional)")
            label2.text: i18n("Name shown in the sidebar.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: subscriptionDisplayNameField
                Layout.fillWidth: true
                placeholderText: i18n("University timetable")
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            label1.text: i18n("Username (optional)")
            label2.text: i18n("For feeds requiring sign-in.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: subscriptionUsernameField
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhSensitiveData
                Layout.fillWidth: true
                placeholderText: i18n("Enter the feed username")
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            label1.text: i18n("Password (optional)")
            label2.text: i18n("For feeds requiring sign-in.")
            label2.wrapMode: Text.Wrap

            Maui.PasswordField
            {
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                actions: []
                id: subscriptionPasswordField
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhHiddenText | Qt.ImhSensitiveData
                Layout.fillWidth: true
                placeholderText: i18n("Enter the feed password")
            }
        }

        Maui.FlexSectionItem
        {
            Layout.fillWidth: true
            visible: subscriptionDialog.errorMessage.length > 0
            flat: false
            iconSource: "emblem-error"
            label1.text: i18n("Subscription failed")
            label1.color: Maui.Theme.negativeTextColor
            label2.text: subscriptionDialog.errorMessage
            label2.wrapMode: Text.WordWrap
        }
    }

    Maui.InfoDialog
    {
        id: newCalendarDialog
        property string nameError: ""
        readonly property bool canCreate: newCalendarNameField.text.trim().length > 0 && newCalendarHexField.acceptableInput

        title: i18n("New Calendar")
        template.iconVisible: false
        padding: 0
        spacing: Maui.Style.space.small
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        standardButtons: Dialog.Cancel | Dialog.Apply

        Binding
        {
            target: newCalendarDialog.footer.contentItem
            property: "layoutDirection"
            value: Qt.RightToLeft
        }
        Binding
        {
            target: newCalendarDialog.contentItem
            property: "leftPadding"
            value: newCalendarDialog.footer.leftPadding
        }
        Binding
        {
            target: newCalendarDialog.contentItem
            property: "rightPadding"
            value: newCalendarDialog.footer.rightPadding + newCalendarDialog.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: newCalendarDialog.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }

        Component.onCompleted:
        {
            const createButton = standardButton(Dialog.Apply)
            createButton.text = i18n("Create")
            createButton.Maui.Controls.status = Maui.Controls.Positive
            createButton.enabled = Qt.binding(() => newCalendarDialog.canCreate)
        }
        onOpened:
        {
            newCalendarNameField.forceActiveFocus()
            newCalendarNameField.selectAll()
        }
        onClosed:
        {
            newCalendarNameField.clear()
            nameError = ""
        }
        onRejected: close()
        onApplied:
        {
            if (!canCreate)
                return
            const collectionId = MauiCalendar.CalendarManager.collectionIds().length
            if (!MauiCalendar.CalendarManager.addCollection(newCalendarNameField.text))
            {
                nameError = i18n("A calendar with this name already exists.")
                return
            }
            MauiCalendar.CalendarManager.setCollectionColor(collectionId, newCalendarHexField.text.trim())
            close()
        }

        Maui.SectionItem
        {
            Layout.fillWidth: true
            padding: 0
            flat: true
            label1.text: i18n("Name")
            label2.text: i18n("Enter a unique name for this calendar.")
            label2.wrapMode: Text.WordWrap

            Maui.TextField
            {
                id: newCalendarNameField
                Layout.fillWidth: true
                placeholderText: i18n("e.g. Work")
                Maui.Controls.status: newCalendarDialog.nameError.length > 0 ? Maui.Controls.Negative : Maui.Controls.Normal
                Maui.Controls.subtitle: newCalendarDialog.nameError
                onTextEdited: newCalendarDialog.nameError = ""
                onAccepted: if (newCalendarDialog.canCreate) newCalendarDialog.applied()
            }
        }

        Maui.SectionItem
        {
            Layout.fillWidth: true
            padding: 0
            flat: true
            label1.text: i18n("Color")
            label2.text: i18n("Choose a preset to identify this calendar.")
            label2.wrapMode: Text.WordWrap

            Maui.ColorsRow
            {
                id: newCalendarColorRow
                Layout.fillWidth: true
                colors: root.itemColorOptions.filter(option => option.value.length > 0).map(option => option.value)
                size: Maui.Style.iconSizes.medium
                currentColor: newCalendarHexField.acceptableInput ? newCalendarHexField.text.trim() : ""
                onColorPicked: (color) => newCalendarHexField.text = color
            }
        }

        Maui.SectionItem
        {
            Layout.fillWidth: true
            padding: 0
            flat: true
            label1.text: i18n("Custom color")
            label2.text: i18n("Enter any color in #RRGGBB format instead of a preset.")
            label2.wrapMode: Text.WordWrap

            Maui.TextField
            {
                id: newCalendarHexField
                Layout.fillWidth: true
                Maui.Controls.status: acceptableInput ? Maui.Controls.Normal : Maui.Controls.Negative
                text: root.itemColorOptions[1].value
                placeholderText: "#1d99f3"
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                validator: RegularExpressionValidator { regularExpression: /^\s*#[0-9a-fA-F]{6}\s*$/ }
                onAccepted: if (newCalendarDialog.canCreate) newCalendarDialog.applied()
            }
        }
    }

    Maui.InfoDialog
    {
        id: caldavDialog
        Binding
        {
            target: caldavDialog.footer.contentItem
            property: "layoutDirection"
            value: Qt.RightToLeft
        }
        padding: 0
        spacing: Maui.Style.space.medium
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        Binding
        {
            target: caldavDialog.contentItem
            property: "leftPadding"
            value: caldavDialog.footer.leftPadding
        }
        Binding
        {
            target: caldavDialog.contentItem
            property: "rightPadding"
            value: caldavDialog.footer.rightPadding + caldavDialog.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: caldavDialog.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }
        property string oauthMessage: ""
        property string errorMessage: ""
        title: i18n("CalDAV Account")
        standardButtons: Dialog.Ok | Dialog.Cancel
        Component.onCompleted:
        {
            const connectButton = standardButton(Dialog.Ok)
            connectButton.text = i18n("Connect")
            connectButton.enabled = Qt.binding(function() {
                return caldavUrlField.text.trim().length > 0
                    && (caldavAuthTypeField.currentIndex === 1
                        || (caldavUsernameField.text.trim().length > 0 && caldavPasswordField.text.length > 0))
            })
        }
        onAccepted: caldavDialog.saveAccount()
        onRejected: close()

        function saveAccount()
        {
            const account = {
                url: caldavUrlField.text,
                username: caldavUsernameField.text,
                password: caldavPasswordField.text,
                authType: caldavAuthTypeField.currentIndex === 1 ? "bearer" : "basic",
                refreshToken: caldavRefreshTokenField.text,
                tokenUrl: caldavTokenUrlField.text,
                clientId: caldavClientIdField.text,
                clientSecret: caldavClientSecretField.text,
                authorizationUrl: caldavAuthorizationUrlField.text,
                enabled: caldavAutoSyncCheck.checked
            }
            if (MA.Accounts.saveCalDavAccount(account))
            {
                errorMessage = ""
                close()
            }
            else
                errorMessage = i18n("Could not save the account. Check the URL and system keyring.")
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            label1.text: i18n("Calendar URL")
            label2.text: i18n("Address of the CalDAV calendar server.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: caldavUrlField
                Maui.Controls.status: text.trim().length > 0 ? Maui.Controls.Normal : Maui.Controls.Negative
                Maui.Controls.subtitle: text.trim().length > 0 ? "" : i18n("Enter a calendar URL.")
                Layout.fillWidth: true
                placeholderText: i18n("https://server.example.com/caldav")
                inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase
                text: ""
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            label1.text: i18n("Authentication")
            label2.text: i18n("Choose how to authenticate with the server.")
            label2.wrapMode: Text.Wrap

            ComboBox
            {
                id: caldavAuthTypeField
                Layout.fillWidth: true
                model: [i18n("Username and password"), i18n("OAuth 2 access token")]
                currentIndex: 0
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            visible: caldavAuthTypeField.currentIndex === 0
            label1.text: i18n("Username")
            label2.text: i18n("Username used to authenticate with the server.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: caldavUsernameField
                Maui.Controls.status: caldavAuthTypeField.currentIndex === 0 && text.trim().length === 0 ? Maui.Controls.Negative : Maui.Controls.Normal
                Maui.Controls.subtitle: caldavAuthTypeField.currentIndex === 0 && text.trim().length === 0 ? i18n("Enter the account username.") : ""
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhSensitiveData
                Layout.fillWidth: true
                placeholderText: i18n("Enter the account username")
                text: ""
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            label1.text: caldavAuthTypeField.currentIndex === 1 ? i18n("OAuth 2 access token") : i18n("Password")
            label2.text: caldavAuthTypeField.currentIndex === 1 ? i18n("Access token used to authenticate with the server.") : i18n("Password used to authenticate with the server.")
            label2.wrapMode: Text.Wrap

            Maui.PasswordField
            {
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                actions: []
                id: caldavPasswordField
                Maui.Controls.status: caldavAuthTypeField.currentIndex === 0 && text.length === 0 ? Maui.Controls.Negative : Maui.Controls.Normal
                Maui.Controls.subtitle: caldavAuthTypeField.currentIndex === 0 && text.length === 0 ? i18n("Enter the account password.") : ""
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhHiddenText | Qt.ImhSensitiveData
                Layout.fillWidth: true
                placeholderText: caldavAuthTypeField.currentIndex === 1 ? i18n("Paste the access token") : i18n("Enter the account password")
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            visible: caldavAuthTypeField.currentIndex === 1
            label1.text: i18n("OAuth 2 authorization endpoint")
            label2.text: i18n("Address used to start provider authorization.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: caldavAuthorizationUrlField
                Layout.fillWidth: true
                inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase
                text: ""
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            visible: caldavAuthTypeField.currentIndex === 1
            label1.text: i18n("OAuth 2 token endpoint")
            label2.text: i18n("Address used to exchange authorization tokens.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: caldavTokenUrlField
                Layout.fillWidth: true
                inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase
                text: ""
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            visible: caldavAuthTypeField.currentIndex === 1
            label1.text: i18n("OAuth 2 client ID")
            label2.text: i18n("Client identifier registered with the provider.")
            label2.wrapMode: Text.Wrap

            Maui.TextField
            {
                id: caldavClientIdField
                Layout.fillWidth: true
                text: ""
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            visible: caldavAuthTypeField.currentIndex === 1
            label1.text: i18n("OAuth 2 refresh token")
            label2.text: i18n("Token used to refresh access when it expires.")
            label2.wrapMode: Text.Wrap

            Maui.PasswordField
            {
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                actions: []
                id: caldavRefreshTokenField
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhHiddenText | Qt.ImhSensitiveData
                Layout.fillWidth: true
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            visible: caldavAuthTypeField.currentIndex === 1
            label1.text: i18n("OAuth 2 client secret")
            label2.text: i18n("Secret registered with the provider.")
            label2.wrapMode: Text.Wrap

            Maui.PasswordField
            {
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                actions: []
                id: caldavClientSecretField
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhHiddenText | Qt.ImhSensitiveData
                Layout.fillWidth: true
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            wide: false
            padding: 0
            visible: caldavAuthTypeField.currentIndex === 1
            label1.text: i18n("Authorization")
            label2.text: caldavDialog.oauthMessage
            label2.visible: caldavDialog.oauthMessage.length > 0
            label2.wrapMode: Text.Wrap

            Button
            {
                Layout.fillWidth: true
                text: i18n("Authorize with provider")
                onClicked:
                {
                    if (MauiCalendar.CalendarManager.startCalDavOAuthAuthorization(caldavUrlField.text, caldavAuthorizationUrlField.text, caldavTokenUrlField.text, caldavClientIdField.text, caldavClientSecretField.text))
                        caldavDialog.oauthMessage = i18n("Authorization started in the web browser.")
                    else
                        caldavDialog.oauthMessage = i18n("The OAuth authorization could not be started.")
                }
            }
        }

        Maui.FlexSectionItem
        {
            Layout.fillWidth: true
            visible: caldavDialog.errorMessage.length > 0
            flat: false
            iconSource: "emblem-error"
            label1.text: i18n("Could not save the account")
            label1.color: Maui.Theme.negativeTextColor
            label2.text: caldavDialog.errorMessage
            label2.wrapMode: Text.WordWrap
        }

        Maui.FlexSectionItem
        {
            flat: true
            padding: 0
            label1.text: i18n("Synchronize automatically")
            label2.text: i18n("Keep this calendar synchronized automatically.")
            label2.wrapMode: Text.Wrap

            Switch
            {
                id: caldavAutoSyncCheck
                checked: true
            }
        }
    }

    Maui.InfoDialog
    {
        id: calendarAccountsDialog
        padding: 0
        spacing: Maui.Style.space.small
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        Binding
        {
            target: calendarAccountsDialog.contentItem
            property: "rightPadding"
            value: Maui.Style.contentMargins + calendarAccountsDialog.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: calendarAccountsDialog.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }
        title: i18n("Manage Calendar Accounts")
        standardButtons: Dialog.Close

        Maui.SectionHeader
        {
            Layout.fillWidth: true
            text1: i18n("Local calendars")
            label1.font.weight: Font.Bold
            label2.visible: false
        }

        ListView
        {
            id: localCalendarsList
            Layout.fillWidth: true
            Layout.fillHeight: false
            implicitHeight: contentHeight
            model: MauiCalendar.CalendarManager.collections
            delegate: Item
            {
                required property int collectionId
                required property string display
                readonly property bool localCalendar: !MauiCalendar.CalendarManager.isCalDavCollection(collectionId)
                                                      && MauiCalendar.CalendarManager.subscriptionForCollection(collectionId).length === 0
                width: localCalendarsList.width
                visible: localCalendar
                implicitHeight: visible ? localCalendarLabel.implicitHeight : 0
                height: implicitHeight

                Label
                {
                    id: localCalendarLabel
                    anchors.fill: parent
                    text: display
                }
            }
        }

        Button
        {
            Layout.fillWidth: true
            text: i18n("New calendar")
            onClicked: root.openNewCalendarDialog()
        }

        Maui.SectionHeader
        {
            Layout.fillWidth: true
            text1: i18n("CalDAV accounts")
            label1.font.weight: Font.Bold
            label2.visible: false
        }

        ListView
        {
            id: caldavAccountsList
            visible: MA.Accounts.caldavAccounts.length > 0
            Layout.fillWidth: true
            Layout.fillHeight: false
            implicitHeight: contentHeight
            model: MA.Accounts.caldavAccounts
            delegate: RowLayout
            {
                required property var modelData
                width: caldavAccountsList.width
                implicitHeight: caldavAccountDetails.implicitHeight

                TapHandler
                {
                    acceptedButtons: Qt.RightButton
                    onTapped: function(eventPoint) { root.showAccountContext(modelData, parent, eventPoint.position.x, eventPoint.position.y) }
                }

                ColumnLayout
                {
                    id: caldavAccountDetails
                    Layout.fillWidth: true
                    spacing: Maui.Style.space.tiny

                    Label
                    {
                        Layout.fillWidth: true
                        text: modelData.url
                        elide: Text.ElideMiddle
                    }

                    Label
                    {
                        Layout.fillWidth: true
                        visible: modelData.username.length > 0
                        text: i18n("Username: %1", modelData.username)
                        color: Maui.Theme.disabledTextColor
                    }
                }

                ToolButton
                {
                    icon.name: "document-edit"
                    onClicked: root.editCalDavAccount(modelData)
                }

                ToolButton
                {
                    icon.name: "edit-delete"
                    onClicked: root.requestRemoveAccount(modelData)
                }
            }
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        }

        Button
        {
            Layout.fillWidth: true
            text: i18n("Add CalDAV account")
            onClicked: root.openAddCalDavAccount()
        }

        Maui.SectionHeader
        {
            Layout.fillWidth: true
            text1: i18n("iCal subscriptions")
            label1.font.weight: Font.Bold
            label2.visible: false
        }

        ListView
        {
            id: subscriptionsList
            visible: MauiCalendar.CalendarManager.subscriptions.length > 0
            Layout.fillWidth: true
            Layout.fillHeight: false
            implicitHeight: contentHeight
            model: MauiCalendar.CalendarManager.subscriptions
            delegate: RowLayout
            {
                required property string modelData
                width: subscriptionsList.width
                implicitHeight: subscriptionDetails.implicitHeight

                ColumnLayout
                {
                    id: subscriptionDetails
                    Layout.fillWidth: true
                    spacing: Maui.Style.space.tiny

                    Label
                    {
                        Layout.fillWidth: true
                        text: MauiCalendar.CalendarManager.subscriptionName(modelData)
                        elide: Text.ElideRight
                    }

                    Label
                    {
                        Layout.fillWidth: true
                        text: modelData
                        elide: Text.ElideMiddle
                        color: Maui.Theme.disabledTextColor
                    }
                }

                ToolButton
                {
                    icon.name: "edit-delete"
                    onClicked: root.requestRemoveSubscription(modelData)
                }
            }
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        }

        Button
        {
            Layout.fillWidth: true
            text: i18n("Subscribe to calendar")
            onClicked: root.openSubscriptionDialog()
        }
    }

    Maui.PopupPage
    {
        id: permissionsDialog
        property int collectionId: -1
        property var permissionEntries: []
        property string errorMessage: ""
        title: i18n("Calendar Permissions")
        hint: 1

        function openForCollection(id)
        {
            collectionId = id
            permissionEntries = []
            errorMessage = ""
            MauiCalendar.CalendarManager.loadCalDavPermissions(id)
            open()
        }

        function updateEntry(index, key, value)
        {
            const entries = permissionEntries.slice()
            const entry = Object.assign({}, entries[index])
            entry[key] = value
            entries[index] = entry
            permissionEntries = entries
        }

        function addEntry()
        {
            const entries = permissionEntries.slice()
            entries.push({principal: "", read: true, write: false, denied: []})
            permissionEntries = entries
        }

        actions: [
            Action { text: i18n("Cancel"); onTriggered: permissionsDialog.close() },
            Action
            {
                text: i18n("Save")
                Maui.Controls.status: Maui.Controls.Positive
                onTriggered:
                {
                    if (!MauiCalendar.CalendarManager.saveCalDavPermissions(permissionsDialog.permissionEntries))
                        permissionsDialog.errorMessage = i18n("The permission changes could not be sent to the CalDAV server.")
                }
            }
        ]

        Label
        {
            Layout.fillWidth: true
            visible: permissionsDialog.errorMessage.length > 0
            text: permissionsDialog.errorMessage
            color: Maui.Theme.negativeTextColor
            wrapMode: Text.WordWrap
        }

        ListView
        {
            id: permissionsList
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: contentHeight
            model: permissionsDialog.permissionEntries
            delegate: RowLayout
            {
                required property var modelData
                required property int index
                width: permissionsList.width

                Maui.TextField
                {
                    Layout.fillWidth: true
                    Maui.Controls.title: i18n("Principal")
                    text: modelData.principal
                    onEditingFinished: permissionsDialog.updateEntry(index, "principal", text)
                }

                CheckBox
                {
                    text: i18n("Read")
                    checked: modelData.read
                    onToggled: permissionsDialog.updateEntry(index, "read", checked)
                }

                CheckBox
                {
                    text: i18n("Write")
                    checked: modelData.write
                    onToggled: permissionsDialog.updateEntry(index, "write", checked)
                }

                ToolButton
                {
                    icon.name: "edit-delete"
                    onClicked:
                    {
                        const entries = permissionsDialog.permissionEntries.slice()
                        entries.splice(index, 1)
                        permissionsDialog.permissionEntries = entries
                    }
                }
            }
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        }

        Button
        {
            Layout.fillWidth: true
            text: i18n("Add principal")
            onClicked: permissionsDialog.addEntry()
        }
    }

    Connections
    {
        target: MauiCalendar.CalendarManager
        function onCalendarChanged()
        {
            root.refreshTasksRequested()
        }
        function onCaldavPermissionsChanged()
        {
            if (MauiCalendar.CalendarManager.caldavPermissionsCollectionId === permissionsDialog.collectionId)
                permissionsDialog.permissionEntries = MauiCalendar.CalendarManager.caldavPermissions
        }
        function onCaldavPermissionsError(message)
        {
            if (permissionsDialog.opened) permissionsDialog.errorMessage = message
        }
        function onCaldavPermissionsSaved()
        {
            if (permissionsDialog.opened) permissionsDialog.close()
        }
    }

    Connections
    {
        target: MauiCalendar.CalendarManager
        function onCaldavOAuthAuthorized() { caldavDialog.oauthMessage = i18n("Authorization completed. Save the account to continue.") }
        function onCaldavOAuthError(message) { caldavDialog.oauthMessage = message }
    }

    Loader
    {
        id: timeZoneLoader
        active: false

        sourceComponent: Repeater
        {
            model: MauiCalendar.TimeZoneListModel {}

            delegate: Item
            {
                Component.onCompleted: root.registerTimeZone(model.id, model.display)
            }
        }
    }

    Maui.PopupPage
    {
        id: syncConflictDialog
        property string conflictUid: ""
        property string conflictMessage: ""
        title: i18n("Calendar Sync Conflict")
        hint: 1
        actions: [
            Action
            {
                text: i18n("Use remote")
                onTriggered: { MauiCalendar.CalendarManager.resolveSyncConflict(syncConflictDialog.conflictUid, false); close() }
            },
            Action
            {
                text: i18n("Keep local")
                Maui.Controls.status: Maui.Controls.Positive
                onTriggered: { MauiCalendar.CalendarManager.resolveSyncConflict(syncConflictDialog.conflictUid, true); close() }
            }
        ]

        Label
        {
            Layout.fillWidth: true
            text: syncConflictDialog.conflictMessage
            wrapMode: Text.WordWrap
        }
    }

    Connections
    {
        target: MauiCalendar.CalendarManager
        function onSyncConflict(uid)
        {
            syncConflictDialog.conflictUid = uid
            syncConflictDialog.conflictMessage = uid.length > 0 ? i18n("The event \"%1\" changed remotely. Choose which copy to keep.", uid) : i18n("The remote calendar changed while this calendar was being synchronized. Choose which copy to keep.")
            syncConflictDialog.open()
        }
    }

    Loader
    {
        id: eventEditorLoader
        active: false

        sourceComponent: Maui.PopupPage
        {
            id: eventDialog
            parent: root
            property bool editing: false
            property bool allDayChoiceMade: false
            property bool advancedOptionsEnabled: false
            property bool attendeeEntryExpanded: false
            property string selectedTimeZoneRegion: ""
            property var occurrenceStart: null
            readonly property var quickReminderValues: [0, 5, 10, 15, 30, 60, 1440]
            readonly property var quickReminderLabels: [i18n("No Reminder"), i18n("5 Minutes Before"), i18n("10 Minutes Before"), i18n("15 Minutes Before"), i18n("30 Minutes Before"), i18n("1 Hour Before"), i18n("1 Day Before"), i18n("Custom")]
            title: editing ? i18n("Edit Event") : i18n("Add Event")
            header: Maui.DialogHeader
            {
                width: parent ? parent.width : implicitWidth
                title: eventDialog.title
                onCloseRequested: eventDialog.close()
            }
            hint: 1
            maxWidth: Maui.Style.units.gridUnit * (Maui.Handy.isMobile ? 22 : 40)
            persistent: true
            spacing: Maui.Style.space.medium

            onAboutToShow: timeZoneLoader.active = true

            onOpened:
            {
                root.syncTimeZoneSelectors(eventIncidence, eventDialog)
                _eventTitleField.forceActiveFocus()
            }

            function openNew(date)
            {
                editing = false
                allDayChoiceMade = false
                advancedOptionsEnabled = false
                attendeeEntryExpanded = false
                eventIncidence.setNewEvent()
                eventIncidence.eventStatus = 2
                eventIncidence.allDay = false
                _attendeeNameField.text = ""
                _attendeeEmailField.text = ""
                occurrenceStart = null
                eventIncidence.setIncidenceStartDate(date.getDate(), date.getMonth() + 1, date.getFullYear())
                open()
            }

            function openNewAt(date)
            {
                openNew(date)
                eventIncidence.allDay = false
                eventIncidence.setIncidenceStartTime(date.getHours(), date.getMinutes())
            }

            function openExisting(incidence, occurrence)
            {
                if (!incidence)
                    return
                editing = true
                occurrenceStart = occurrence || null
                eventIncidence.incidencePtr = incidence
                eventIncidence.triggerEditMode()
                attendeeEntryExpanded = false
                const reminders = eventIncidence.reminders
                const simpleReminderValues = [5, 10, 15, 30, 60, 1440]
                const hasAdvancedReminders = reminders.length > 1 || (reminders.length === 1 && (reminders[0].absolute || simpleReminderValues.indexOf(reminders[0].minutes) < 0))
                advancedOptionsEnabled = eventIncidence.attendees.length > 0 || eventIncidence.eventStatus !== 2 || eventIncidence.recurrenceData.frequency > 0 || hasAdvancedReminders
                _attendeeNameField.text = ""
                _attendeeEmailField.text = ""
                if (occurrenceStart !== null) eventIncidence.setIncidenceStart(occurrenceStart, true)
                open()
            }

            property Action cancelAction: Action
            {
                text: i18n("Cancel")
                onTriggered: eventDialog.close()
            }

            property Action deleteAction: Action
            {
                text: i18n("Delete")
                Maui.Controls.status: Maui.Controls.Negative
                enabled: !MauiCalendar.CalendarManager.isCollectionReadOnly(eventIncidence.collectionId)
                onTriggered:
                {
                    deleteConfirmation.pendingKind = eventDialog.occurrenceStart !== null && eventIncidence.recurrenceData.frequency > 0 ? "occurrence" : "event"
                    deleteConfirmation.incidence = eventIncidence.originalIncidencePtr
                    deleteConfirmation.occurrence = eventDialog.occurrenceStart
                    deleteConfirmation.open()
                }
            }

            property Action saveAction: Action
            {
                text: eventDialog.editing ? i18n("Save") : i18n("Create")
                Maui.Controls.status: Maui.Controls.Positive
                enabled: eventIncidence.summary.trim().length > 0 && (eventIncidence.allDay ? Qt.formatDate(eventIncidence.incidenceEnd, "yyyyMMdd") >= Qt.formatDate(eventIncidence.incidenceStart, "yyyyMMdd") : eventIncidence.incidenceEnd > eventIncidence.incidenceStart) && !MauiCalendar.CalendarManager.isCollectionReadOnly(eventIncidence.collectionId)
                onTriggered:
                {
                    if (!eventDialog.editing && !eventDialog.allDayChoiceMade)
                        eventIncidence.allDay = false
                    if (eventDialog.editing)
                    {
                        if (eventDialog.occurrenceStart !== null)
                            MauiCalendar.CalendarManager.editIncidence(eventIncidence, eventDialog.occurrenceStart)
                        else
                            MauiCalendar.CalendarManager.editIncidence(eventIncidence)
                    }
                    else
                    {
                        if (MauiCalendar.Filter.collectionIds.includes(String(eventIncidence.collectionId)))
                            MauiCalendar.Filter.toggleCollection(eventIncidence.collectionId)
                        MauiCalendar.CalendarManager.addIncidence(eventIncidence)
                        if (root.currentView === 0)
                        {
                            root.selectDateRequested(eventIncidence.incidenceStart)
                            root.selectViewRequested(1)
                        }
                    }
                    eventDialog.close()
                }
            }

            property list<Action> eventActions: {
                const actions = [cancelAction]
                if (eventDialog.editing)
                    actions.push(deleteAction)
                actions.push(saveAction)
                return actions
            }

            actions: eventActions
            actionBar.columns: Math.min(3, eventDialog.actions.length)
            actionBar.rows: Math.ceil(eventDialog.actions.length / actionBar.columns)
            actionBar.Layout.topMargin: Maui.Style.space.big

            MauiCalendar.IncidenceWrapper
            {
                id: eventIncidence
            }

            Maui.TextField
            {
                id: _eventTitleField
                Layout.fillWidth: true
                Maui.Controls.title: i18n("Event title")
                Maui.Controls.subtitle: eventIncidence.summary.trim().length === 0 ? i18n("Event title cannot be empty.") : ""
                Maui.Controls.status: eventIncidence.summary.trim().length === 0 ? Maui.Controls.Negative : Maui.Controls.Normal
                text: eventIncidence.summary
                onTextEdited: eventIncidence.summary = text
                onAccepted: eventIncidence.summary = text
            }

            Maui.FlexSectionItem
            {
                Layout.fillWidth: true
                label1.text: i18n("All day")
                label2.text: i18n("The event lasts the entire day.")

                template.content: Switch
                {
                    id: _allDaySwitch
                    checked: eventIncidence.allDay
                    onClicked:
                    {
                        eventDialog.allDayChoiceMade = true
                        if (!checked)
                            eventIncidence.setIncidenceTimeToNearestQuarterHour()
                        eventIncidence.allDay = checked
                    }
                }
            }


            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true

                GridLayout
                {
                    Layout.fillWidth: true
                    columns: Maui.Handy.isMobile ? 1 : 2
                    columnSpacing: Maui.Style.space.medium
                    rowSpacing: Maui.Style.space.small

                    ColumnLayout
                    {
                        Layout.fillWidth: true
                        Label { text: i18n("Date start") }
                        MauiCalendar.DateComboBox
                        {
                            id: _startDateComboBox
                            Layout.fillWidth: true
                            displayText: eventIncidence.incidenceStartDateDisplay
                            selectedDate: eventIncidence.incidenceStart
                            onDatePicked: function(date) { eventIncidence.setIncidenceStartDate(date.getDate(), date.getMonth() + 1, date.getFullYear()) }
                        }
                        MauiCalendar.TimeComboBox
                        {
                            id: _startTimeComboBox
                            Layout.fillWidth: true
                            visible: !_allDaySwitch.checked
                            timeZoneOffset: eventIncidence.startTimeZoneUTCOffsetMins
                            displayText: eventIncidence.incidenceStartTimeDisplay
                            selectedTime: eventIncidence.incidenceStart
                            onTimePicked: function(time) { eventIncidence.setIncidenceStartTime(time.getHours(), time.getMinutes()) }
                        }
                    }

                    ColumnLayout
                    {
                        Layout.fillWidth: true
                        Label { text: i18n("Date end") }
                        MauiCalendar.DateComboBox
                        {
                            id: _endDateComboBox
                            Layout.fillWidth: true
                            displayText: eventIncidence.incidenceEndDateDisplay
                            selectedDate: eventIncidence.incidenceEnd
                            onDatePicked: function(date) { eventIncidence.setIncidenceEndDate(date.getDate(), date.getMonth() + 1, date.getFullYear()) }
                        }
                        MauiCalendar.TimeComboBox
                        {
                            id: _endTimeComboBox
                            Layout.fillWidth: true
                            visible: !_allDaySwitch.checked
                            timeZoneOffset: eventIncidence.endTimeZoneUTCOffsetMins
                            displayText: eventIncidence.incidenceEndTimeDisplay
                            selectedTime: eventIncidence.incidenceEnd
                            onTimePicked: function(time) { eventIncidence.setIncidenceEndTime(time.getHours(), time.getMinutes()) }
                        }
                    }
                }
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Calendar")

                ComboBox
                {
                    id: _calendarComboBox
                    Layout.fillWidth: true
                    model: MauiCalendar.CalendarManager.collections
                    textRole: "display"
                    valueRole: "collectionId"
                    currentIndex: _calendarComboBox.indexOfValue(eventIncidence.collectionId)
                    onActivated: eventIncidence.collectionId = currentValue
                }
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Color")

                ComboBox
                {
                    Layout.fillWidth: true
                    model: root.itemColorOptions
                    textRole: "label"
                    valueRole: "value"
                    currentIndex: Math.max(0, root.itemColorOptions.findIndex(option => option.value === eventIncidence.itemColor))
                    onActivated: eventIncidence.itemColor = currentValue
                }
            }

            Maui.TextField
            {
                id: _eventLocationField
                Layout.fillWidth: true
                Maui.Controls.title: i18n("Location")
                text: eventIncidence.location
                onTextEdited: eventIncidence.location = text
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                visible: !eventDialog.advancedOptionsEnabled
                label1.text: i18n("Reminder")

                ComboBox
                {
                    Layout.fillWidth: true
                    model: eventDialog.quickReminderLabels
                    currentIndex: {
                        const reminders = eventIncidence.reminders
                        if (reminders.length === 0)
                            return 0
                        if (reminders.length !== 1 || reminders[0].absolute)
                            return eventDialog.quickReminderLabels.length - 1
                        const position = eventDialog.quickReminderValues.indexOf(reminders[0].minutes)
                        return position > 0 ? position : eventDialog.quickReminderLabels.length - 1
                    }
                    onActivated: function(index)
                    {
                        if (index === eventDialog.quickReminderLabels.length - 1)
                            eventDialog.advancedOptionsEnabled = true
                        else
                            eventIncidence.setReminderMinutes(eventDialog.quickReminderValues[index])
                    }
                }
            }

            Maui.TextField
            {
                id: _eventDescriptionField
                Layout.fillWidth: true
                Maui.Controls.title: i18n("Description")
                text: eventIncidence.description
                onTextEdited: eventIncidence.description = text
            }

            Maui.FlexSectionItem
            {
                Layout.fillWidth: true
                label1.text: i18n("Show advanced options")
                label2.text: i18n("Configure additional event options.")
                label2.wrapMode: Text.Wrap

                template.content: Switch
                {
                    checked: eventDialog.advancedOptionsEnabled
                    onToggled: eventDialog.advancedOptionsEnabled = checked
                }
            }

            Maui.SectionItem
            {
                visible: eventDialog.advancedOptionsEnabled
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Status")

                ComboBox
                {
                    Layout.fillWidth: true
                    model: [i18n("None"), i18n("Tentative"), i18n("Confirmed")]
                    currentIndex: eventIncidence.eventStatus
                    onActivated: eventIncidence.eventStatus = currentIndex
                }
            }

            Maui.SectionItem
            {
                visible: eventDialog.advancedOptionsEnabled
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Attendees")

                Repeater
                {
                    model: eventIncidence.attendees

                    delegate: RowLayout
                    {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true

                        ColumnLayout
                        {
                            Layout.fillWidth: true
                            Label { text: modelData.fullName.length > 0 ? modelData.fullName : modelData.name }
                            Label { text: modelData.email; color: Qt.alpha(Maui.Theme.textColor, 0.72) }
                            Label { text: modelData.status; color: Qt.alpha(Maui.Theme.textColor, 0.72) }
                        }

                        ComboBox
                        {
                            model: [i18n("Required"), i18n("Optional"), i18n("Non participant"), i18n("Chairperson")]
                            property var roleKeys: ["required", "optional", "nonparticipant", "chair"]
                            currentIndex: Math.max(0, roleKeys.indexOf(modelData.role))
                            onActivated: function(selection) { eventIncidence.setAttendeeRole(index, roleKeys[selection]) }
                        }

                        ToolButton
                        {
                            icon.name: "edit-delete"
                            onClicked: eventIncidence.removeAttendee(index)
                        }
                    }
                }

                Maui.TextField
                {
                    id: _attendeeNameField
                    Layout.fillWidth: true
                    visible: eventDialog.attendeeEntryExpanded
                    Maui.Controls.title: i18n("Name")
                }

                Maui.TextField
                {
                    id: _attendeeEmailField
                    Layout.fillWidth: true
                    visible: eventDialog.attendeeEntryExpanded
                    Maui.Controls.title: i18n("Email")
                    inputMethodHints: Qt.ImhEmailCharactersOnly
                }

                RowLayout
                {
                    Layout.fillWidth: true

                    Button
                    {
                        Layout.fillWidth: true
                        visible: eventDialog.attendeeEntryExpanded
                        text: i18n("Add Guest")
                        enabled: _attendeeEmailField.text.trim().length > 0
                        onClicked:
                        {
                            eventIncidence.addAttendee(_attendeeNameField.text, _attendeeEmailField.text)
                            _attendeeNameField.text = ""
                            _attendeeEmailField.text = ""
                        }
                    }

                    Button
                    {
                        Layout.fillWidth: true
                        visible: eventDialog.attendeeEntryExpanded
                        text: i18n("Cancel")
                        onClicked:
                        {
                            eventDialog.attendeeEntryExpanded = false
                            _attendeeNameField.text = ""
                            _attendeeEmailField.text = ""
                        }
                    }

                    Button
                    {
                        Layout.fillWidth: true
                        visible: !eventDialog.attendeeEntryExpanded
                        text: i18n("Add Guests")
                        onClicked:
                        {
                            eventDialog.attendeeEntryExpanded = true
                            _attendeeNameField.forceActiveFocus()
                        }
                    }
                }
            }

            Maui.SectionItem
            {
                visible: eventDialog.advancedOptionsEnabled
                id: _recurrenceSection
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Repeat")

                ComboBox
                {
                    id: _recurrenceComboBox
                    Layout.fillWidth: true
                    currentIndex: {
                        const data = eventIncidence.recurrenceData
                        if (!data || data.frequency <= 0) return 0
                        return data.type >= 1 && data.type <= 4 ? data.type : 0
                    }
                    model: [i18n("Does not repeat"), i18n("Daily"), i18n("Weekly"), i18n("Monthly"), i18n("Yearly")]
                    onActivated: function(index)
                    {
                        if (index === 0)
                            eventIncidence.clearRecurrences()
                        else
                            eventIncidence.setRegularRecurrence(index - 1, 1)
                    }
                }

                Flow
                {
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex === 2
                    spacing: Maui.Style.space.small

                    Repeater
                    {
                        model: [i18n("Mon"), i18n("Tue"), i18n("Wed"), i18n("Thu"), i18n("Fri"), i18n("Sat"), i18n("Sun")]
                        delegate: CheckBox
                        {
                            required property string modelData
                            required property int index
                            text: modelData
                            checked: eventIncidence.recurrenceData.weekdays[index] === true
                            onToggled:
                            {
                                const weekdays = []
                                for (let day = 0; day < 7; ++day) weekdays.push(day === index ? checked : eventIncidence.recurrenceData.weekdays[day] === true)
                                eventIncidence.setRecurrenceDataItem("weekdays", weekdays)
                            }
                        }
                    }
                }

                ComboBox
                {
                    id: _monthlyRuleComboBox
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex === 3
                    model: [i18n("Day of month"), i18n("Weekday position")]
                }

                SpinBox
                {
                    id: _monthlyDaySpinBox
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex === 3 && _monthlyRuleComboBox.currentIndex === 0
                    from: 1
                    to: 31
                    value: eventIncidence.incidenceStart.getDate()
                    onValueModified: eventIncidence.setRecurrenceDataItem("monthDays", [value])
                }

                ComboBox
                {
                    id: _monthlyWeekdayComboBox
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex === 3 && _monthlyRuleComboBox.currentIndex === 1
                    model: [i18n("Monday"), i18n("Tuesday"), i18n("Wednesday"), i18n("Thursday"), i18n("Friday"), i18n("Saturday"), i18n("Sunday")]
                }

                SpinBox
                {
                    id: _monthlyPositionSpinBox
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex === 3 && _monthlyRuleComboBox.currentIndex === 1
                    from: -5
                    to: 5
                    value: 1
                    onValueModified: { if (value === 0) value = 1; eventIncidence.setMonthlyPositionRecurrence(value, _monthlyWeekdayComboBox.currentIndex) }
                }

                Maui.TextField
                {
                    id: _recurrenceIntervalField
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex > 0
                    Maui.Controls.title: i18n("Repeat every")
                    text: eventIncidence.recurrenceData.frequency > 0 ? String(eventIncidence.recurrenceData.frequency) : "1"
                    inputMethodHints: Qt.ImhDigitsOnly
                    onTextEdited: {
                        const frequency = Number(text)
                        if (Number.isInteger(frequency) && frequency > 0)
                            eventIncidence.setRecurrenceDataItem("frequency", frequency)
                    }
                }

                ComboBox
                {
                    id: _recurrenceEndModeComboBox
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex > 0
                    currentIndex: {
                        const data = eventIncidence.recurrenceData
                        if (data && data.duration > 0) return 1
                        if (data && data.duration === 0) return 2
                        return 0
                    }
                    model: [i18n("Never"), i18n("After occurrences"), i18n("On date")]
                    onActivated: function(index)
                    {
                        if (index === 0)
                            eventIncidence.clearRecurrenceEnd()
                        else if (index === 1)
                            eventIncidence.setRecurrenceOccurrences(_recurrenceCountSpinBox.value)
                        else
                            eventIncidence.setRecurrenceEndDate(_recurrenceEndDateComboBox.selectedDate)
                    }
                }

                SpinBox
                {
                    id: _recurrenceCountSpinBox
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex > 0 && _recurrenceEndModeComboBox.currentIndex === 1
                    from: 1
                    to: 9999
                    value: eventIncidence.recurrenceData.duration > 0 ? eventIncidence.recurrenceData.duration : 10
                    onValueModified: eventIncidence.setRecurrenceOccurrences(value)
                }

                MauiCalendar.DateComboBox
                {
                    id: _recurrenceEndDateComboBox
                    Layout.fillWidth: true
                    visible: _recurrenceComboBox.currentIndex > 0 && _recurrenceEndModeComboBox.currentIndex === 2
                    displayText: Qt.formatDate(selectedDate, "dd/MM/yyyy")
                    selectedDate: eventIncidence.recurrenceData.endDateTime
                    onDatePicked: function(date) { eventIncidence.setRecurrenceEndDate(date) }
                }

                MauiCalendar.RecurrenceExceptionsModel
                {
                    id: _recurrenceExceptionsModel
                    incidencePtr: eventIncidence.incidencePtr
                }

                ListView
                {
                    id: _recurrenceExceptionsList
                    Layout.fillWidth: true
                    implicitHeight: contentHeight
                    visible: count > 0
                    model: _recurrenceExceptionsModel
                    delegate: RowLayout
                    {
                        required property var date
                        width: _recurrenceExceptionsList.width

                        Label
                        {
                            Layout.fillWidth: true
                            text: Qt.formatDate(date, "dd/MM/yyyy")
                        }

                        ToolButton
                        {
                            icon.name: "edit-delete"
                            onClicked: _recurrenceExceptionsModel.deleteExceptionDateTime(date)
                        }
                    }
                }

                Button
                {
                    Layout.fillWidth: true
                    visible: eventIncidence.recurrenceData.frequency > 0
                    text: i18n("Exclude start date")
                    onClicked: _recurrenceExceptionsModel.addExceptionDateTime(eventIncidence.incidenceStart)
                }
            }

            Maui.SectionItem
            {
                visible: eventDialog.advancedOptionsEnabled
                id: _reminderSection
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Reminders")

                Repeater
                {
                    model: eventIncidence.reminders

                    delegate: ColumnLayout
                    {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true

                        RowLayout
                        {
                            Layout.fillWidth: true

                            ComboBox
                            {
                                Layout.fillWidth: true
                                model: [i18n("Before event"), i18n("At a specific time")]
                                currentIndex: modelData.absolute ? 1 : 0
                                onActivated: function(selection)
                                {
                                    if (selection === 0)
                                        eventIncidence.setReminderMinutesAt(index, modelData.minutes > 0 ? modelData.minutes : 10)
                                    else
                                        eventIncidence.setReminderTimeAt(index, modelData.time && modelData.time.getTime() > 0 ? modelData.time : eventIncidence.incidenceStart)
                                }
                            }

                            ComboBox
                            {
                                Layout.fillWidth: true
                                visible: !modelData.absolute
                                model: [i18n("5 minutes before"), i18n("10 minutes before"), i18n("15 minutes before"), i18n("30 minutes before"), i18n("1 hour before"), i18n("1 day before")]
                                property var reminderMinutes: [5, 10, 15, 30, 60, 1440]
                                currentIndex: {
                                    const position = reminderMinutes.indexOf(modelData.minutes)
                                    return position >= 0 ? position : 1
                                }
                                onActivated: function(selection) { eventIncidence.setReminderMinutesAt(index, reminderMinutes[selection]) }
                            }

                            ToolButton
                            {
                                icon.name: "edit-delete"
                                onClicked: eventIncidence.removeReminderAt(index)
                            }
                        }

                        RowLayout
                        {
                            Layout.fillWidth: true
                            visible: modelData.absolute

                            MauiCalendar.DateComboBox
                            {
                                Layout.fillWidth: true
                                displayText: modelData.time && modelData.time.getTime() > 0 ? Qt.formatDate(modelData.time, "dd/MM/yyyy") : ""
                                selectedDate: modelData.time
                                onDatePicked: function(date)
                                {
                                    const current = modelData.time && modelData.time.getTime() > 0 ? modelData.time : eventIncidence.incidenceStart
                                    eventIncidence.setReminderTimeAt(index, new Date(date.getFullYear(), date.getMonth(), date.getDate(), current.getHours(), current.getMinutes()))
                                }
                            }

                            MauiCalendar.TimeComboBox
                            {
                                Layout.fillWidth: true
                                visible: !_allDaySwitch.checked
                                timeZoneOffset: eventIncidence.startTimeZoneUTCOffsetMins
                                displayText: modelData.time && modelData.time.getTime() > 0 ? Qt.formatTime(modelData.time, "HH:mm") : ""
                                selectedTime: modelData.time
                                onTimePicked: function(time)
                                {
                                    const current = modelData.time && modelData.time.getTime() > 0 ? modelData.time : eventIncidence.incidenceStart
                                    eventIncidence.setReminderTimeAt(index, new Date(current.getFullYear(), current.getMonth(), current.getDate(), time.getHours(), time.getMinutes()))
                                }
                            }
                        }
                    }
                }

                Button
                {
                    Layout.fillWidth: true
                    text: i18n("Add reminder")
                    onClicked: eventIncidence.addReminderMinutes(10)
                }
            }

            Maui.SectionItem
            {
                visible: eventDialog.advancedOptionsEnabled
                id: _timeZoneSection
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Time zone")

                GridLayout
                {
                    Layout.fillWidth: true
                    columns: Maui.Handy.isMobile ? 1 : 2
                    columnSpacing: Maui.Style.space.medium
                    rowSpacing: Maui.Style.space.small

                    ColumnLayout
                    {
                        Layout.fillWidth: true
                        Label { text: i18n("Region") }
                        ComboBox
                        {
                            id: _timeZoneRegionComboBox
                            Layout.fillWidth: true
                            model: root.timeZoneRegions
                            currentIndex: root.timeZoneRegions.indexOf(eventDialog.selectedTimeZoneRegion)
                            onActivated: function(index)
                            {
                                const region = root.timeZoneRegions[index]
                                eventDialog.selectedTimeZoneRegion = region
                                root.updateTimeZoneCities(region)
                                if (root.timeZoneCities.length > 0)
                                    eventIncidence.timeZone = root.timeZoneCities[0].id
                            }
                            popup.implicitHeight: popup.contentItem ? Math.min(popup.contentItem.contentHeight + popup.topPadding + popup.bottomPadding, root.availableHeight * 0.5) : 0
                        }
                    }

                    ColumnLayout
                    {
                        Layout.fillWidth: true
                        Label { text: i18n("City") }
                        ComboBox
                        {
                            id: _timeZoneCityComboBox
                            Layout.fillWidth: true
                            model: root.timeZoneCities
                            textRole: "city"
                            valueRole: "id"
                            currentIndex: root.timeZoneCities.findIndex(function(option) { return option.id === String(eventIncidence.timeZone) })
                            onActivated: function(index)
                            {
                                const timeZone = currentValue
                                if (timeZone !== undefined && timeZone !== null && String(timeZone).length > 0)
                                    eventIncidence.timeZone = timeZone
                            }
                            popup.implicitHeight: popup.contentItem ? Math.min(popup.contentItem.contentHeight + popup.topPadding + popup.bottomPadding, root.availableHeight * 0.5) : 0
                        }
                    }
                }
            }
        }
    }

    MauiCalendar.IncidenceWrapper
    {
        id: eventPreviewIncidence
    }

    MauiCalendar.IncidenceWrapper
    {
        id: taskPreviewIncidence
    }

    Maui.InfoDialog
    {
        id: taskDetailsDialog
        Binding
        {
            target: taskDetailsDialog.footer.contentItem
            property: "layoutDirection"
            value: Qt.RightToLeft
        }
        padding: 0
        spacing: Maui.Style.space.small
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        Binding
        {
            target: taskDetailsDialog.contentItem
            property: "rightPadding"
            value: Maui.Style.contentMargins + taskDetailsDialog.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: taskDetailsDialog.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }
        property var incidence: null
        title: taskPreviewIncidence.summary.length > 0 ? taskPreviewIncidence.summary : i18n("Task Details")
        message: root.taskPreviewMessage()
        standardButtons: Dialog.Close | Dialog.Apply

        Component.onCompleted: standardButton(Dialog.Apply).text = i18n("Edit task")

        onApplied:
        {
            const incidenceToEdit = incidence
            close()
            root.openExistingTask(incidenceToEdit)
        }
    }

    Maui.InfoDialog
    {
        id: eventDetailsDialog
        padding: 0
        spacing: Maui.Style.space.small
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        Binding
        {
            target: eventDetailsDialog.contentItem
            property: "rightPadding"
            value: Maui.Style.contentMargins + eventDetailsDialog.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: eventDetailsDialog.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }
        property var incidence: null
        property var occurrence: null
        title: eventPreviewIncidence.summary.length > 0 ? eventPreviewIncidence.summary : i18n("Event Details")
        message: root.eventPreviewMessage()
        standardButtons: Dialog.Discard | Dialog.Apply

        Component.onCompleted:
        {
            standardButton(Dialog.Discard).text = i18n("Delete")
            standardButton(Dialog.Apply).text = i18n("Edit event")
        }

        onDiscarded:
        {
            deleteConfirmation.pendingKind = occurrence !== null && eventPreviewIncidence.recurrenceData.frequency > 0 ? "occurrence" : "event"
            deleteConfirmation.incidence = incidence
            deleteConfirmation.occurrence = occurrence
            deleteConfirmation.open()
        }

        onApplied:
        {
            const incidenceToEdit = incidence
            const occurrenceToEdit = occurrence
            close()
            root.openExistingEvent(incidenceToEdit, occurrenceToEdit)
        }
    }

    Loader
    {
        id: taskEditorLoader
        active: false

        sourceComponent: Maui.PopupPage
        {
            id: taskDialog
            parent: root
            property bool editing: false
            title: editing ? i18n("Edit Task") : i18n("New Task")
            header: Maui.DialogHeader
            {
                width: parent ? parent.width : implicitWidth
                title: taskDialog.title
                onCloseRequested: taskDialog.close()
            }
            hint: 1
            maxWidth: Maui.Style.units.gridUnit * 22
            persistent: true
            spacing: Maui.Style.space.medium

            function openNew(date)
            {
                editing = false
                taskIncidence.setNewTodo()
                taskIncidence.allDay = true
                const selected = new Date(date.getFullYear(), date.getMonth(), date.getDate())
                taskIncidence.incidenceStart = selected
                taskIncidence.incidenceEnd = selected
                taskIncidence.collectionId = 0
                open()
            }

            function openExisting(incidence)
            {
                if (!incidence) return
                editing = true
                taskIncidence.incidencePtr = incidence
                taskIncidence.triggerEditMode()
                open()
            }

            property Action cancelAction: Action
            {
                text: i18n("Cancel")
                onTriggered: taskDialog.close()
            }

            property Action saveAction: Action
            {
                text: taskDialog.editing ? i18n("Save") : i18n("Create task")
                Maui.Controls.status: Maui.Controls.Positive
                enabled: {
                    const start = taskIncidence.incidenceStart
                    const end = taskIncidence.incidenceEnd
                    const hasStart = start && start.getTime() >= 0
                    const hasEnd = end && end.getTime() >= 0
                    const validRange = !hasStart || !hasEnd || (taskIncidence.allDay ? start.toDateString() === end.toDateString() : end >= start)
                    return taskIncidence.summary.trim().length > 0 && validRange && !MauiCalendar.CalendarManager.isCollectionReadOnly(taskIncidence.collectionId)
                }
                onTriggered:
                {
                    if (taskDialog.editing)
                        MauiCalendar.CalendarManager.editIncidence(taskIncidence)
                    else
                        MauiCalendar.CalendarManager.addIncidence(taskIncidence)
                    taskDialog.close()
                }
            }

            actions: [cancelAction, saveAction]

            MauiCalendar.IncidenceWrapper
            {
                id: taskIncidence
            }

            Maui.TextField
            {
                id: taskTitleField
                Layout.fillWidth: true
                Maui.Controls.title: i18n("Task title")
                text: taskIncidence.summary
                onTextEdited: taskIncidence.summary = text
                onAccepted: taskIncidence.summary = text
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Calendar")

                ComboBox
                {
                    id: taskCalendarComboBox
                    Layout.fillWidth: true
                    model: MauiCalendar.CalendarManager.collections
                    textRole: "display"
                    valueRole: "collectionId"
                    currentIndex: taskCalendarComboBox.indexOfValue(taskIncidence.collectionId)
                    onActivated: taskIncidence.collectionId = currentValue
                }
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Color")

                ComboBox
                {
                    Layout.fillWidth: true
                    model: root.itemColorOptions
                    textRole: "label"
                    valueRole: "value"
                    currentIndex: Math.max(0, root.itemColorOptions.findIndex(option => option.value === taskIncidence.itemColor))
                    onActivated: taskIncidence.itemColor = currentValue
                }
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Start date")

                RowLayout
                {
                    MauiCalendar.DateComboBox
                    {
                        Layout.fillWidth: true
                        displayText: taskIncidence.incidenceStartDateDisplay
                        selectedDate: taskIncidence.incidenceStart
                        onDatePicked: function(date) { taskIncidence.setIncidenceStartDate(date.getDate(), date.getMonth() + 1, date.getFullYear()) }
                    }

                    ToolButton
                    {
                        icon.name: "edit-clear-all"
                        ToolTip.text: i18n("Clear start date")
                        onClicked: {
                            const due = taskIncidence.incidenceEnd
                            taskIncidence.incidenceStart = new Date(NaN)
                            if (due && due.getTime() >= 0) taskIncidence.incidenceEnd = due
                        }
                    }
                }
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Due date")

                RowLayout
                {
                    MauiCalendar.DateComboBox
                    {
                        Layout.fillWidth: true
                        displayText: taskIncidence.incidenceEndDateDisplay
                        selectedDate: taskIncidence.incidenceEnd
                        onDatePicked: function(date) { taskIncidence.setIncidenceEndDate(date.getDate(), date.getMonth() + 1, date.getFullYear()) }
                    }

                    ToolButton
                    {
                        icon.name: "edit-clear-all"
                        ToolTip.text: i18n("Clear due date")
                        onClicked: taskIncidence.incidenceEnd = new Date(NaN)
                    }
                }
            }

            CheckBox
            {
                text: i18n("All day")
                enabled: !taskIncidence.todoCompleted && ((taskIncidence.incidenceStart && taskIncidence.incidenceStart.getTime() >= 0) || (taskIncidence.incidenceEnd && taskIncidence.incidenceEnd.getTime() >= 0))
                checked: taskIncidence.allDay
                onToggled: taskIncidence.allDay = checked
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Start time")
                enabled: taskIncidence.incidenceStart && taskIncidence.incidenceStart.getTime() >= 0 && !taskIncidence.allDay

                MauiCalendar.TimeComboBox
                {
                    Layout.fillWidth: true
                    timeZoneOffset: taskIncidence.startTimeZoneUTCOffsetMins
                    selectedTime: taskIncidence.incidenceStart
                    onTimePicked: function(time) { taskIncidence.setIncidenceStartTime(time.getHours(), time.getMinutes()) }
                }
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Due time")
                enabled: taskIncidence.incidenceEnd && taskIncidence.incidenceEnd.getTime() >= 0 && !taskIncidence.allDay

                MauiCalendar.TimeComboBox
                {
                    Layout.fillWidth: true
                    timeZoneOffset: taskIncidence.endTimeZoneUTCOffsetMins
                    selectedTime: taskIncidence.incidenceEnd
                    onTimePicked: function(time) { taskIncidence.setIncidenceEndTime(time.getHours(), time.getMinutes()) }
                }
            }

            Label
            {
                Layout.fillWidth: true
                visible: taskIncidence.incidenceStart && taskIncidence.incidenceStart.getTime() >= 0 && taskIncidence.incidenceEnd && taskIncidence.incidenceEnd.getTime() >= 0 && (taskIncidence.allDay ? taskIncidence.incidenceStart.toDateString() !== taskIncidence.incidenceEnd.toDateString() : taskIncidence.incidenceEnd < taskIncidence.incidenceStart)
                text: taskIncidence.allDay ? i18n("For an all-day task, the start and due dates must match.") : i18n("The due date and time must not be earlier than the start.")
                color: Maui.Theme.negativeTextColor
                wrapMode: Text.WordWrap
            }

            Maui.TextField
            {
                Layout.fillWidth: true
                Maui.Controls.title: i18n("Location")
                text: taskIncidence.location
                onTextEdited: taskIncidence.location = text
            }

            Maui.TextField
            {
                Layout.fillWidth: true
                Maui.Controls.title: i18n("Notes")
                text: taskIncidence.description
                onTextEdited: taskIncidence.description = text
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Reminders")
                enabled: taskIncidence.incidenceStart && taskIncidence.incidenceStart.getTime() >= 0 && !taskIncidence.todoCompleted

                Repeater
                {
                    model: taskIncidence.reminders

                    delegate: ColumnLayout
                    {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true

                        RowLayout
                        {
                            Layout.fillWidth: true

                            ComboBox
                            {
                                Layout.fillWidth: true
                                model: [i18n("Before task"), i18n("At a specific time")]
                                currentIndex: modelData.absolute ? 1 : 0
                                onActivated: function(selection)
                                {
                                    if (selection === 0)
                                        taskIncidence.setReminderMinutesAt(index, modelData.minutes > 0 ? modelData.minutes : 10)
                                    else
                                        taskIncidence.setReminderTimeAt(index, modelData.time && modelData.time.getTime() > 0 ? modelData.time : taskIncidence.incidenceStart)
                                }
                            }

                            ComboBox
                            {
                                Layout.fillWidth: true
                                visible: !modelData.absolute
                                model: [i18n("5 minutes before"), i18n("10 minutes before"), i18n("15 minutes before"), i18n("30 minutes before"), i18n("1 hour before"), i18n("1 day before")]
                                property var reminderMinutes: [5, 10, 15, 30, 60, 1440]
                                currentIndex: {
                                    const position = reminderMinutes.indexOf(modelData.minutes)
                                    return position >= 0 ? position : 1
                                }
                                onActivated: function(selection) { taskIncidence.setReminderMinutesAt(index, reminderMinutes[selection]) }
                            }

                            ToolButton
                            {
                                icon.name: "edit-delete"
                                onClicked: taskIncidence.removeReminderAt(index)
                            }
                        }

                        RowLayout
                        {
                            Layout.fillWidth: true
                            visible: modelData.absolute

                            MauiCalendar.DateComboBox
                            {
                                Layout.fillWidth: true
                                displayText: modelData.time && modelData.time.getTime() > 0 ? Qt.formatDate(modelData.time, "dd/MM/yyyy") : ""
                                selectedDate: modelData.time
                                onDatePicked: function(date)
                                {
                                    const current = modelData.time && modelData.time.getTime() > 0 ? modelData.time : taskIncidence.incidenceStart
                                    taskIncidence.setReminderTimeAt(index, new Date(date.getFullYear(), date.getMonth(), date.getDate(), current.getHours(), current.getMinutes()))
                                }
                            }

                            MauiCalendar.TimeComboBox
                            {
                                Layout.fillWidth: true
                                timeZoneOffset: taskIncidence.startTimeZoneUTCOffsetMins
                                visible: !taskIncidence.allDay
                                displayText: modelData.time && modelData.time.getTime() > 0 ? Qt.formatTime(modelData.time, "HH:mm") : ""
                                selectedTime: modelData.time
                                onTimePicked: function(time)
                                {
                                    const current = modelData.time && modelData.time.getTime() > 0 ? modelData.time : taskIncidence.incidenceStart
                                    taskIncidence.setReminderTimeAt(index, new Date(current.getFullYear(), current.getMonth(), current.getDate(), time.getHours(), time.getMinutes()))
                                }
                            }
                        }
                    }
                }

                Button
                {
                    Layout.fillWidth: true
                    text: i18n("Add reminder")
                    onClicked: taskIncidence.addReminderMinutes(10)
                }
            }

            Maui.SectionItem
            {
                Layout.fillWidth: true
                padding: 0
                flat: true
                label1.text: i18n("Priority")

                SpinBox
                {
                    Layout.fillWidth: true
                    from: 0
                    to: 9
                    value: taskIncidence.priority
                    onValueModified: taskIncidence.priority = value
                }
            }

            CheckBox
            {
                visible: taskDialog.editing
                text: i18n("Completed")
                checked: taskIncidence.todoCompleted
                onToggled: taskIncidence.todoCompleted = checked
            }
        }
    }

    Maui.ContextualMenu
    {
        id: eventContextMenu
        property var incidence: null
        property var occurrence: null
        property bool recurring: false
        property int collectionId: -1

        MenuItem
        {
            text: i18n("Edit Event")
            icon.name: "document-edit"
            onTriggered: root.openExistingEvent(eventContextMenu.incidence, eventContextMenu.occurrence)
        }

        MenuSeparator {}

        Instantiator
        {
            model: eventContextMenu.recurring ? ["occurrence", "series"] : ["event"]
            delegate: MenuItem
            {
                required property string modelData
                text: modelData === "event" ? i18n("Delete") : modelData === "occurrence" ? i18n("Delete This Occurrence…") : i18n("Delete Series…")
                icon.name: "edit-delete"
                enabled: eventContextMenu.incidence && !MauiCalendar.CalendarManager.isCollectionReadOnly(eventContextMenu.collectionId)
                onTriggered:
                {
                    deleteConfirmation.pendingKind = modelData
                    deleteConfirmation.incidence = eventContextMenu.incidence
                    deleteConfirmation.occurrence = eventContextMenu.occurrence
                    deleteConfirmation.open()
                }
            }
            onObjectAdded: function(index, object) { eventContextMenu.insertItem(index + 2, object) }
            onObjectRemoved: function(index, object) { eventContextMenu.removeItem(object) }
        }
    }

    Maui.ContextualMenu
    {
        id: dayContextMenu
        property date date: new Date()

        MenuItem
        {
            text: i18n("New Event")
            icon.name: "list-add"
            onTriggered: root.openNewEvent(dayContextMenu.date)
        }

        MenuItem
        {
            text: i18n("New Task")
            icon.name: "view-task"
            onTriggered: root.openNewTask(dayContextMenu.date)
        }
    }

    Maui.ContextualMenu
    {
        id: taskContextMenu
        property var task: null

        MenuItem
        {
            text: i18n("Edit Task")
            icon.name: "document-edit"
            onTriggered: root.openExistingTask(taskContextMenu.task.incidencePtr)
        }

        MenuItem
        {
            text: taskContextMenu.task && taskContextMenu.task.completed ? i18n("Mark Incomplete") : i18n("Mark Complete")
            icon.name: taskContextMenu.task && taskContextMenu.task.completed ? "edit-undo" : "task-complete"
            enabled: taskContextMenu.task && !MauiCalendar.CalendarManager.isCollectionReadOnly(taskContextMenu.task.collectionId)
            onTriggered: root.taskCompletionRequested(taskContextMenu.task, !taskContextMenu.task.completed)
        }

        MenuSeparator {}

        MenuItem
        {
            text: i18n("Delete Task")
            icon.name: "edit-delete"
            enabled: taskContextMenu.task && !MauiCalendar.CalendarManager.isCollectionReadOnly(taskContextMenu.task.collectionId)
            onTriggered:
            {
                deleteConfirmation.pendingKind = "task"
                deleteConfirmation.incidence = taskContextMenu.task.incidencePtr
                deleteConfirmation.open()
            }
        }
    }

    Maui.ContextualMenu
    {
        id: accountContextMenu
        property var account: null

        MenuItem
        {
            text: i18n("Edit Account")
            icon.name: "document-edit"
            onTriggered: root.editCalDavAccount(accountContextMenu.account)
        }

        MenuItem
        {
            text: i18n("Remove Account")
            icon.name: "edit-delete"
            onTriggered:
            {
                root.requestRemoveAccount(accountContextMenu.account)
            }
        }
    }

    Maui.InfoDialog
    {
        id: deleteConfirmation
        Binding
        {
            target: deleteConfirmation.footer.contentItem
            property: "isWide"
            value:
            {
                const deleteButton = deleteConfirmation.standardButton(Dialog.Yes)
                const cancelButton = deleteConfirmation.standardButton(Dialog.Cancel)
                return deleteButton && cancelButton
                    && deleteConfirmation.footer.availableWidth >= Math.max(deleteButton.implicitWidth, cancelButton.implicitWidth) * 2
                        + deleteConfirmation.footer.contentItem.columnSpacing
            }
        }
        implicitWidth: Maui.Style.units.gridUnit * 20
        template.iconSource: "user-trash"
        template.iconSizeHint: 32
        template.iconVisible: true
        template.visible: true
        Binding
        {
            target: deleteConfirmation.footer.contentItem
            property: "layoutDirection"
            value: Qt.RightToLeft
        }
        padding: 0
        spacing: Maui.Style.space.small
        width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
        height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
        Binding
        {
            target: deleteConfirmation.contentItem
            property: "rightPadding"
            value: Maui.Style.contentMargins + deleteConfirmation.contentItem.effectiveScrollBarWidth
        }
        Binding
        {
            target: deleteConfirmation.footer
            property: "padding"
            value: Maui.Style.contentMargins
        }
        property string pendingKind: ""
        property var incidence: null
        property var occurrence: null
        property string accountUrl: ""
        property string subscriptionUrl: ""
        title: pendingKind === "task" ? i18n("Delete Task") : pendingKind === "account" ? i18n("Remove CalDAV Account") : pendingKind === "subscription" ? i18n("Remove Calendar Subscription") : i18n("Delete Event")
        message: pendingKind === "account" ? i18n("Remove this CalDAV account?") : pendingKind === "subscription" ? i18n("Remove this calendar subscription and its events?") : i18n("This action cannot be undone.")
        standardButtons: Dialog.Yes | Dialog.Cancel
        Component.onCompleted:
        {
            const deleteButton = standardButton(Dialog.Yes)
            deleteButton.text = Qt.binding(() => pendingKind === "account" || pendingKind === "subscription" ? i18n("Remove") : i18n("Delete"))
            deleteButton.Maui.Controls.status = Maui.Controls.Negative
        }

        onAccepted:
        {
            if (pendingKind === "task")
                root.taskDeletionRequested(incidence)
            else if (pendingKind === "account")
                MA.Accounts.removeCalDavAccount(accountUrl)
            else if (pendingKind === "subscription")
                MauiCalendar.CalendarManager.unsubscribeUrl(subscriptionUrl)
            else if (pendingKind === "series")
                MauiCalendar.CalendarManager.deleteIncidenceSeries(incidence)
            else if (pendingKind === "occurrence")
                MauiCalendar.CalendarManager.deleteIncidenceOccurrence(incidence, occurrence)
            else if (pendingKind === "event")
                MauiCalendar.CalendarManager.deleteIncidence(incidence)
            if (pendingKind === "occurrence" || pendingKind === "event")
            {
                if (eventEditorLoader.item)
                    eventEditorLoader.item.close()
                eventDetailsDialog.close()
            }
            pendingKind = ""
            accountUrl = ""
            subscriptionUrl = ""
            incidence = null
            occurrence = null
        }
    }


}
